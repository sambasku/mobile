import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_merge.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

BejelujorTree _tree() => BejelujorTree(
  id: 't1',
  title: 'Uji',
  createdAt: '2026-01-01T00:00:00.000Z',
  updatedAt: '2026-01-01T00:00:00.000Z',
  storageMode: BejelujorStorageMode.local,
);

BejelujorPerson _person({
  required String id,
  String? name,
  String? given,
  String? surname,
}) => BejelujorPerson(
  id: id,
  treeId: 't1',
  name: name,
  given: given,
  surname: surname,
  sex: BejelujorSex.male,
  updatedAt: '2026-01-01T00:00:00.000Z',
);

void main() {
  group('mergeScore / findMergeCandidates', () {
    test('nama sama + tahun lahir sama = skor ≥ 70', () {
      final a = _person(id: 'a', name: 'Ahmad bin Ali');
      final b = _person(id: 'b', name: 'Ahmad bin Ali');
      final graph = BejelujorGraphSnapshot(
        tree: _tree(),
        persons: [a, b],
        families: const [],
        children: const [],
        events: [
          BejelujorEvent(
            id: 'e1',
            treeId: 't1',
            personId: 'a',
            type: BejelujorEventType.birth,
            dateFrom: '1950-01-01',
            updatedAt: '2026-01-01T00:00:00.000Z',
          ),
          BejelujorEvent(
            id: 'e2',
            treeId: 't1',
            personId: 'b',
            type: BejelujorEventType.birth,
            dateFrom: '1950-06-15',
            updatedAt: '2026-01-01T00:00:00.000Z',
          ),
        ],
      );
      expect(mergeScore(graph, a, b), greaterThanOrEqualTo(70));
      expect(findMergeCandidates(graph), hasLength(1));
    });

    test('nama beda tanpa birth/ortu = di bawah threshold', () {
      final a = _person(id: 'a', name: 'Ahmad');
      final b = _person(id: 'b', name: 'Budi');
      final graph = BejelujorGraphSnapshot(
        tree: _tree(),
        persons: [a, b],
        families: const [],
        children: const [],
        events: const [],
      );
      expect(mergeScore(graph, a, b), lessThan(70));
      expect(findMergeCandidates(graph), isEmpty);
    });
  });

  group('mergePersons repo', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    late BejelujorDatabase db;
    late BejelujorRepository repo;
    late String treeId;
    late String keepId;
    late String discardId;
    late String childId;

    setUp(() async {
      db = await BejelujorDatabase.openInMemoryForTest();
      repo = BejelujorRepository(db);
      final tree = await repo.createTree(
        title: 'Merge',
        ownerUserId: null,
        firstPersonName: 'Keep',
        firstPersonSex: BejelujorSex.male,
      );
      treeId = tree.id;
      final g0 = await repo.loadGraph(treeId);
      keepId = g0.persons.single.id;

      final discard = await repo.upsertPerson(
        BejelujorPerson(
          id: 'discard-1',
          treeId: treeId,
          name: 'Discard',
          sex: BejelujorSex.male,
          updatedAt: '2026-01-01T00:00:00.000Z',
        ),
      );
      discardId = discard.id;

      final child = (await repo.addRelation(
        treeId: treeId,
        fromPersonId: discardId,
        role: BejelujorRelationRole.son,
        newPersonName: 'Anak',
      )).person;
      childId = child.id;

      await repo.upsertPersonEvent(
        treeId: treeId,
        personId: discardId,
        type: BejelujorEventType.birth,
        dateFrom: '1960-01-01',
      );
      await repo.replacePersonAppellations(
        treeId: treeId,
        personId: discardId,
        values: const ['Pakcik'],
      );
    });

    tearDown(() => db.raw.close());

    test('retarget anak/event/appellation, discard hilang, no orphan', () async {
      await repo.mergePersons(
        treeId: treeId,
        keepId: keepId,
        discardId: discardId,
        fields: {'name': 'Keep Digabung', 'notes': 'dari discard'},
      );

      final graph = await repo.loadGraph(treeId);
      expect(graph.persons.map((p) => p.id), isNot(contains(discardId)));
      expect(graph.personById(keepId)?.name, 'Keep Digabung');
      expect(graph.personById(keepId)?.notes, 'dari discard');
      expect(graph.persons.map((p) => p.id), containsAll([keepId, childId]));

      // Anak discard kini child of keep's family (atau tetap linked, person keep parent).
      final childParents = <String>{};
      for (final link in graph.children) {
        if (link.personId != childId) continue;
        for (final f in graph.families) {
          if (f.id != link.familyId) continue;
          if (f.partner1Id != null) childParents.add(f.partner1Id!);
          if (f.partner2Id != null) childParents.add(f.partner2Id!);
        }
      }
      expect(childParents, contains(keepId));
      expect(childParents, isNot(contains(discardId)));

      expect(
        graph.personEvent(keepId, BejelujorEventType.birth)?.dateFrom,
        '1960-01-01',
      );
      expect(graph.appellationsOf(keepId).map((a) => a.value), contains('Pakcik'));

      // Tidak ada baris family_children mengarah ke discard.
      final orphanLinks = await db.raw.query(
        'family_children',
        where: 'person_id = ?',
        whereArgs: [discardId],
      );
      expect(orphanLinks, isEmpty);

      final orphanEvents = await db.raw.query(
        'events',
        where: 'person_id = ?',
        whereArgs: [discardId],
      );
      expect(orphanEvents, isEmpty);
    });
  });
}
