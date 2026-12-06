import '../data/bejelujor_database.dart';
import '../data/bejelujor_sync_api.dart';

/// Cloud → lokal: hapus salinan server (hard-delete), data di HP tetap.
class BejelujorGoOffline {
  BejelujorGoOffline({required this.db, required this.api});

  final BejelujorDatabase db;
  final BejelujorSyncApi api;

  /// Lempar [BejelujorSyncException] kalau DELETE server gagal - mode tetap online.
  Future<void> run(String treeId) async {
    await api.deleteTree(treeId);
    await db.raw.transaction((txn) async {
      await txn.update(
        'trees',
        {
          'storage_mode': 'local',
          'my_role': null,
          'remote_rev': null,
        },
        where: 'id = ?',
        whereArgs: [treeId],
      );
      await txn.delete(
        'sync_outbox',
        where: 'tree_id = ?',
        whereArgs: [treeId],
      );
    });
  }
}
