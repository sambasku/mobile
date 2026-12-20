import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/application/bejelujor_go_online.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_engine.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// API palsu: createTree bisa dibuat gagal, pull membaca antrean halaman.
class _FakeApi implements BejelujorSyncApi {
  BejelujorSyncException? createError;
  int createRev = 1;
  bool hangPull = false;
  final List<BejelujorSyncSnapshot> createCalls = [];
  final List<BejelujorPullResult> pullPages = [];
  final List<int> pullSince = [];

  @override
  Future<int> createTree(BejelujorSyncSnapshot snapshot) async {
    createCalls.add(snapshot);
    if (createError != null) throw createError!;
    return createRev;
  }

  @override
  Future<List<BejelujorRemoteTreeSummary>> listMyTrees() =>
      throw UnimplementedError();

  @override
  Future<BejelujorPullResult> pull(String treeId, {required int since}) async {
    pullSince.add(since);
    if (hangPull) {
      return Completer<BejelujorPullResult>().future;
    }
    return pullPages.removeAt(0);
  }

  @override
  Future<int> fetchRev(String treeId) => throw UnimplementedError();

  @override
  Future<BejelujorPushResult> push(String treeId, List<BejelujorSyncOp> ops) =>
      throw UnimplementedError();

  @override
  Future<void> deleteTree(String treeId) => throw UnimplementedError();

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

BejelujorPullResult _emptyPage(int rev) => BejelujorPullResult(
  rev: rev,
  myRole: 'owner',
  hasMore: false,
  nextSince: null,
  rows: const {
    'persons': [],
    'families': [],
    'family_children': [],
    'events': [],
  },
);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => '/tmp/bejelujor-go-online-test',
        );
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;
  late _FakeApi api;
  late BejelujorGoOnline goOnline;
  late String treeId;

  Future<String> storageModeOf(String id) async {
    final rows = await db.raw.query(
      'trees',
      columns: ['storage_mode'],
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.single['storage_mode']! as String;
  }

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
    api = _FakeApi();
    final tree = await repo.createTree(
      title: 'Keluarga Uji',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
    );
    treeId = tree.id;
    goOnline = BejelujorGoOnline(
      db: db,
      api: api,
      engine: BejelujorSyncEngine(db: db, api: api),
    );
  });

  tearDown(() => db.raw.close());

  test(
    'sukses: snapshot dikirim, mode jadi online, lalu pull dari rev server',
    () async {
      api.createRev = 1;
      api.pullPages.add(_emptyPage(1));

      await goOnline.run(treeId);
      await _waitFor(() => api.pullSince.length == 1);

      expect(api.createCalls.single.tree['id'], treeId);
      expect(api.createCalls.single.persons, hasLength(1));
      expect(await storageModeOf(treeId), 'online');
      final tree = (await db.raw.query(
        'trees',
        where: 'id = ?',
        whereArgs: [treeId],
      )).single;
      expect(tree['my_role'], 'owner');
      expect(tree['remote_rev'], 1);
      expect(api.pullSince, [1]);
    },
  );

  test('gagal: silsilah tetap lokal dan tidak ada yang berubah', () async {
    api.createError = BejelujorSyncException('NETWORK');

    await expectLater(
      goOnline.run(treeId),
      throwsA(
        isA<BejelujorSyncException>().having((e) => e.code, 'code', 'NETWORK'),
      ),
    );

    expect(await storageModeOf(treeId), 'local');
    expect(api.pullSince, isEmpty);
    expect(
      await db.raw.query('persons', where: 'tree_id = ?', whereArgs: [treeId]),
      hasLength(1),
    );
  });

  test(
    'TREE_EXISTS dianggap sukses: mode online dan pull penuh dari 0',
    () async {
      api.createError = BejelujorSyncException('TREE_EXISTS');
      api.pullPages.add(_emptyPage(4));

      await goOnline.run(treeId);
      await _waitFor(() => api.pullSince.length == 1);

      expect(await storageModeOf(treeId), 'online');
      expect(api.pullSince, [0]);
      final tree = (await db.raw.query(
        'trees',
        where: 'id = ?',
        whereArgs: [treeId],
      )).single;
      expect(tree['remote_rev'], 4);
    },
  );

  test(
    'silsilah lebih besar dari batas ditolak sebelum mengirim apa pun',
    () async {
      final big = BejelujorGoOnline(
        db: db,
        api: api,
        engine: BejelujorSyncEngine(db: db, api: api),
        maxPersons: 0,
      );

      await expectLater(
        big.run(treeId),
        throwsA(
          isA<BejelujorSyncException>().having(
            (e) => e.code,
            'code',
            'TREE_TOO_LARGE',
          ),
        ),
      );

      expect(api.createCalls, isEmpty);
      expect(await storageModeOf(treeId), 'local');
    },
  );

  test(
    'pull macet: mode tetap online dan run selesai tanpa menunggu pull',
    () async {
      api.hangPull = true;
      final timed = BejelujorGoOnline(
        db: db,
        api: api,
        engine: BejelujorSyncEngine(db: db, api: api),
        pullTimeout: const Duration(milliseconds: 40),
      );

      await timed.run(treeId).timeout(const Duration(milliseconds: 200));

      expect(await storageModeOf(treeId), 'online');
      expect(api.createCalls, hasLength(1));
    },
  );
}

Future<void> _waitFor(bool Function() ready) async {
  for (var i = 0; i < 50; i++) {
    if (ready()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  fail('kondisi tidak terpenuhi');
}
