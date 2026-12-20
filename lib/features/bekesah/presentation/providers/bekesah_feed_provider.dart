import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bekesah_providers.dart';
import '../../domain/bekesah_models.dart';

class BekesahFeedState {
  const BekesahFeedState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<BekesahCard> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
  final String? loadMoreError;

  BekesahFeedState copyWith({
    List<BekesahCard>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return BekesahFeedState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreError: clearLoadMoreError
          ? null
          : (loadMoreError ?? this.loadMoreError),
    );
  }
}

final bekesahFeedProvider =
    AsyncNotifierProvider.autoDispose<BekesahFeedController, BekesahFeedState>(
      BekesahFeedController.new,
    );

class BekesahFeedController extends AsyncNotifier<BekesahFeedState> {
  static const _pageSize = 20;

  var _loadingMore = false;

  @override
  Future<BekesahFeedState> build() async {
    final page = await ref
        .read(bekesahRepositoryProvider)
        .listFollowing(limit: _pageSize);
    return page.match((failure) => throw failure, _fromPage);
  }

  Future<void> loadMore() async {
    if (_loadingMore || !ref.mounted) return;
    final current = state.value;
    final cursor = current?.nextCursor;
    if (current == null ||
        !current.hasMore ||
        cursor == null ||
        cursor.isEmpty) {
      return;
    }
    _loadingMore = true;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreError: true),
    );
    try {
      final page = await ref
          .read(bekesahRepositoryProvider)
          .listFollowing(limit: _pageSize, cursor: cursor);
      if (!ref.mounted) return;
      final latest = state.value ?? current;
      page.match(
        (failure) {
          state = AsyncData(
            latest.copyWith(
              isLoadingMore: false,
              loadMoreError: failure.message,
            ),
          );
        },
        (value) {
          state = AsyncData(
            latest.copyWith(
              items: [...latest.items, ...value.items],
              nextCursor: value.nextCursor,
              clearCursor: value.nextCursor == null,
              hasMore: value.hasMore,
              isLoadingMore: false,
              clearLoadMoreError: true,
            ),
          );
        },
      );
    } finally {
      _loadingMore = false;
    }
  }

  void clearLoadMoreError() {
    final current = state.value;
    if (current == null || current.loadMoreError == null) return;
    state = AsyncData(current.copyWith(clearLoadMoreError: true));
  }

  BekesahFeedState _fromPage(BekesahPage page) {
    return BekesahFeedState(
      items: page.items,
      nextCursor: page.nextCursor,
      hasMore: page.hasMore,
    );
  }
}
