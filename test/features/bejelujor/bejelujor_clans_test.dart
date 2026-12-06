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
      title: 'Uji Marga',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    final graph = await repo.loadGraph(treeId);
    pakA = graph.persons.single.id;
  });

  tearDown(() => db.raw.close());

  test('create clan, link birth+marriage, reload, clear links', () async {
    final clanA = await repo.createClan(treeId: treeId, name: '  Sambas  ');
    final clanB = await repo.createClan(treeId: treeId, name: 'Melayu');
    expect(clanA.name, 'Sambas');

    final listed = await repo.listClans(treeId);
    expect(listed.map((c) => c.name), ['Melayu', 'Sambas']);

    await repo.replacePersonClans(
      treeId: treeId,
      personId: pakA,
      links: [
        (
          id: null,
          clanId: clanA.id,
          acquiredKind: BejelujorClanAcquiredKind.birth,
        ),
        (
          id: null,
          clanId: clanB.id,
          acquiredKind: BejelujorClanAcquiredKind.marriage,
        ),
      ],
    );

    var graph = await repo.loadGraph(treeId);
    expect(graph.clans.map((c) => c.name).toList()..sort(), [
      'Melayu',
      'Sambas',
    ]);
    final links = graph.personClansOf(pakA);
    expect(links, hasLength(2));
    expect(links.map((l) => l.clanId), [clanA.id, clanB.id]);
    expect(links.map((l) => l.acquiredKind), [
      BejelujorClanAcquiredKind.birth,
      BejelujorClanAcquiredKind.marriage,
    ]);
    expect(graph.clansOf(pakA).map((c) => c.name).toSet(), {
      'Sambas',
      'Melayu',
    });

    final keepId = links.first.id;
    await repo.replacePersonClans(
      treeId: treeId,
      personId: pakA,
      links: [
        (
          id: keepId,
          clanId: clanA.id,
          acquiredKind: BejelujorClanAcquiredKind.birth,
        ),
      ],
    );
    graph = await repo.loadGraph(treeId);
    expect(graph.personClansOf(pakA).single.id, keepId);
    expect(graph.personClansOf(pakA).single.clanId, clanA.id);

    final raw = await db.raw.query(
      'person_clans',
      where: 'tree_id = ? AND person_id = ?',
      whereArgs: [treeId, pakA],
    );
    expect(raw.length, 2);
    expect(raw.where((r) => r['deleted_at'] != null).length, 1);

    await repo.replacePersonClans(
      treeId: treeId,
      personId: pakA,
      links: const [],
    );
    graph = await repo.loadGraph(treeId);
    expect(graph.personClansOf(pakA), isEmpty);
    expect(await repo.listClans(treeId), hasLength(2));
  });
}
