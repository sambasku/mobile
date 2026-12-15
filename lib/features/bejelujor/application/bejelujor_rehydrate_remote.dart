import '../data/bejelujor_repository.dart';
import '../data/bejelujor_sync_api.dart';
import '../data/bejelujor_sync_engine.dart';

/// Tarik daftar silsilah online dari server, lalu buat stub + pull untuk yang
/// belum ada di cache lokal (mis. setelah purge / ganti perangkat).
///
/// Mengembalikan jumlah tree yang berhasil di-restore.
Future<int> rehydrateRemoteBejelujorTrees({
  required BejelujorRepository repo,
  required BejelujorSyncApi api,
  required BejelujorSyncEngine engine,
  required String? ownerUserId,
}) async {
  final remote = await api.listMyTrees();
  if (remote.isEmpty) return 0;
  final local = await repo.listTrees(ownerUserId: ownerUserId);
  final localIds = {for (final item in local) item.tree.id};
  var restored = 0;
  for (final tree in remote) {
    if (localIds.contains(tree.id)) continue;
    try {
      await repo.ensureOnlineStub(
        treeId: tree.id,
        ownerUserId: ownerUserId,
        myRole: tree.myRole,
        title: tree.title,
      );
      await engine.pull(tree.id);
      restored++;
    } catch (_) {
      // Satu tree gagal: lanjut tree lain.
    }
  }
  return restored;
}
