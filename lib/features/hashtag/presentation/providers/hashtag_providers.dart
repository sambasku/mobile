import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/hashtag_repository.dart';
import '../../domain/hashtag_timeline.dart';

final hashtagRepositoryProvider = Provider<HashtagRepository>((ref) {
  return HashtagRepository(ref.watch(dioProvider));
});

class HashtagTimelineState {
  const HashtagTimelineState({
    required this.tag,
    this.items = const [],
    this.nextCursor,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasLoaded = false,
    this.error = false,
  });

  final String tag;
  final List<HashtagTimelineItem> items;
  final String? nextCursor;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasLoaded;
  final bool error;

  bool get hasMore => nextCursor != null && nextCursor!.isNotEmpty;

  HashtagTimelineState copyWith({
    List<HashtagTimelineItem>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasLoaded,
    bool? error,
  }) {
    return HashtagTimelineState(
      tag: tag,
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: error ?? this.error,
    );
  }
}

/// Riverpod 3: argumen family lewat constructor, bukan `FamilyNotifier`.
class HashtagTimelineNotifier extends Notifier<HashtagTimelineState> {
  HashtagTimelineNotifier(this.tag);

  final String tag;

  static const _limit = 20;
  var _loading = false;
  var _loadingMore = false;

  @override
  HashtagTimelineState build() {
    Future<void>.microtask(reload);
    return HashtagTimelineState(tag: tag, isLoading: true);
  }

  Future<void> reload() async {
    if (!ref.mounted || _loading) return;
    _loading = true;
    state = state.copyWith(isLoading: true, error: false);
    try {
      final page = await ref
          .read(hashtagRepositoryProvider)
          .fetchTimeline(tag: tag, limit: _limit);
      if (!ref.mounted) return;
      state = HashtagTimelineState(
        tag: page.tag,
        items: page.items,
        nextCursor: page.nextCursor,
        hasLoaded: true,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        error: true,
      );
    } finally {
      _loading = false;
    }
  }

  Future<void> loadMore() async {
    if (!ref.mounted ||
        _loadingMore ||
        state.isLoading ||
        !state.hasMore ||
        state.nextCursor == null) {
      return;
    }
    _loadingMore = true;
    state = state.copyWith(isLoadingMore: true);
    try {
      final page = await ref
          .read(hashtagRepositoryProvider)
          .fetchTimeline(
            tag: tag,
            limit: _limit,
            cursor: state.nextCursor,
          );
      if (!ref.mounted) return;
      final seen = {for (final i in state.items) '${i.kind}:${i.id}'};
      state = state.copyWith(
        isLoadingMore: false,
        items: [
          ...state.items,
          ...page.items.where((i) => seen.add('${i.kind}:${i.id}')),
        ],
        nextCursor: page.nextCursor,
        clearCursor: page.nextCursor == null,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoadingMore: false);
    } finally {
      _loadingMore = false;
    }
  }
}

final hashtagTimelineProvider =
    NotifierProvider.family<HashtagTimelineNotifier, HashtagTimelineState, String>(
      HashtagTimelineNotifier.new,
    );
