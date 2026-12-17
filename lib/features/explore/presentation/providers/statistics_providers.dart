import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/statistics_api.dart';

const statisticsPageSize = 20;

final statisticsApiProvider = Provider<StatisticsApi>((ref) {
  return StatisticsApi(ref.watch(dioProvider));
});

class StatisticsListState {
  const StatisticsListState({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<StatisticListItem> items;
  final String? nextCursor;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  StatisticsListState copyWith({
    List<StatisticListItem>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return StatisticsListState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

/// Daftar master statistik enabled, berhalaman + cari di server. Parameter
/// family = kata cari (kosong = semua); ganti kata = halaman pertama baru.
final statisticsListProvider = AsyncNotifierProvider.autoDispose
    .family<StatisticsList, StatisticsListState, String>(StatisticsList.new);

class StatisticsList extends AsyncNotifier<StatisticsListState> {
  StatisticsList(this.q);

  final String q;

  @override
  Future<StatisticsListState> build() async {
    final page = await ref
        .read(statisticsApiProvider)
        .listPage(q: q, limit: statisticsPageSize);
    return StatisticsListState(items: page.items, nextCursor: page.nextCursor);
  }

  /// Muat ulang halaman pertama (pull-to-refresh).
  Future<void> reload() async {
    final next = await AsyncValue.guard(build);
    if (!ref.mounted) return;
    // Gagal refresh: biarkan daftar lama tetap tampil.
    if (next.hasError && state.hasValue) return;
    state = next;
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );
    try {
      final page = await ref
          .read(statisticsApiProvider)
          .listPage(
            q: q,
            before: current.nextCursor,
            limit: statisticsPageSize,
          );
      if (!ref.mounted) return;
      // Dedupe: jaring pengaman bila halaman overlap (hindari loop kosong).
      final seen = current.items.map((i) => i.slug).toSet();
      final fresh = page.items.where((i) => seen.add(i.slug)).toList();
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...fresh],
          nextCursor: fresh.isEmpty ? null : page.nextCursor,
          clearCursor: fresh.isEmpty || page.nextCursor == null,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreFailed: true),
      );
    }
  }
}

final statisticDetailProvider = FutureProvider.autoDispose
    .family<StatisticDetail, String>((ref, slug) {
      return ref.watch(statisticsApiProvider).getBySlug(slug);
    });
