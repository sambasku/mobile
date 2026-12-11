import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/cache/cache_providers.dart';
import '../../../core/network/network_providers.dart';
import '../../activity/data/activity_feed_repository.dart';
import '../../activity/presentation/providers/activity_feed_providers.dart';
import '../../auth/presentation/providers/auth_status_providers.dart';
import '../../user_profile/presentation/providers/user_profile_providers.dart';
import '../domain/jinye_models.dart';
import 'jinye_image_upload_service.dart';
import 'jinye_repository.dart';

final jinyeRepositoryProvider = Provider<JinyeRepository>(
  (ref) => JinyeRepository(ref.watch(dioProvider)),
);

final jinyeImageUploadServiceProvider = Provider<JinyeImageUploadService>(
  (ref) => JinyeImageUploadService(ref.watch(jinyeRepositoryProvider)),
);

/// Jinye published terbaru milik [username] (null = belum ada / gagal).
/// Key family selalu lowercase - samakan dengan route profil publik.
final latestJinyeByUsernameProvider =
    FutureProvider.autoDispose.family<JinyeItem?, String>((ref, username) async {
  final handle = username.trim().toLowerCase();
  if (handle.isEmpty) return null;
  final repo = ref.watch(jinyeRepositoryProvider);
  final page = await repo.listPublished(limit: 1, username: handle);
  return page.items.isEmpty ? null : page.items.first;
});

/// Setelah create/edit/quote/repost/arsip: bubble + timeline profil + feed beranda.
void invalidateJinyeProfileSurfaces(WidgetRef ref, String? username) {
  ref.invalidate(jinyeCirclesProvider);
  final u = username?.trim().toLowerCase();
  if (u != null && u.isNotEmpty) {
    ref.invalidate(latestJinyeByUsernameProvider(u));
    ref.invalidate(publicActivityProvider(u));
    ref.invalidate(publicActivityByKindProvider(u, 'jinye'));
  }
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final store = ref.read(responseCacheStoreProvider);
  unawaited(
    store
        .deleteByPrefix('GET|${ActivityFeedRepository.path}')
        .catchError((_) {})
        .whenComplete(() {
          container.invalidate(activityFeedProvider(FeedCategory.all));
          container.invalidate(activityFeedProvider(FeedCategory.jinye));
        }),
  );
}

final jinyeDetailProvider =
    FutureProvider.autoDispose.family<JinyeItem, String>((ref, id) async {
  return ref.watch(jinyeRepositoryProvider).getDetail(id);
});

final jinyeCommentsProvider =
    FutureProvider.autoDispose.family<List<JinyeComment>, String>((ref, id) async {
  return ref.watch(jinyeRepositoryProvider).listComments(id);
});

final jinyeTranslationsProvider =
    FutureProvider.autoDispose.family<List<JinyeTranslation>, String>((
  ref,
  id,
) async {
  return ref.watch(jinyeRepositoryProvider).listTranslations(id);
});

/// Antrian usulan terjemahan Jinye (status: pending|accepted|rejected).
final jinyeTranslationQueueProvider = FutureProvider.autoDispose
    .family<List<JinyeTranslation>, String>((ref, status) async {
  return ref.watch(jinyeRepositoryProvider).listTranslationQueue(
        status: status,
      );
});

/// Jinye published yang menaut [wordId] (section detail lemma).
final jinyeByWordProvider =
    FutureProvider.autoDispose.family<List<JinyeItem>, String>((
  ref,
  wordId,
) async {
  final page = await ref.watch(jinyeRepositoryProvider).listPublished(
        limit: 5,
        wordId: wordId,
      );
  return page.items;
});

/// Jinye id yang sudah dilihat di sesi ini (optimistic) - digabung dengan
/// `seen` dari API supaya ring tidak tetap hijau walau swipe cepat / refetch lambat.
final jinyeCircleLocalSeenIdsProvider =
    NotifierProvider<JinyeCircleLocalSeenIds, Set<String>>(
  JinyeCircleLocalSeenIds.new,
);

class JinyeCircleLocalSeenIds extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void add(String jinyeId) {
    if (state.contains(jinyeId)) return;
    state = {...state, jinyeId};
  }
}

final jinyeCirclesProvider =
    FutureProvider.autoDispose<JinyeCirclePage>((ref) async {
  // selectAsync: tunggu auth pertama siap, lalu refetch HANYA jika
  // isAuth/userId berubah (guest→login, logout, ganti akun).
  // Sync avatar/displayName tidak ikut memicu fetch ulang.
  await ref.watch(
    authStatusProvider.selectAsync(
      (s) => '${s.isAuth}:${s.userId ?? ''}',
    ),
  );
  return ref.read(jinyeRepositoryProvider).listCircles(limit: 50);
});

final jinyeViewersProvider =
    FutureProvider.autoDispose.family<JinyeViewerPage, String>((ref, id) async {
  return ref.watch(jinyeRepositoryProvider).listViewers(id);
});

/// Ringkasan reaksi OP - seed dari detail bila ada, else GET `/reactions`.
final jinyeReactionSummaryProvider = FutureProvider.autoDispose
    .family<JinyeReactionSummary, String>((ref, id) async {
  final detail = ref.watch(jinyeDetailProvider(id));
  if (detail.hasValue && detail.requireValue.reactionSummary != null) {
    return detail.requireValue.reactionSummary!;
  }
  return ref.watch(jinyeRepositoryProvider).getReactionSummary(id);
});

typedef JinyeReactorsQuery = ({String jinyeId, String? kind});

final jinyeReactorsProvider = FutureProvider.autoDispose
    .family<JinyeReactorPage, JinyeReactorsQuery>((ref, query) async {
  return ref.watch(jinyeRepositoryProvider).listReactors(
        query.jinyeId,
        kind: query.kind,
      );
});
