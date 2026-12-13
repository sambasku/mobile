import 'dart:async';

import '../data/bejelujor_database.dart';
import '../data/bejelujor_sync_api.dart';
import '../data/bejelujor_sync_engine.dart';

/// Naik dari lokal ke online: kirim snapshot lengkap, lalu tandai online.
/// Gagal sebelum server menerima = tidak ada yang berubah di lokal.
class BejelujorGoOnline {
  BejelujorGoOnline({
    required this.db,
    required this.api,
    required this.engine,
    this.maxPersons = 2000,
    this.pullTimeout = const Duration(seconds: 45),
  });

  final BejelujorDatabase db;
  final BejelujorSyncApi api;
  final BejelujorSyncEngine engine;

  /// Batas orang per snapshot (lihat docs/api/73-api-bejelujor-sync.md).
  final int maxPersons;

  /// Batas tunggu pull awal. Antrean sync / jaringan jelek tidak boleh
  /// mengunci sheet "Jadikan online" tanpa batas.
  final Duration pullTimeout;

  /// Lempar [BejelujorSyncException] kalau gagal. Caller menampilkan pesannya.
  Future<void> run(String treeId) async {
    final snapshot = await _snapshot(treeId);

    int? rev;
    try {
      rev = await api.createTree(snapshot);
    } on BejelujorSyncException catch (e) {
      // Pemilik yang sama: snapshot sudah ada di server, cukup pull penuh.
      if (e.code != 'TREE_EXISTS') rethrow;
      rev = null;
    }

    await db.raw.update(
      'trees',
      {'storage_mode': 'online', 'my_role': 'owner', 'remote_rev': rev ?? 0},
      where: 'id = ?',
      whereArgs: [treeId],
    );

    // Silsilah sudah online di server. Pull di belakang supaya sheet
    // "Jadikan online" tidak menggantung kalau antrean sync / jaringan macet.
    // Gagal / timeout tidak membatalkan online; sync berikutnya mengulang.
    unawaited(_pullBestEffort(treeId));
  }

  Future<void> _pullBestEffort(String treeId) async {
    try {
      await engine.pull(treeId).timeout(pullTimeout);
    } on BejelujorSyncException {
      // Sengaja diabaikan.
    } on TimeoutException {
      // Sengaja diabaikan.
    } catch (_) {
      // Sengaja diabaikan.
    }
  }

  Future<BejelujorSyncSnapshot> _snapshot(String treeId) async {
    final raw = db.raw;
    final trees = await raw.query(
      'trees',
      columns: ['id', 'title'],
      where: 'id = ?',
      whereArgs: [treeId],
    );
    if (trees.isEmpty) throw StateError('silsilah tidak ada');

    final persons = await raw.query(
      'persons',
      columns: [
        'id',
        'name',
        'given',
        'surname',
        'prefix',
        'suffix',
        'nickname',
        'sex',
        'is_living',
        'notes',
        'updated_at',
      ],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    if (persons.length > maxPersons) {
      throw BejelujorSyncException('TREE_TOO_LARGE');
    }

    final families = await raw.query(
      'families',
      columns: [
        'id',
        'partner1_id',
        'partner2_id',
        'relation_status',
        'marriage_kind',
        'updated_at',
      ],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    final children = await raw.rawQuery(
      '''
      SELECT fc.family_id, fc.person_id, fc.pedigree, fc.sort_order
      FROM family_children fc
      INNER JOIN families f ON f.id = fc.family_id
      WHERE f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
      ''',
      [treeId],
    );
    final events = await raw.query(
      'events',
      columns: [
        'id',
        'person_id',
        'family_id',
        'type',
        'title',
        'date_text',
        'date_kind',
        'date_from',
        'date_to',
        'place',
        'updated_at',
      ],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    final appellations = await raw.query(
      'person_appellations',
      columns: ['id', 'person_id', 'value', 'sort_order', 'updated_at'],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    final personTitles = await raw.query(
      'person_titles',
      columns: [
        'id',
        'person_id',
        'title',
        'granted_by',
        'note',
        'sort_order',
        'date_text',
        'date_kind',
        'date_from',
        'date_to',
        'updated_at',
      ],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    final clans = await raw.query(
      'clans',
      columns: ['id', 'name', 'updated_at'],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    final personClans = await raw.query(
      'person_clans',
      columns: [
        'id',
        'person_id',
        'clan_id',
        'acquired_kind',
        'sort_order',
        'updated_at',
      ],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );

    return BejelujorSyncSnapshot(
      tree: {'id': treeId, 'title': trees.single['title']},
      persons: persons,
      families: families,
      familyChildren: children,
      events: events,
      appellations: appellations,
      personTitles: personTitles,
      clans: clans,
      personClans: personClans,
    );
  }
}
