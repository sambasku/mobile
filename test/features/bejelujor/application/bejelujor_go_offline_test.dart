import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/application/bejelujor_go_offline.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeApi implements BejelujorSyncApi {
  final List<String> deleted = [];
  BejelujorSyncException? deleteError;

  @override
  Future<void> deleteTree(String treeId) async {
    if (deleteError != null) throw deleteError!;
    deleted.add(treeId);
  }

  @override
  Future<int> createTree(BejelujorSyncSnapshot snapshot) =>
      throw UnimplementedError();

  @override
  Future<List<BejelujorRemoteTreeSummary>> listMyTrees() =>
      throw UnimplementedError();

  @override
  Future<BejelujorPullResult> pull(String treeId, {required int since}) =>
      throw UnimplementedError();

  @override
  Future<int> fetchRev(String treeId) => throw UnimplementedError();

  @override
  Future<BejelujorPushResult> push(String treeId, List<BejelujorSyncOp> ops) =>
      throw UnimplementedError();

  @override
  Future<({String id, int rev})> forkTree(String treeId) =>
      throw UnimplementedError();
  @override
  Future<List<Map<String, dynamic>>> listHistory(
    String treeId, {
    String? entity,
    String? entityId,
    int limit = 50,
  }) =>
      throw UnimplementedError();


  @override
  Future<List<BejelujorTreeMember>> listMembers(String treeId) =>
      throw UnimplementedError();

  @override
  Future<BejelujorTreeInvite> createInvite({
    required String treeId,
    required String role,
    String? username,
  }) =>
      throw UnimplementedError();

  @override
  Future<List<BejelujorPendingInvite>> listPendingInvites() =>
      throw UnimplementedError();

  @override
  Future<({String treeId, String role})> acceptInvite(String token) =>
      throw UnimplementedError();

  @override
  Future<void> declineInvite(String token) => throw UnimplementedError();

  @override
  Future<int> linkPersonUser({
    required String treeId,
    required String personId,
    required String userId,
  }) =>
      throw UnimplementedError();

  @override
  Future<int> unlinkPersonUser({
    required String treeId,
    required String personId,
  }) =>
      throw UnimplementedError();

  @override
  Future<void> revokeMember({
    required String treeId,
    required String userId,
  }) =>
      throw UnimplementedError();

  @override
  Future<({String slug, String url, bool includeLiving})> createPublicShare({
    required String treeId,
    bool includeLiving = false,
  }) =>
      throw UnimplementedError();

  @override
  Future<({String newOwnerUserId, String myRole})> transferOwnership({
    required String treeId,
    required String newOwnerUserId,
    String? password,
    String? appleAuthorizationCode,
  }) =>
      throw UnimplementedError();
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => '/tmp/bejelujor-go-offline-test',
        );
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;
  late _FakeApi api;
  late BejelujorGoOffline goOffline;
  late String treeId;

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
    api = _FakeApi();
    final tree = await repo.createTree(
      title: 'Cloud',
      ownerUserId: 'u1',
      firstPersonName: 'A',
    );
    treeId = tree.id;
    await db.raw.update(
      'trees',
      {'storage_mode': 'online', 'my_role': 'owner', 'remote_rev': 5},
      where: 'id = ?',
      whereArgs: [treeId],
    );
    await db.raw.insert('sync_outbox', {
      'op_id': 'op-offline',
      'tree_id': treeId,
      'entity': 'person',
      'entity_key': 'p',
      'action': 'upsert',
      'fields_json': '{}',
      'created_at': '2026-12-04T00:00:00.000Z',
    });
    goOffline = BejelujorGoOffline(db: db, api: api);
  });

  tearDown(() => db.raw.close());

  test('sukses: DELETE server lalu mode lokal + outbox kosong', () async {
    await goOffline.run(treeId);

    expect(api.deleted, [treeId]);
    final tree = await repo.getTree(treeId);
    expect(tree?.storageMode, BejelujorStorageMode.local);
    expect(tree?.myRole, isNull);
    final outbox = await db.raw.query(
      'sync_outbox',
      where: 'tree_id = ?',
      whereArgs: [treeId],
    );
    expect(outbox, isEmpty);
    final persons = await db.raw.query(
      'persons',
      where: 'tree_id = ?',
      whereArgs: [treeId],
    );
    expect(persons, isNotEmpty);
  });

  test('gagal DELETE: mode tetap online dan outbox utuh', () async {
    api.deleteError = BejelujorSyncException('NETWORK');
    await expectLater(
      () => goOffline.run(treeId),
      throwsA(isA<BejelujorSyncException>()),
    );
    final tree = await repo.getTree(treeId);
    expect(tree?.storageMode, BejelujorStorageMode.online);
    final outbox = await db.raw.query(
      'sync_outbox',
      where: 'tree_id = ?',
      whereArgs: [treeId],
    );
    expect(outbox, hasLength(1));
  });
}
