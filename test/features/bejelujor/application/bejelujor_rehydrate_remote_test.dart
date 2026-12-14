import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/application/bejelujor_rehydrate_remote.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_engine.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _ListApi implements BejelujorSyncApi {
  _ListApi(this.remote);

  final List<BejelujorRemoteTreeSummary> remote;
  final pullCalls = <String>[];

  @override
  Future<List<BejelujorRemoteTreeSummary>> listMyTrees() async => remote;

  @override
  Future<BejelujorPullResult> pull(String treeId, {required int since}) async {
    pullCalls.add(treeId);
    return BejelujorPullResult(
      rev: 1,
      myRole: 'owner',
      hasMore: false,
      nextSince: null,
      rows: const {
        'persons': <Map<String, Object?>>[],
        'families': <Map<String, Object?>>[],
        'family_children': <Map<String, Object?>>[],
        'events': <Map<String, Object?>>[],
        'person_appellations': <Map<String, Object?>>[],
        'person_titles': <Map<String, Object?>>[],
        'clans': <Map<String, Object?>>[],
        'person_clans': <Map<String, Object?>>[],
      },
      title: 'Dari server',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => '/tmp/bejelujor-rehydrate-test',
        );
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

  test('rehydrate membuat stub + pull untuk tree remote yang belum lokal', () async {
    const missingId = '01BJREHYDRATE000000000001';
    final api = _ListApi([
      const BejelujorRemoteTreeSummary(
        id: missingId,
        title: 'Hilang di HP',
        myRole: 'owner',
        rev: 3,
      ),
    ]);
    final engine = BejelujorSyncEngine(db: db, api: api);

    final restored = await rehydrateRemoteBejelujorTrees(
      repo: repo,
      api: api,
      engine: engine,
      ownerUserId: 'user-owner',
    );

    expect(restored, 1);
    expect(api.pullCalls, [missingId]);
    final tree = await repo.getTree(missingId);
    expect(tree?.ownerUserId, 'user-owner');
    expect(tree?.myRole, 'owner');
    expect(tree?.title, 'Dari server');

    engine.dispose();
  });

  test('rehydrate skip tree yang sudah ada lokal', () async {
    final existing = await repo.createTree(
      title: 'Sudah ada',
      ownerUserId: 'user-owner',
    );
    final api = _ListApi([
      BejelujorRemoteTreeSummary(
        id: existing.id,
        title: 'Sudah ada',
        myRole: 'owner',
        rev: 1,
      ),
    ]);
    final engine = BejelujorSyncEngine(db: db, api: api);

    final restored = await rehydrateRemoteBejelujorTrees(
      repo: repo,
      api: api,
      engine: engine,
      ownerUserId: 'user-owner',
    );

    expect(restored, 0);
    expect(api.pullCalls, isEmpty);
    engine.dispose();
  });
}
