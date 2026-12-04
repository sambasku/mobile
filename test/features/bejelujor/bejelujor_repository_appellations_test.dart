import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;
  late String treeId;
  late String pakA;

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
    final tree = await repo.createTree(
      title: 'Uji Panggilan',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    final graph = await repo.loadGraph(treeId);
    pakA = graph.persons.single.id;
  });

  tearDown(() => db.raw.close());

  test('replace petuturan panggilan: simpan, urut, dan baca ulang', () async {
    await repo.replacePersonAppellations(
      treeId: treeId,
      personId: pakA,
      values: ['Paklong', ' Pakngah ', '', 'Pakcik'],
    );

    final graph = await repo.loadGraph(treeId);
    final appellations = graph.appellationsOf(pakA);
    expect(appellations.map((a) => a.value), ['Paklong', 'Pakngah', 'Pakcik']);
    expect(appellations.map((a) => a.sortOrder), [0, 1, 2]);
  });

  test('replace yang lebih pendek membuat surplus tombstone (hilang di baca)',
      () async {
    await repo.replacePersonAppellations(
      treeId: treeId,
      personId: pakA,
      values: ['Paklong', 'Pakngah', 'Pakcik'],
    );
    await repo.replacePersonAppellations(
      treeId: treeId,
      personId: pakA,
      values: ['Paklong'],
    );

    final graph = await repo.loadGraph(treeId);
    expect(graph.appellationsOf(pakA).map((a) => a.value), ['Paklong']);

    final raw = await db.raw.query(
      'person_appellations',
      where: 'tree_id = ? AND person_id = ?',
      whereArgs: [treeId, pakA],
    );
    // 3 baris total (1 aktif + 2 tombstone)
    expect(raw.length, 3);
    final tombstones = raw.where((r) => r['deleted_at'] != null).length;
    expect(tombstones, 2);
  });

  test('replace mengisi sync_outbox hanya saat tree online', () async {
    await repo.replacePersonAppellations(
      treeId: treeId,
      personId: pakA,
      values: ['Paklong'],
    );
    // Tree lokal: tidak ada op di outbox.
    var outbox = await db.raw.query('sync_outbox', where: 'tree_id = ?', whereArgs: [treeId]);
    expect(outbox, isEmpty);

    // Promote ke online lalu simpan panggilan baru.
    await db.raw.update(
      'trees',
      {'storage_mode': 'online', 'my_role': 'owner', 'remote_rev': 1},
      where: 'id = ?',
      whereArgs: [treeId],
    );
    await repo.replacePersonAppellations(
      treeId: treeId,
      personId: pakA,
      values: ['Paklong', 'Maklong'],
    );
    outbox = await db.raw.query(
      'sync_outbox',
      where: 'tree_id = ? AND entity = ?',
      whereArgs: [treeId, 'appellation'],
    );
    // Ada op upsert untuk baris baru "Maklong"; baris lama "Paklong" nilai
    // sama + sort_order sama, tidak mengirim op.
    expect(outbox, isNotEmpty);
    final actions = outbox.map((r) => r['action']).toSet();
    expect(actions, {'upsert'});
  });
}
