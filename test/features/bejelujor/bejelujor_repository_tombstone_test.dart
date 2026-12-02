import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _now = '2026-12-03T00:00:00.000Z';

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
      title: 'Uji',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    final graph = await repo.loadGraph(treeId);
    pakA = graph.persons.single.id;
  });

  tearDown(() => db.raw.close());

  group('tombstone (deleted_at) disembunyikan dari baca', () {
    test('loadGraph tidak memuat orang, keluarga, anak, atau event tombstone',
        () async {
      await db.raw.insert('persons', {
        'id': 'ghost-person',
        'tree_id': treeId,
        'name': 'Hantu',
        'sex': 'M',
        'updated_at': _now,
        'deleted_at': _now,
      });
      await db.raw.insert('families', {
        'id': 'ghost-family',
        'tree_id': treeId,
        'partner1_id': pakA,
        'updated_at': _now,
        'deleted_at': _now,
      });
      await db.raw.insert('family_children', {
        'family_id': 'ghost-family',
        'person_id': 'ghost-person',
        'pedigree': 'birth',
        'sort_order': 0,
        'deleted_at': _now,
      });
      await db.raw.insert('events', {
        'id': 'ghost-event',
        'tree_id': treeId,
        'person_id': pakA,
        'type': 'birt',
        'date_text': '1900',
        'updated_at': _now,
        'deleted_at': _now,
      });

      final graph = await repo.loadGraph(treeId);

      expect(graph.persons.map((p) => p.id), [pakA]);
      expect(graph.families.map((f) => f.id), isNot(contains('ghost-family')));
      expect(
        graph.children.map((c) => c.personId),
        isNot(contains('ghost-person')),
      );
      expect(graph.events.map((e) => e.id), isNot(contains('ghost-event')));
    });

    test('jumlah orang di daftar silsilah tidak menghitung tombstone', () async {
      await db.raw.insert('persons', {
        'id': 'ghost-person',
        'tree_id': treeId,
        'name': 'Hantu',
        'sex': 'M',
        'updated_at': _now,
        'deleted_at': _now,
      });

      final trees = await repo.listTrees(ownerUserId: null);

      expect(trees.single.personCount, 1);
    });

    test('menautkan orang yang sudah tombstone ditolak', () async {
      await db.raw.insert('persons', {
        'id': 'ghost-person',
        'tree_id': treeId,
        'name': 'Hantu',
        'sex': 'M',
        'updated_at': _now,
        'deleted_at': _now,
      });

      expect(
        () => repo.addRelation(
          treeId: treeId,
          fromPersonId: pakA,
          role: BejelujorRelationRole.son,
          existingPersonId: 'ghost-person',
        ),
        throwsStateError,
      );
    });

    test('foto album dan foto utama tombstone tidak muncul', () async {
      final dir = await Directory.systemTemp.createTemp('bj-media-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/a.webp')..writeAsBytesSync([0]);

      await db.raw.insert('media', {
        'id': 'ghost-media',
        'tree_id': treeId,
        'person_id': pakA,
        'local_path': file.path,
        'mime': 'image/webp',
        'sort_order': 0,
        'is_primary': 1,
        'created_at': _now,
        'updated_at': _now,
        'deleted_at': _now,
      });

      expect(await repo.getPrimaryPhotoPath(pakA), isNull);
      expect(
        await repo.listPersonMedia(treeId: treeId, personId: pakA),
        isEmpty,
      );
      final graph = await repo.loadGraph(treeId);
      expect(graph.primaryPhotoByPersonId, isEmpty);
    });
  });
}
