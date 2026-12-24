import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sambasku_mobile/core/cache/cache_entry.dart';
import 'package:sambasku_mobile/core/cache/cache_policy.dart';
import 'package:sambasku_mobile/core/cache/response_cache_store_impl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory dir;
  late ResponseCacheStoreImpl store;

  ResponseCacheStoreImpl create({
    String path = inMemoryDatabasePath,
    int maxBudgetBytes = CachePolicy.maxBudgetBytes,
  }) => ResponseCacheStoreImpl(
    databasePath: path,
    maxBudgetBytes: maxBudgetBytes,
    legacyHiveDirectory: () async => dir,
  );

  Future<void> insertRow(
    ResponseCacheStoreImpl target,
    String key, {
    String body = 'x',
    DateTime? lastAccess,
    Object? sizeBytes,
    int schemaVersion = CachePolicy.schemaVersion,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return target.database.insert(ResponseCacheStoreImpl.tableName, {
      'key': key,
      'body': body,
      'cached_at': now,
      'last_access': lastAccess?.millisecondsSinceEpoch ?? now,
      'size_bytes': sizeBytes ?? body.length,
      'scope': 'public',
      'schema_version': schemaVersion,
    });
  }

  Future<Map<String, Map<String, Object?>>> dbRows(
    ResponseCacheStoreImpl target,
  ) async {
    final rows = await target.database.query(ResponseCacheStoreImpl.tableName);
    return {for (final row in rows) row['key']! as String: row};
  }

  /// Index memori harus selalu sama dengan isi tabel.
  Future<void> expectConsistent(
    ResponseCacheStoreImpl target,
    Set<String> keys,
  ) async {
    final rows = await dbRows(target);
    expect(rows.keys.toSet(), keys);
    expect(target.listMeta().map((m) => m.key).toSet(), keys);
    expect(target.entryCount, keys.length);
    expect(
      target.totalBytes,
      rows.values.fold<int>(0, (sum, r) => sum + (r['size_bytes']! as int)),
    );
  }

  /// Beri jarak supaya `lastAccess` (presisi ms) pasti berbeda.
  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 3));

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('response_cache_test');
    store = create();
    await store.open();
  });

  tearDown(() async {
    await store.legacyCleanup;
    await store.close();
    await dir.delete(recursive: true);
  });

  test('open() idempoten, juga bila dipanggil bersamaan', () async {
    expect(store.isOpen, isTrue);
    await store.put(key: 'k', body: 'x');
    await store.open();
    expect(store.entryCount, 1);

    final other = create();
    await Future.wait([other.open(), other.open()]);
    expect(other.isOpen, isTrue);
    await other.legacyCleanup;
    await other.close();
  });

  test('put lalu get → entry utuh', () async {
    await store.put(key: 'GET|/x', body: '{"v":1}');
    final entry = await store.get('GET|/x');

    expect(entry, isNotNull);
    expect(entry!.key, 'GET|/x');
    expect(entry.body, '{"v":1}');
    expect(entry.sizeBytes, 7);
    expect(entry.scope, CacheScope.public);
    expect(entry.schemaVersion, CachePolicy.schemaVersion);
    expect(entry.cachedAt.isUtc, isTrue);
    await expectConsistent(store, {'GET|/x'});
  });

  test('put ulang mengganti body dan ukuran (byte UTF-8)', () async {
    await store.put(key: 'k', body: 'panjang sekali');
    await store.put(key: 'k', body: 'ə');
    expect((await store.get('k'))!.body, 'ə');
    expect(store.totalBytes, 2);
    await expectConsistent(store, {'k'});
  });

  test('put scope user', () async {
    await store.put(key: 'u1', body: 'x', scope: CacheScope.user);
    expect((await store.get('u1'))!.scope, CacheScope.user);
  });

  test('get key tidak ada → null', () async {
    expect(await store.get('tidak-ada'), isNull);
  });

  test(
    'body besar (> 1 potongan, multibyte) utuh lewat get/peekAsync',
    () async {
      final body = '${'aəŋ𝄞' * 200000}akhir';
      await store.put(key: 'besar', body: body);
      expect((await store.get('besar'))!.body == body, isTrue);
      expect((await store.peekAsync('besar'))!.body == body, isTrue);
      // Terlalu besar untuk disimpan di memori demi peek().
      expect(store.peek('besar'), isNull);
    },
  );

  test('peek dan peekAsync tidak menyentuh lastAccess', () async {
    await store.put(key: 'k', body: 'x');
    final before = store.listMeta().single.lastAccess;
    await tick();

    expect(store.peek('k')!.body, 'x');
    expect((await store.peekAsync('k'))!.body, 'x');
    expect(store.peek('k')!.lastAccess, before);
    expect(store.listMeta().single.lastAccess, before);
    expect(
      (await dbRows(store))['k']!['last_access'],
      before.millisecondsSinceEpoch,
    );
  });

  test(
    'peek hanya mengingat 20 body terakhir, peekAsync tetap lengkap',
    () async {
      for (var i = 0; i < 21; i++) {
        await store.put(key: 'k$i', body: 'b$i');
      }
      expect(store.peek('k0'), isNull);
      expect(store.peek('k20')!.body, 'b20');
      expect((await store.peekAsync('k0'))!.body, 'b0');
      expect(await store.peekAsync('tidak-ada'), isNull);
    },
  );

  test('get memperbarui lastAccess di memori dan DB', () async {
    final path = p.join(dir.path, 'touch.db');
    final disk = create(path: path);
    await disk.open();
    await disk.put(key: 'k', body: 'x');
    final before = disk.listMeta().single.lastAccess;
    await tick();

    final entry = await disk.get('k');
    expect(entry!.lastAccess.isAfter(before), isTrue);
    expect(disk.listMeta().single.lastAccess, entry.lastAccess);
    await disk.close(); // menuntaskan tulis last_access yang tertunda

    final reopened = create(path: path);
    await reopened.open();
    expect(
      reopened.listMeta().single.lastAccess.millisecondsSinceEpoch,
      entry.lastAccess.millisecondsSinceEpoch,
    );
    await reopened.legacyCleanup;
    await reopened.close();
  });

  test('last_access ditulis sendiri setelah jeda', () async {
    await store.put(key: 'k', body: 'x');
    await tick();
    final touched = (await store.get('k'))!.lastAccess.millisecondsSinceEpoch;
    expect((await dbRows(store))['k']!['last_access'], lessThan(touched));

    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect((await dbRows(store))['k']!['last_access'], touched);
  });

  test('delete menghapus index dan body', () async {
    await store.put(key: 'k', body: 'x');
    await store.delete('k');
    expect(await store.get('k'), isNull);
    expect(store.peek('k'), isNull);
    await expectConsistent(store, {});
  });

  test('deleteByPrefix hanya prefix cocok', () async {
    await store.put(key: 'GET|/a|1', body: 'x');
    await store.put(key: 'GET|/a|2', body: 'x');
    await store.put(key: 'GET|/b|1', body: 'x');
    await store.deleteByPrefix('GET|/a|');
    expect(await store.get('GET|/a|1'), isNull);
    expect(await store.get('GET|/b|1'), isNotNull);
    await expectConsistent(store, {'GET|/b|1'});
  });

  test('deleteByPrefix: karakter khusus dibaca harfiah', () async {
    const keys = {
      'GET|/a_b?q=1',
      'GET|/aXb?q=1',
      'GET|/50%/x',
      'GET|/50abc/x',
      'GET|/é𝄞/1',
      'GET|/é/1',
      'get|/a_b?q=1',
    };
    for (final (prefix, removed) in [
      ('GET|/a_b?', 'GET|/a_b?q=1'),
      ('GET|/50%/', 'GET|/50%/x'),
      ('GET|/é𝄞', 'GET|/é𝄞/1'),
    ]) {
      await store.wipeAll();
      for (final key in keys) {
        await store.put(key: key, body: 'x');
      }
      await store.deleteByPrefix(prefix);
      await expectConsistent(store, keys.difference({removed}));
    }
  });

  test('wipeScope menghapus scope cocok saja', () async {
    await store.put(key: 'p1', body: 'x');
    await store.put(key: 'u1', body: 'x', scope: CacheScope.user);
    await store.wipeScope(CacheScope.user);
    expect(await store.get('p1'), isNotNull);
    expect(await store.get('u1'), isNull);
    await expectConsistent(store, {'p1'});
  });

  test('wipeAll mengosongkan semuanya', () async {
    await store.put(key: 'a', body: 'x');
    await store.put(key: 'b', body: 'x', scope: CacheScope.user);
    await store.wipeAll();
    expect(store.listMeta(), isEmpty);
    await expectConsistent(store, {});
  });

  test('listMeta diurutkan lastAccess terbaru dulu', () async {
    await store.put(key: 'lama', body: 'x');
    await tick();
    await store.put(key: 'baru', body: 'x');
    expect(store.listMeta().map((m) => m.key), ['baru', 'lama']);
    await tick();
    await store.get('lama');
    expect(store.listMeta().map((m) => m.key), ['lama', 'baru']);
  });

  test('index tanpa baris di DB → get null dan bersihkan', () async {
    await store.put(key: 'yatim', body: 'x');
    await store.database.delete(ResponseCacheStoreImpl.tableName);
    expect(await store.get('yatim'), isNull);
    await expectConsistent(store, {});
  });

  test('body kosong → get null dan bersihkan', () async {
    await store.put(key: 'kosong', body: '');
    expect(store.peek('kosong'), isNull);
    expect(await store.get('kosong'), isNull);
    await expectConsistent(store, {});
  });

  test('evictToBudget: LRU dibuang sampai masuk anggaran', () async {
    final small = create(maxBudgetBytes: 30);
    await small.open();
    for (final key in ['a', 'b', 'c']) {
      await small.put(key: key, body: '0123456789');
      await tick();
    }
    await expectConsistent(small, {'a', 'b', 'c'}); // tepat 30, belum evict

    await small.get('a'); // 'b' jadi yang tertua
    await tick();
    await small.put(key: 'd', body: '0');
    await expectConsistent(small, {'a', 'c', 'd'});
    expect(small.totalBytes, lessThanOrEqualTo(30));
    await small.legacyCleanup;
    await small.close();
  });

  test('evict banyak entri sekaligus melewati batas variabel SQL', () async {
    final small = create(maxBudgetBytes: 1200);
    await small.open();
    await Future.wait([
      for (var i = 0; i < 1200; i++) small.put(key: 'k$i', body: 'x'),
    ]);
    await tick();
    await small.put(key: 'besar', body: 'y' * 1200);
    await expectConsistent(small, {'besar'});
    await small.legacyCleanup;
    await small.close();
  });

  test('entri lebih besar dari anggaran ikut dibuang', () async {
    final small = create(maxBudgetBytes: 5);
    await small.open();
    await small.put(key: 'k', body: '0123456789');
    await expectConsistent(small, {});
    await small.legacyCleanup;
    await small.close();
  });

  test('operasi paralel menjaga index dan DB selaras', () async {
    await Future.wait([
      store.put(key: 'k', body: 'lama'),
      store.get('k'),
      store.delete('k'),
      store.put(key: 'k', body: 'baru'),
      store.get('k'),
      store.put(key: 'x', body: 'x'),
      store.deleteByPrefix('x'),
    ]);
    expect((await store.get('k'))!.body, 'baru');
    await expectConsistent(store, {'k'});
  });

  group('file DB', () {
    late String path;

    setUp(() => path = p.join(dir.path, 'response_cache.db'));

    test('tutup → buka lagi: data dan metadata sama', () async {
      final first = create(path: path);
      await first.open();
      await first.put(key: 'p', body: '{"v":"əŋ"}');
      await first.put(key: 'u', body: 'x', scope: CacheScope.user);
      final before = {for (final m in first.listMeta()) m.key: m.toRow()};
      final total = first.totalBytes;
      await first.close();
      expect(first.isOpen, isFalse);

      final second = create(path: path);
      await second.open();
      expect({for (final m in second.listMeta()) m.key: m.toRow()}, before);
      expect(second.totalBytes, total);
      expect(second.peek('p'), isNull); // body belum dibaca dari disk
      expect((await second.get('p'))!.body, '{"v":"əŋ"}');
      await second.legacyCleanup;
      await second.close();
    });

    test('schema mismatch → open() memicu wipeAll', () async {
      final first = create(path: path);
      await first.open();
      await first.put(key: 'cocok', body: 'x');
      await insertRow(first, 'lama', schemaVersion: 1);
      await first.close();

      final second = create(path: path);
      await second.open();
      await expectConsistent(second, {});
      await second.legacyCleanup;
      await second.close();
    });

    test('baris korup → open() memicu wipeAll', () async {
      final first = create(path: path);
      await first.open();
      await insertRow(first, 'korup', sizeBytes: 'bukan angka');
      await first.close();

      final second = create(path: path);
      await second.open();
      await expectConsistent(second, {});
      await second.legacyCleanup;
      await second.close();
    });

    test('file rusak → dibuat ulang dan tetap bisa dipakai', () async {
      await File(path).writeAsString('bukan sqlite ' * 200);
      final broken = create(path: path);
      await broken.open();
      await broken.put(key: 'k', body: 'x');
      await expectConsistent(broken, {'k'});
      await broken.legacyCleanup;
      await broken.close();
    });
  });

  test('open() menghapus file sisa Hive saja', () async {
    for (final name in ResponseCacheStoreImpl.legacyHiveFileNames) {
      await File(p.join(dir.path, name)).writeAsString('x');
    }
    final keep = File(p.join(dir.path, 'lain.hive'));
    await keep.writeAsString('x');

    final other = create();
    await other.open();
    await other.legacyCleanup;
    expect(dir.listSync().map((f) => p.basename(f.path)), ['lain.hive']);
    await other.close();
  });

  test('gagal menghapus sisa Hive tidak menggagalkan open()', () async {
    final other = ResponseCacheStoreImpl(
      databasePath: inMemoryDatabasePath,
      legacyHiveDirectory: () async => throw const FileSystemException('x'),
    );
    await other.open();
    await other.legacyCleanup;
    expect(other.isOpen, isTrue);
    await other.close();
  });

  test('belum open() → semua operasi jadi no-op / miss', () async {
    final belum = create();
    expect(belum.isOpen, isFalse);

    expect(await belum.get('ada'), isNull);
    await belum.put(key: 'noop', body: 'x');
    await belum.delete('ada');
    await belum.deleteByPrefix('a');
    await belum.wipeScope(CacheScope.public);
    await belum.wipeAll();
    await belum.close();
    expect(belum.listMeta(), isEmpty);
    expect(belum.peek('ada'), isNull);
    expect(await belum.peekAsync('ada'), isNull);
    expect(belum.entryCount, 0);
    expect(belum.totalBytes, 0);
    expect(belum.isOpen, isFalse);
  });

  test('DB tertutup setelah open() → StateError', () async {
    final other = create();
    await other.open();
    await other.legacyCleanup;
    await other.put(key: 'k', body: 'x');
    await other.database.close();
    await expectLater(other.get('k'), throwsStateError);
    await expectLater(other.put(key: 'k2', body: 'x'), throwsStateError);
    await expectLater(other.delete('k'), throwsStateError);
  });

  test('put gagal → entri tidak tersaji sebagai cache', () async {
    await store.put(key: 'k', body: 'lama');
    await store.database.execute(
      'CREATE TRIGGER tolak BEFORE INSERT ON cache_entry '
      "BEGIN SELECT RAISE(ABORT, 'penuh'); END",
    );
    await expectLater(
      store.put(key: 'k', body: 'baru'),
      throwsA(isA<DatabaseException>()),
    );
    expect(await store.get('k'), isNull);
    expect(store.entryCount, 0);
  });
}
