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
      title: 'Uji Gelar',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    final graph = await repo.loadGraph(treeId);
    pakA = graph.persons.single.id;
  });

  tearDown(() => db.raw.close());

  test('replace gelar adat: simpan, urut, dan baca ulang', () async {
    await repo.replacePersonTitles(
      treeId: treeId,
      personId: pakA,
      titles: [
        (
          id: null,
          title: 'Panglima',
          grantedBy: 'Raja',
          note: 'Upacara adat',
          dateText: null,
          dateKind: 'exact',
          dateFrom: '1990',
          dateTo: null,
        ),
        (
          id: null,
          title: ' Datuk ',
          grantedBy: null,
          note: null,
          dateText: null,
          dateKind: null,
          dateFrom: null,
          dateTo: null,
        ),
        (
          id: null,
          title: '',
          grantedBy: null,
          note: null,
          dateText: null,
          dateKind: null,
          dateFrom: null,
          dateTo: null,
        ),
      ],
    );

    final graph = await repo.loadGraph(treeId);
    final titles = graph.personTitlesOf(pakA);
    expect(titles.map((t) => t.title), ['Panglima', 'Datuk']);
    expect(titles.map((t) => t.sortOrder), [0, 1]);
    expect(titles.first.grantedBy, 'Raja');
    expect(titles.first.note, 'Upacara adat');
    expect(titles.first.dateKind, BejelujorDateKind.exact);
    expect(titles.first.dateFrom, '1990');
    expect(titles.first.structuredDate.from, '1990');
  });

  test('replace yang lebih pendek membuat surplus tombstone', () async {
    await repo.replacePersonTitles(
      treeId: treeId,
      personId: pakA,
      titles: [
        (
          id: null,
          title: 'Panglima',
          grantedBy: null,
          note: null,
          dateText: null,
          dateKind: null,
          dateFrom: null,
          dateTo: null,
        ),
        (
          id: null,
          title: 'Datuk',
          grantedBy: null,
          note: null,
          dateText: null,
          dateKind: null,
          dateFrom: null,
          dateTo: null,
        ),
      ],
    );
    final first = (await repo.loadGraph(treeId)).personTitlesOf(pakA);
    expect(first, hasLength(2));

    await repo.replacePersonTitles(
      treeId: treeId,
      personId: pakA,
      titles: [
        (
          id: first.first.id,
          title: 'Panglima',
          grantedBy: null,
          note: null,
          dateText: null,
          dateKind: null,
          dateFrom: null,
          dateTo: null,
        ),
      ],
    );

    final graph = await repo.loadGraph(treeId);
    expect(graph.personTitlesOf(pakA).map((t) => t.title), ['Panglima']);
    expect(graph.personTitlesOf(pakA).single.id, first.first.id);

    final raw = await db.raw.query(
      'person_titles',
      where: 'tree_id = ? AND person_id = ?',
      whereArgs: [treeId, pakA],
    );
    expect(raw.length, 2);
    final tombstones = raw.where((r) => r['deleted_at'] != null).length;
    expect(tombstones, 1);
  });

  test('clear semua gelar: loadGraph kosong', () async {
    await repo.replacePersonTitles(
      treeId: treeId,
      personId: pakA,
      titles: [
        (
          id: null,
          title: 'Panglima',
          grantedBy: null,
          note: null,
          dateText: null,
          dateKind: null,
          dateFrom: null,
          dateTo: null,
        ),
      ],
    );
    await repo.replacePersonTitles(
      treeId: treeId,
      personId: pakA,
      titles: const [],
    );
    final graph = await repo.loadGraph(treeId);
    expect(graph.personTitlesOf(pakA), isEmpty);
  });
}
