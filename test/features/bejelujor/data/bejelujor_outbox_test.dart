import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // deletePerson membersihkan folder media lewat path_provider.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;

  Future<String> createTree(BejelujorStorageMode mode) async {
    final tree = await repo.createTree(
      title: 'Uji',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
      storageMode: mode,
    );
    return tree.id;
  }

  Future<List<Map<String, Object?>>> outbox() =>
      db.raw.query('sync_outbox', orderBy: 'created_at, op_id');

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
  });

  tearDown(() => db.raw.close());

  test(
    'edit nama orang di silsilah online menulis tepat satu op person',
    () async {
      final treeId = await createTree(BejelujorStorageMode.online);
      final graph = await repo.loadGraph(treeId);
      final pak = graph.persons.single;

      await repo.upsertPerson(
        BejelujorPerson(
          id: pak.id,
          treeId: treeId,
          name: 'Pak B',
          sex: pak.sex,
          updatedAt: pak.updatedAt,
        ),
      );

      final rows = await outbox();
      expect(rows, hasLength(1));
      expect(rows.single['tree_id'], treeId);
      expect(rows.single['entity'], 'person');
      expect(rows.single['entity_key'], pak.id);
      expect(rows.single['action'], 'upsert');
      expect(
        jsonDecode(rows.single['fields_json']! as String),
        containsPair('name', 'Pak B'),
      );
    },
  );

  test('edit nama orang di silsilah lokal tidak menulis outbox', () async {
    final treeId = await createTree(BejelujorStorageMode.local);
    final pak = (await repo.loadGraph(treeId)).persons.single;

    await repo.upsertPerson(
      BejelujorPerson(
        id: pak.id,
        treeId: treeId,
        name: 'Pak B',
        sex: pak.sex,
        updatedAt: pak.updatedAt,
      ),
    );

    expect(await outbox(), isEmpty);
  });

  test('hapus orang di silsilah online menulis op delete person', () async {
    final treeId = await createTree(BejelujorStorageMode.online);
    final pak = (await repo.loadGraph(treeId)).persons.single;

    await repo.deletePerson(treeId, pak.id);

    final rows = await outbox();
    expect(
      rows.where((r) => r['entity'] == 'person' && r['action'] == 'delete'),
      hasLength(1),
    );
    expect(
      rows.singleWhere((r) => r['entity'] == 'person')['entity_key'],
      pak.id,
    );
  });

  test(
    'tambah anak di silsilah online menulis person, family, dan family_child',
    () async {
      final treeId = await createTree(BejelujorStorageMode.online);
      final pak = (await repo.loadGraph(treeId)).persons.single;

      await repo.addRelation(
        treeId: treeId,
        fromPersonId: pak.id,
        role: BejelujorRelationRole.son,
        newPersonName: 'Anak',
      );

      final ops = (await outbox())
          .map((r) => '${r['entity']}:${r['action']}')
          .toSet();
      expect(
        ops,
        containsAll(['person:upsert', 'family:upsert', 'family_child:upsert']),
      );
    },
  );

  test(
    'impor GEDCOM ke silsilah online ditolak agar tidak lepas dari outbox',
    () async {
      final treeId = await createTree(BejelujorStorageMode.online);

      await expectLater(
        repo.importGedcom(
          gedcom: '0 HEAD\n0 TRLR',
          ownerUserId: null,
          intoTreeId: treeId,
        ),
        throwsStateError,
      );
      expect(await outbox(), isEmpty);
    },
  );

  test(
    'event pribadi baru di silsilah online menulis op event upsert',
    () async {
      final treeId = await createTree(BejelujorStorageMode.online);
      final pak = (await repo.loadGraph(treeId)).persons.single;

      await repo.upsertPersonEvent(
        treeId: treeId,
        personId: pak.id,
        type: BejelujorEventType.birth,
        dateText: '1950',
        place: 'Samarinda',
      );

      final rows = await outbox();
      expect(rows, hasLength(1));
      expect(rows.single['entity'], 'event');
      expect(rows.single['action'], 'upsert');
      final fields = jsonDecode(rows.single['fields_json']! as String) as Map;
      expect(fields, containsPair('person_id', pak.id));
      expect(fields, containsPair('date_text', '1950'));
      expect(fields, containsPair('place', 'Samarinda'));
    },
  );

  test(
    'ganti judul silsilah online menulis op tree dengan judul dipangkas',
    () async {
      final treeId = await createTree(BejelujorStorageMode.online);

      await repo.updateTreeTitle(treeId, '  Keluarga Baru  ');

      final tree = await repo.getTree(treeId);
      expect(tree!.title, 'Keluarga Baru');
      final rows = await outbox();
      expect(rows, hasLength(1));
      expect(rows.single['entity'], 'tree');
      expect(rows.single['entity_key'], treeId);
      expect(rows.single['action'], 'upsert');
      expect(jsonDecode(rows.single['fields_json']! as String), {
        'title': 'Keluarga Baru',
      });
    },
  );

  test('ganti judul silsilah lokal tidak menulis outbox', () async {
    final treeId = await createTree(BejelujorStorageMode.local);

    await repo.updateTreeTitle(treeId, 'Keluarga Lokal');

    expect((await repo.getTree(treeId))!.title, 'Keluarga Lokal');
    expect(await outbox(), isEmpty);
  });
}
