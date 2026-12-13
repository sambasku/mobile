import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_graph_rules.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
  });

  tearDown(() => db.raw.close());

  test(
    'add brother without parents creates Tidak diketahui parent and shared family',
    () async {
      final tree = await repo.createTree(
        title: 'Uji saudara',
        ownerUserId: null,
        firstPersonName: 'Andi',
        firstPersonSex: BejelujorSex.male,
      );
      final anchorId = (await repo.loadGraph(tree.id)).persons.single.id;

      final added = await repo.addRelation(
        treeId: tree.id,
        fromPersonId: anchorId,
        role: BejelujorRelationRole.brother,
        newPersonName: 'Budi',
        newPersonSex: BejelujorSex.male,
      );

      expect(added.createdUnknownParent, isTrue);
      expect(added.person.name, 'Budi');

      final graph = await repo.loadGraph(tree.id);
      final unknownParents = graph.persons
          .where((p) => p.name == bejelujorUnknownPersonName)
          .toList();
      expect(unknownParents, hasLength(1));
      expect(unknownParents.single.sex, BejelujorSex.unknown);

      final parentId = unknownParents.single.id;
      expect(
        parentIdsForChild(anchorId, graph.children, graph.families),
        [parentId],
      );
      expect(
        parentIdsForChild(added.person.id, graph.children, graph.families),
        [parentId],
      );

      final anchorFam = graph.children
          .where((c) => c.personId == anchorId)
          .map((c) => c.familyId)
          .toSet();
      final siblingFam = graph.children
          .where((c) => c.personId == added.person.id)
          .map((c) => c.familyId)
          .toSet();
      expect(anchorFam.intersection(siblingFam), isNotEmpty);
    },
  );

  test(
    'add sister when parents already exist does not create unknown parent',
    () async {
      final tree = await repo.createTree(
        title: 'Uji ortu ada',
        ownerUserId: null,
        firstPersonName: 'Andi',
        firstPersonSex: BejelujorSex.male,
      );
      final anchorId = (await repo.loadGraph(tree.id)).persons.single.id;

      final father = (await repo.addRelation(
        treeId: tree.id,
        fromPersonId: anchorId,
        role: BejelujorRelationRole.father,
        newPersonName: 'Pak Andi',
        newPersonSex: BejelujorSex.male,
      )).person;

      final added = await repo.addRelation(
        treeId: tree.id,
        fromPersonId: anchorId,
        role: BejelujorRelationRole.sister,
        newPersonName: 'Siti',
        newPersonSex: BejelujorSex.female,
      );

      expect(added.createdUnknownParent, isFalse);
      final graph = await repo.loadGraph(tree.id);
      expect(
        graph.persons.where((p) => p.name == bejelujorUnknownPersonName),
        isEmpty,
      );
      expect(
        parentIdsForChild(added.person.id, graph.children, graph.families),
        contains(father.id),
      );
    },
  );
}
