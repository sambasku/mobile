import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tutur_adat_providers.dart';
import '../../domain/tutur_adat.entity.dart';

class TuturAdatListQuery {
  const TuturAdatListQuery({this.categoryId, this.q = ''});
  final String? categoryId;
  final String q;

  @override
  bool operator ==(Object other) =>
      other is TuturAdatListQuery &&
      other.categoryId == categoryId &&
      other.q == q;

  @override
  int get hashCode => Object.hash(categoryId, q);
}

class TuturAdatListState {
  const TuturAdatListState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<TuturAdatEntryListItem> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  TuturAdatListState copyWith({
    List<TuturAdatEntryListItem>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return TuturAdatListState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

final tuturAdatCategoriesProvider =
    FutureProvider.autoDispose<List<TuturAdatCategory>>((ref) async {
      final resp = await ref.watch(tuturAdatRepositoryProvider).getCategories();
      return resp.data?.items ?? [];
    });

final tuturAdatListProvider = AsyncNotifierProvider.autoDispose
    .family<TuturAdatList, TuturAdatListState, TuturAdatListQuery>(
      TuturAdatList.new,
    );

class TuturAdatList extends AsyncNotifier<TuturAdatListState> {
  TuturAdatList(this.query);
  final TuturAdatListQuery query;

  Map<String, dynamic> _params({String? cursor}) => {
    if (query.categoryId case final id? when id.isNotEmpty) 'category_id': id,
    if (query.q.isNotEmpty) 'q': query.q,
    'cursor': ?cursor,
    'limit': 20,
  };

  @override
  Future<TuturAdatListState> build() async {
    final page = await ref
        .read(tuturAdatRepositoryProvider)
        .listEntries(_params());
    if (!ref.mounted) return const TuturAdatListState();
    return TuturAdatListState(
      items: page.data?.items ?? [],
      nextCursor: page.data?.nextCursor,
      hasMore: page.data?.hasMore ?? false,
    );
  }

  /// Hasil `false` = gagal memuat ulang.
  Future<bool> reload({bool keepItems = false}) async {
    if (!ref.mounted) return true;
    final previous = state.value;
    if (!keepItems) state = const AsyncLoading();
    final next = await AsyncValue.guard(() async {
      final page = await ref
          .read(tuturAdatRepositoryProvider)
          .listEntries(_params());
      return TuturAdatListState(
        items: page.data?.items ?? [],
        nextCursor: page.data?.nextCursor,
        hasMore: page.data?.hasMore ?? false,
      );
    });
    if (!ref.mounted) return true;
    state = keepItems && next.hasError && previous != null
        ? AsyncData(previous)
        : next;
    return !next.hasError;
  }

  Future<void> loadMore() async {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.nextCursor == null) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await ref
          .read(tuturAdatRepositoryProvider)
          .listEntries(_params(cursor: current.nextCursor));
      if (!ref.mounted) return;
      final s = state.value ?? current;
      final items = page.data?.items ?? [];
      state = AsyncData(
        items.isEmpty
            ? s.copyWith(
                isLoadingMore: false,
                hasMore: false,
                clearCursor: true,
              )
            : s.copyWith(
                items: [...s.items, ...items],
                nextCursor: page.data?.nextCursor,
                clearCursor: page.data?.nextCursor == null,
                hasMore: page.data?.hasMore ?? false,
                isLoadingMore: false,
              ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      final s = state.value ?? current;
      state = AsyncData(s.copyWith(isLoadingMore: false, loadMoreFailed: true));
    }
  }
}
