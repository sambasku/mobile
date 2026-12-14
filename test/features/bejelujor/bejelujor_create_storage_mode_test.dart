import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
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

  test('createTree tanpa mode memakai local', () async {
    final tree = await repo.createTree(title: 'Uji', ownerUserId: null);

    final row = (await db.raw.query(
      'trees',
      columns: ['storage_mode'],
      where: 'id = ?',
      whereArgs: [tree.id],
    )).single;
    expect(row['storage_mode'], 'local');
  });

  test('listTrees memuat storage_mode (bukan default local)', () async {
    final tree = await repo.createTree(title: 'Uji', ownerUserId: 'u1');
    await db.raw.update(
      'trees',
      {'storage_mode': 'online'},
      where: 'id = ?',
      whereArgs: [tree.id],
    );

    final listed = await repo.listTrees(ownerUserId: 'u1');
    expect(listed.single.tree.id, tree.id);
    expect(listed.single.tree.storageMode, BejelujorStorageMode.online);
  });

  test('createTree menyimpan jenis kelamin orang pertama', () async {
    final tree = await repo.createTree(
      title: 'Uji',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );

    final row = (await db.raw.query(
      'persons',
      columns: ['name', 'sex'],
      where: 'tree_id = ?',
      whereArgs: [tree.id],
    )).single;
    expect(row['name'], 'Pak A');
    expect(row['sex'], 'M');
  });

  test('ensureOnlineStub menyimpan my_role dan mode online', () async {
    await repo.ensureOnlineStub(
      treeId: '01BJINVITESTUB000000000001',
      ownerUserId: 'u2',
      myRole: 'editor',
      title: 'Undangan',
    );
    final tree = await repo.getTree('01BJINVITESTUB000000000001');
    expect(tree?.storageMode, BejelujorStorageMode.online);
    expect(tree?.myRole, 'editor');
    expect(tree?.ownerUserId, 'u2');
  });

  test(
    'ensureOnlineStub menolak overwrite tree milik akun lokal lain',
    () async {
      const treeId = '01BJINVITESTUB000000000002';
      await repo.ensureOnlineStub(
        treeId: treeId,
        ownerUserId: 'owner-a',
        myRole: 'owner',
        title: 'Milik A',
      );

      expect(
        () => repo.ensureOnlineStub(
          treeId: treeId,
          ownerUserId: 'invitee-b',
          myRole: 'editor',
        ),
        throwsA(
          isA<BejelujorSyncException>().having(
            (e) => e.code,
            'code',
            'TREE_LOCAL_ACCOUNT_COLLISION',
          ),
        ),
      );

      final tree = await repo.getTree(treeId);
      expect(tree?.ownerUserId, 'owner-a');
      expect(tree?.myRole, 'owner');
    },
  );

  test(
    'ensureOnlineStub akun sama boleh update my_role tanpa ganti partition',
    () async {
      const treeId = '01BJINVITESTUB000000000003';
      await repo.ensureOnlineStub(
        treeId: treeId,
        ownerUserId: 'u1',
        myRole: 'viewer',
      );
      await repo.ensureOnlineStub(
        treeId: treeId,
        ownerUserId: 'u1',
        myRole: 'editor',
      );
      final tree = await repo.getTree(treeId);
      expect(tree?.ownerUserId, 'u1');
      expect(tree?.myRole, 'editor');
    },
  );
}
