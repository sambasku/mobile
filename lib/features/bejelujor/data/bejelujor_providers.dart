import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../application/bejelujor_go_offline.dart';
import '../application/bejelujor_go_online.dart';
import '../../auth/presentation/models/auth_status_state.dart';
import '../../auth/presentation/providers/auth_status_providers.dart';
import '../domain/bejelujor_models.dart';
import 'bejelujor_database.dart';
import 'bejelujor_media_upload_api.dart';
import 'bejelujor_repository.dart';
import 'bejelujor_sync_api.dart';
import 'bejelujor_sync_engine.dart';
import 'bejelujor_sync_status.dart';

final bejelujorSyncApiProvider = Provider<BejelujorSyncApi>(
  (ref) => BejelujorSyncApi(ref.watch(dioProvider)),
);

final bejelujorMediaUploadApiProvider = Provider<BejelujorMediaUploadApi>(
  (ref) => BejelujorMediaUploadApi(ref.watch(dioProvider)),
);

final bejelujorGoOnlineProvider = FutureProvider<BejelujorGoOnline>((
  ref,
) async {
  final db = await ref.watch(bejelujorDatabaseProvider.future);
  final engine = await ref.watch(bejelujorSyncEngineProvider.future);
  return BejelujorGoOnline(
    db: db,
    api: ref.watch(bejelujorSyncApiProvider),
    engine: engine,
  );
});

final bejelujorGoOfflineProvider = FutureProvider<BejelujorGoOffline>((
  ref,
) async {
  final db = await ref.watch(bejelujorDatabaseProvider.future);
  return BejelujorGoOffline(
    db: db,
    api: ref.watch(bejelujorSyncApiProvider),
  );
});

final bejelujorSyncEngineProvider = FutureProvider<BejelujorSyncEngine>((
  ref,
) async {
  final db = await ref.watch(bejelujorDatabaseProvider.future);
  final engine = BejelujorSyncEngine(
    db: db,
    api: ref.watch(bejelujorSyncApiProvider),
  );
  ref.onDispose(engine.dispose);
  return engine;
});

/// Null saat tamu. Silsilah tamu tidak terlihat oleh akun yang login.
String? bejelujorOwnerUserId(AuthStatusState auth) {
  if (!auth.isAuth) return null;
  final id = auth.userId?.trim();
  if (id == null || id.isEmpty) return null;
  return id;
}

final bejelujorDatabaseProvider = FutureProvider<BejelujorDatabase>((
  ref,
) async {
  return BejelujorDatabase.open();
});

final bejelujorRepositoryProvider = FutureProvider<BejelujorRepository>((
  ref,
) async {
  final db = await ref.watch(bejelujorDatabaseProvider.future);
  return BejelujorRepository(db);
});

final bejelujorTreesProvider = FutureProvider<List<BejelujorTreeSummary>>((
  ref,
) async {
  final auth = await ref.watch(authStatusProvider.future);
  final repo = await ref.watch(bejelujorRepositoryProvider.future);
  return repo.listTrees(ownerUserId: bejelujorOwnerUserId(auth));
});

/// Status sinkron satu silsilah. Dihitung ulang saat sync mulai/selesai dan
/// saat graph berubah (edit lokal menambah op di outbox).
final bejelujorSyncStatusProvider =
    FutureProvider.family<BejelujorSyncStatus, String>((ref, treeId) async {
      ref.watch(bejelujorGraphProvider(treeId));
      final repo = await ref.watch(bejelujorRepositoryProvider.future);
      final engine = await ref.watch(bejelujorSyncEngineProvider.future);
      final sub = engine.activity
          .where((id) => id == treeId)
          .listen((_) => ref.invalidateSelf());
      ref.onDispose(sub.cancel);
      return BejelujorSyncStatus(
        pending: await repo.countPendingOps(treeId: treeId),
        syncing: engine.isSyncing(treeId),
      );
    });

final bejelujorGraphProvider =
    FutureProvider.family<BejelujorGraphSnapshot, String>((ref, treeId) async {
      final auth = await ref.watch(authStatusProvider.future);
      final repo = await ref.watch(bejelujorRepositoryProvider.future);
      final ownerUserId = bejelujorOwnerUserId(auth);
      final tree = await repo.getTree(treeId);
      if (tree == null || tree.ownerUserId != ownerUserId) {
        throw StateError('tree tidak ada');
      }
      return repo.loadGraph(treeId);
    });

/// Galeri tree: file lokal yang masih ada. Ikut invalidate saat graph berubah.
final bejelujorTreeMediaProvider =
    FutureProvider.family<List<BejelujorMedia>, String>((ref, treeId) async {
      ref.watch(bejelujorGraphProvider(treeId));
      final repo = await ref.watch(bejelujorRepositoryProvider.future);
      return repo.listTreeMedia(treeId);
    });
