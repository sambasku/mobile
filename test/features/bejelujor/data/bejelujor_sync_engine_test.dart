import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_engine.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// API palsu dengan antrean respons. Hanya pull dan push yang dipakai engine.
class _FakeSyncApi implements BejelujorSyncApi {
  final List<BejelujorPullResult> pullPages = [];
  final List<({String treeId, int since})> pullCalls = [];
  BejelujorSyncException? pullError;

  /// Kalau diisi, pull menunggu future ini (untuk menguji status sedang sync).
  Future<void>? pullGate;

  final List<List<BejelujorSyncOp>> pushCalls = [];
  BejelujorPushResult Function(List<BejelujorSyncOp> ops) onPush = (ops) =>
      BejelujorPushResult(
        // rev 0 = tidak naik (tes flush sederhana tanpa pull lanjutan).
        rev: 0,
        applied: [for (final o in ops) o.opId],
        rejected: const [],
      );

  int? fetchRevValue;
  BejelujorSyncException? fetchRevError;

  @override
  Future<BejelujorPullResult> pull(String treeId, {required int since}) async {
    pullCalls.add((treeId: treeId, since: since));
    if (pullGate != null) await pullGate;
    if (pullError != null) throw pullError!;
    return pullPages.removeAt(0);
  }

  @override
  Future<int> fetchRev(String treeId) async {
    if (fetchRevError != null) throw fetchRevError!;
    return fetchRevValue ?? 0;
  }

  @override
  Future<BejelujorPushResult> push(
    String treeId,
    List<BejelujorSyncOp> ops,
  ) async {
    pushCalls.add(ops);
    return onPush(ops);
  }

  @override
  Future<int> createTree(BejelujorSyncSnapshot snapshot) =>
      throw UnimplementedError();

  @override
  Future<List<BejelujorRemoteTreeSummary>> listMyTrees() =>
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
  Future<({String treeId, String role})> acceptInvite(String token) =>
      throw UnimplementedError();

  @override
  Future<void> declineInvite(String token) => throw UnimplementedError();

