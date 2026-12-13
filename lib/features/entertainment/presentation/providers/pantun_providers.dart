import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../jinye/domain/jinye_models.dart' show JinyeReactionSummary;
import '../../data/pantun_api.dart';
import '../../domain/pantun_models.dart';

class PantunFeedState {
  const PantunFeedState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final List<Pantun> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
}

final pantunFeedProvider =
    AsyncNotifierProvider.autoDispose<PantunFeedController, PantunFeedState>(
      PantunFeedController.new,
    );

class PantunFeedController extends AsyncNotifier<PantunFeedState> {
  static const _pageSize = 20;

  @override
  Future<PantunFeedState> build() async {
    final page = await ref
        .watch(pantunApiProvider)
        .listPublished(limit: _pageSize);
    return PantunFeedState(
      items: page.items,
      nextCursor: page.nextCursor,
      hasMore: page.hasMore,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || current.isLoadingMore || !current.hasMore) return;
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await ref
          .read(pantunApiProvider)
          .listPublished(limit: _pageSize, cursor: current.nextCursor);
      if (!ref.mounted) return;
      state = AsyncData(
        PantunFeedState(
          items: [...current.items, ...page.items],
          nextCursor: page.nextCursor,
          hasMore: page.hasMore,
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(isLoadingMore: false));
      rethrow;
    }
  }

  /// Sinkron reaction summary dari kartu/detail ke feed.
  void applyReaction(String pantunId, JinyeReactionSummary summary) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final p in current.items)
            p.id == pantunId ? p.copyWith(reactionSummary: summary) : p,
        ],
      ),
    );
  }

  /// Hapus pantun milik sendiri dari feed. Return pesan error (null = sukses).
  Future<String?> deletePantun(Pantun pantun) async {
    final current = state.value;
    if (current == null) return l10n.pantunLoadFailedShort;
    try {
      await ref.read(pantunApiProvider).deletePantun(pantun.id);
      if (!ref.mounted) return null;
      state = AsyncData(
        current.copyWith(
          items: current.items
              .where((p) => p.id != pantun.id)
              .toList(growable: false),
        ),
      );
      return null;
    } on PantunFailure catch (e) {
      return e.message;
    } catch (_) {
      return l10n.pantunDeleteFailed;
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

extension on PantunFeedState {
  PantunFeedState copyWith({
    List<Pantun>? items,
    String? nextCursor,
    bool? hasMore,
    bool? isLoadingMore,
    bool clearCursor = false,
  }) {
    return PantunFeedState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final pantunDetailProvider = AsyncNotifierProvider.autoDispose
    .family<PantunDetailController, PantunDetail, String>(
      PantunDetailController.new,
    );

/// Hasil pencarian pantun (induk + balasan). autoDispose: query berganti
/// terus saat user mengetik, data lama langsung dibuang.
final pantunSearchProvider = FutureProvider.autoDispose
    .family<List<Pantun>, String>((ref, q) async {
      return ref.watch(pantunApiProvider).search(q);
    });

class PantunDetailController extends AsyncNotifier<PantunDetail> {
  PantunDetailController(this.id);

  final String id;

  @override
  Future<PantunDetail> build() async {
    return ref.watch(pantunApiProvider).getDetail(id);
  }

  void applyReaction(String targetId, JinyeReactionSummary summary) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      PantunDetail(
        current.pantun.id == targetId
            ? current.pantun.copyWith(reactionSummary: summary)
            : current.pantun,
        [
          for (final r in current.replies)
            r.id == targetId ? r.copyWith(reactionSummary: summary) : r,
        ],
      ),
    );
    if (ref.read(pantunFeedProvider.exists) &&
        current.pantun.id == targetId) {
      ref.read(pantunFeedProvider.notifier).applyReaction(targetId, summary);
    }
  }

  void replaceReply(Pantun updated) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      PantunDetail(
        current.pantun,
        [
          for (final r in current.replies)
            r.id == updated.id ? updated : r,
        ],
      ),
    );
  }

  /// Sisip balasan baru di akhir thread (urutan kronologis) tanpa refetch.
  void appendReply(Pantun reply) {
    final current = state.value;
    if (current == null) return;
    if (current.replies.any((r) => r.id == reply.id)) return;
    state = AsyncData(
      PantunDetail(current.pantun, [...current.replies, reply]),
    );
  }

  /// Hapus pantun pembuka milik sendiri. Return pesan error (null = sukses).
  Future<String?> deletePantun() async {
    final current = state.value;
    if (current == null) return l10n.pantunLoadFailedShort;
    try {
      await ref.read(pantunApiProvider).deletePantun(current.pantun.id);
      return null;
    } on PantunFailure catch (e) {
      return e.message;
    } catch (_) {
      return l10n.pantunDeleteFailed;
    }
  }
}