  @override
  Future<List<BejelujorPendingInvite>> listPendingInvites() =>
      throw UnimplementedError();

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

BejelujorPullResult _page({
  required int rev,
  bool hasMore = false,
  int? nextSince,
  List<Map<String, Object?>> persons = const [],
  List<Map<String, Object?>> families = const [],
  List<Map<String, Object?>> familyChildren = const [],
  List<Map<String, Object?>> events = const [],
  String? title,
}) => BejelujorPullResult(
  rev: rev,
  myRole: 'owner',
  title: title,
  hasMore: hasMore,
  nextSince: nextSince,
  rows: {
    'persons': persons,
    'families': families,
    'family_children': familyChildren,
    'events': events,
  },
);

const _now = '2026-12-03T00:00:00.000Z';

Map<String, Object?> _person(String id, String name, {String? deletedAt}) => {
  'id': id,
  'name': name,
  'sex': 'M',
  'is_living': null,
  'notes': null,
  'updated_at': _now,
  'deleted_at': deletedAt,
};

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // purge tree memanggil deleteTreeMediaDir lewat path_provider.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => '/tmp/bejelujor-engine-test',
        );
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late BejelujorDatabase db;
  late BejelujorRepository repo;
  late _FakeSyncApi api;
  late BejelujorSyncEngine engine;
  late String treeId;
  late String pakA;

  /// Silsilah online dengan satu orang, belum ada op tertunda.
  Future<void> seedOnlineTree() async {
    final tree = await repo.createTree(
      title: 'Uji',
      ownerUserId: null,
      firstPersonName: 'Pak A',
      firstPersonSex: BejelujorSex.male,
      storageMode: BejelujorStorageMode.online,
    );
    treeId = tree.id;
    pakA = (await repo.loadGraph(treeId)).persons.single.id;
  }

  Future<void> renamePakA(String name) async {
    final graph = await repo.loadGraph(treeId);
    final pak = graph.persons.single;
    await repo.upsertPerson(
      BejelujorPerson(
        id: pak.id,
        treeId: treeId,
        name: name,
        sex: pak.sex,
        updatedAt: pak.updatedAt,
      ),
    );
  }

  Future<List<Map<String, Object?>>> outbox() =>
      db.raw.query('sync_outbox', orderBy: 'created_at, op_id');

  Future<Map<String, Object?>?> personRow(String id) async {
    final rows = await db.raw.query(
      'persons',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : rows.single;
  }

  setUp(() async {
    db = await BejelujorDatabase.openInMemoryForTest();
    repo = BejelujorRepository(db);
    api = _FakeSyncApi();
    engine = BejelujorSyncEngine(db: db, api: api);
  });

  tearDown(() async {
    engine.dispose();
    await db.raw.close();
  });

  group('pull', () {
    test(
      'dua halaman (has_more) menulis semua baris dan menyimpan remote_rev',
      () async {
        await seedOnlineTree();
        api.pullPages.addAll([
          _page(
            rev: 5,
            hasMore: true,
            nextSince: 3,
            persons: [_person('P2', 'Anak')],
          ),
          _page(rev: 5, persons: [_person('P3', 'Cucu')]),
        ]);

        await engine.pull(treeId);

        expect(api.pullCalls.map((c) => c.since), [0, 3]);
        expect(await personRow('P2'), containsPair('name', 'Anak'));
        expect(await personRow('P3'), containsPair('name', 'Cucu'));
        final tree = (await db.raw.query(
          'trees',
          where: 'id = ?',
          whereArgs: [treeId],
        )).single;
        expect(tree['remote_rev'], 5);
        expect(tree['my_role'], 'owner');
      },
    );

    test('baris dengan op tertunda di outbox tidak ditimpa pull', () async {
      await seedOnlineTree();
      await renamePakA('Pak B');
      api.pullPages.add(
        _page(
          rev: 3,
          persons: [_person(pakA, 'Dari server'), _person('P2', 'Anak')],
        ),
      );

      await engine.pull(treeId);

      expect(await personRow(pakA), containsPair('name', 'Pak B'));
      expect(await personRow('P2'), containsPair('name', 'Anak'));
    });

    test('tombstone ditulis sebagai deleted_at, baris tidak dihapus', () async {
      await seedOnlineTree();
      api.pullPages.add(
        _page(rev: 4, persons: [_person('P9', 'Hantu', deletedAt: _now)]),
      );

      await engine.pull(treeId);

      final row = await personRow('P9');
      expect(row, isNotNull);
      expect(row!['deleted_at'], _now);
    });

    test(
      '403/404 menghapus cache tree lokal non-owner dan memberi kode ke notices',
      () async {
        await seedOnlineTree();
        await db.raw.update(
          'trees',
          {'my_role': 'editor'},
          where: 'id = ?',
          whereArgs: [treeId],
        );
        api.pullError = BejelujorSyncException('TREE_NOT_FOUND');
        final codes = <String>[];
        final sub = engine.notices.listen(codes.add);

        await engine.pull(treeId);
        // Stream broadcast mengirim event secara asinkron.
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(
          await db.raw.query('trees', where: 'id = ?', whereArgs: [treeId]),
          isEmpty,
        );
        expect(codes, ['TREE_NOT_FOUND']);
      },
    );

    test(
      'TREE_NOT_FOUND pada owner tidak menghapus cache lokal',
      () async {
        await seedOnlineTree();
        await db.raw.update(
          'trees',
          {'my_role': 'owner'},
          where: 'id = ?',
          whereArgs: [treeId],
        );
        api.pullError = BejelujorSyncException('TREE_NOT_FOUND');
        final codes = <String>[];
        final sub = engine.notices.listen(codes.add);

        await engine.pull(treeId);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(
          await db.raw.query('trees', where: 'id = ?', whereArgs: [treeId]),
          isNotEmpty,
        );
        expect(codes, ['TREE_NOT_FOUND']);
      },
    );
  });

  group('hasRemoteChanges', () {
    test('true kalau fetchRev lebih besar dari remote_rev lokal', () async {
      await seedOnlineTree();
      await db.raw.update(
        'trees',
        {'remote_rev': 3},
        where: 'id = ?',
        whereArgs: [treeId],
      );
      api.fetchRevValue = 5;

      expect(await engine.hasRemoteChanges(treeId), isTrue);
    });

    test('false kalau fetchRev sama atau error jaringan', () async {
      await seedOnlineTree();
      await db.raw.update(
        'trees',
        {'remote_rev': 4},
        where: 'id = ?',
        whereArgs: [treeId],
      );
      api.fetchRevValue = 4;
      expect(await engine.hasRemoteChanges(treeId), isFalse);

      api.fetchRevError = BejelujorSyncException('NETWORK');
      expect(await engine.hasRemoteChanges(treeId), isFalse);
    });
  });

  group('flush', () {
    test('op ditolak hilang dari outbox dan tree di-pull ulang', () async {
      await seedOnlineTree();
      await renamePakA('Pak B');
      final opId = (await outbox()).single['op_id']! as String;

      api.onPush = (ops) => BejelujorPushResult(
        rev: 6,
        applied: const [],
        rejected: [(opId: opId, code: 'ENTITY_DELETED')],
      );
      api.pullPages.add(
        _page(rev: 6, persons: [_person(pakA, 'Pak B', deletedAt: _now)]),
      );
      final codes = <String>[];
      final sub = engine.notices.listen(codes.add);

      await engine.flush(treeId);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(await outbox(), isEmpty);
      expect(api.pullCalls.single.since, 0);
      expect((await personRow(pakA))!['deleted_at'], _now);
      expect(codes, ['ENTITY_DELETED']);
    });

    test('outbox dikirim per 200 op sampai kosong', () async {
      await seedOnlineTree();
      for (var i = 0; i < 201; i++) {
        await db.raw.insert('sync_outbox', {
          'op_id': 'op-${i.toString().padLeft(4, '0')}',
          'tree_id': treeId,
          'entity': 'event',
          'entity_key': 'E$i',
          'action': 'delete',
          'fields_json': null,
          'created_at': _now,
        });
      }

      await engine.flush(treeId);

      expect(api.pushCalls.map((ops) => ops.length), [200, 1]);
      expect(await outbox(), isEmpty);
    });

    test('flush yang naikkan rev lalu pull supaya remote_rev ikut', () async {
      await seedOnlineTree();
      await renamePakA('Pak B');
      api.onPush = (ops) => BejelujorPushResult(
        rev: 4,
        applied: [for (final o in ops) o.opId],
        rejected: const [],
      );
      api.pullPages.add(_page(rev: 4, persons: [_person(pakA, 'Pak B')]));

      await engine.flush(treeId);

      expect(await outbox(), isEmpty);
      expect(api.pullCalls, isNotEmpty);
      final tree = (await db.raw.query(
        'trees',
        where: 'id = ?',
        whereArgs: [treeId],
      )).single;
      expect(tree['remote_rev'], 4);
    });
  });

  test(
    'scheduleFlush men-debounce panggilan berulang menjadi satu flush',
    () async {
      engine.dispose();
      engine = BejelujorSyncEngine(
        db: db,
        api: api,
        debounce: const Duration(milliseconds: 20),
      );
      await seedOnlineTree();
      await renamePakA('Pak B');

      engine.scheduleFlush(treeId);
      engine.scheduleFlush(treeId);
      engine.scheduleFlush(treeId);
      await Future<void>.delayed(const Duration(milliseconds: 120));

      expect(api.pushCalls, hasLength(1));
      expect(await outbox(), isEmpty);
    },
  );

  test('syncNowForUi mengembalikan kode saat push gagal jaringan', () async {
    await seedOnlineTree();
    await renamePakA('Pak B');
    api.pullPages.add(_page(rev: 2));
    api.onPush = (_) => throw BejelujorSyncException('NETWORK');

    final code = await engine.syncNowForUi(treeId);

    expect(code, 'NETWORK');
    expect(await outbox(), isNotEmpty);
  });

  test('isSyncing dan activity menandai pull yang sedang berjalan', () async {
    await seedOnlineTree();
    final gate = Completer<void>();
    api.pullGate = gate.future;
    api.pullPages.add(_page(rev: 2));
    final events = <String>[];
    final sub = engine.activity.listen(events.add);

    final pulling = engine.pull(treeId);
    await Future<void>.delayed(Duration.zero);
    expect(engine.isSyncing(treeId), isTrue);

    gate.complete();
    await pulling;
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(engine.isSyncing(treeId), isFalse);
    expect(events, [treeId, treeId]);
  });

  group('syncNowReport', () {
    test('rev sama dan outbox kosong: changed false', () async {
      await seedOnlineTree();
      api.pullPages.add(_page(rev: 0));

      final report = await engine.syncNowReport(treeId);

      expect(report.code, isNull);
      expect(report.changed, isFalse);
      expect(report.gone, isFalse);
    });

    test('rev naik: changed true', () async {
      await seedOnlineTree();
      api.pullPages.add(_page(rev: 3, persons: [_person('p9', 'Bu B')]));

      final report = await engine.syncNowReport(treeId);

      expect(report.changed, isTrue);
      expect(report.gone, isFalse);
    });

    test('ada outbox tertunda: changed true walau rev tetap', () async {
      await seedOnlineTree();
      await renamePakA('Pak B');
      api.pullPages.add(_page(rev: 0));

      final report = await engine.syncNowReport(treeId);

      expect(report.changed, isTrue);
    });

    test('akses dicabut (non-owner): cache dibuang, gone true', () async {
      await seedOnlineTree();
      await db.raw.update('trees', {'my_role': 'editor'});
      api.pullError = BejelujorSyncException('FORBIDDEN_ROLE');

      final report = await engine.syncNowReport(treeId);

      expect(report.gone, isTrue);
      expect(await personRow(pakA), isNull);
    });

    test('owner tidak dibuang walau server bilang tidak ada', () async {
      await seedOnlineTree();
      await db.raw.update('trees', {'my_role': 'owner'});
      api.pullError = BejelujorSyncException('TREE_NOT_FOUND');

      final report = await engine.syncNowReport(treeId);

      expect(report.gone, isFalse);
      expect(await personRow(pakA), isNotNull);
    });
  });

  test('countPendingOps menghitung op tertunda per tree', () async {
    await seedOnlineTree();
    final before = await repo.countPendingOps(treeId: treeId);

    await renamePakA('Pak B');

    expect(await repo.countPendingOps(treeId: treeId), before + 1);
    expect(await repo.countPendingOps(), before + 1);
  });

  test(
    'syncNow melaporkan error jaringan lewat notices, tidak melempar',
    () async {
      await seedOnlineTree();
      api.pullError = BejelujorSyncException('NETWORK');
      final codes = <String>[];
      final sub = engine.notices.listen(codes.add);

      await engine.syncNow(treeId);
      // Notice lewat stream broadcast: beri satu giliran event sebelum cancel.
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(codes, ['NETWORK']);
    },
  );

  test('judul dari server diterapkan saat pull', () async {
    await seedOnlineTree();
    api.pullPages.add(_page(rev: 3, title: 'Judul Server'));

    await engine.pull(treeId);

    expect((await repo.getTree(treeId))!.title, 'Judul Server');
  });

  test('judul lokal yang belum terkirim tidak ditimpa pull', () async {
    await seedOnlineTree();
    await repo.updateTreeTitle(treeId, 'Judul Lokal');
    api.pullPages.add(_page(rev: 3, title: 'Judul Server'));

    await engine.pull(treeId);

    expect((await repo.getTree(treeId))!.title, 'Judul Lokal');
    expect(await outbox(), hasLength(1));
  });
}
