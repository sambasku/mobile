import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:sambasku_mobile/core/cache/cache_entry.dart';
import 'package:sambasku_mobile/core/cache/cache_policy.dart';
import 'package:sambasku_mobile/core/cache/response_cache_store_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ResponseCacheStoreImpl store;
  late Box<dynamic> indexBox;
  late Box<dynamic> bodyBox;

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('response_cache_test');
    Hive.init(dir.path);
  });

  setUp(() async {
    store = ResponseCacheStoreImpl();
    await store.open();
    await store.wipeAll();
    indexBox = Hive.box<dynamic>(ResponseCacheStoreImpl.indexBoxName);
    bodyBox = Hive.box<dynamic>(ResponseCacheStoreImpl.bodyBoxName);
  });

  tearDown(() async {
    await store.wipeAll();
  });

  test('open() idempoten', () async {
    expect(store.isOpen, isTrue);
    await store.open(); // panggil kedua tidak melempar
    expect(store.isOpen, isTrue);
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
    expect(store.entryCount, 1);
    expect(store.totalBytes, 7);
  });

  test('put scope user', () async {
    await store.put(key: 'u1', body: 'x', scope: CacheScope.user);
    final entry = await store.get('u1');
    expect(entry!.scope, CacheScope.user);
  });

  test('get key tidak ada → null', () async {
    expect(await store.get('tidak-ada'), isNull);
  });

  test('peek tidak menyentuh lastAccess', () async {
    await store.put(key: 'k', body: 'x');
    // bekukan lastAccess di masa lalu
    final frozen = DateTime(2020, 1, 1).toUtc();
    final raw = Map<String, dynamic>.from(indexBox.get('k') as Map);
    raw['lastAccess'] = frozen.toIso8601String();
    await indexBox.put('k', raw);

    final peeked = store.peek('k');
    expect(peeked, isNotNull);
    expect(peeked!.lastAccess, frozen);
    // peek tidak menulis ulang
    final rawAfter = indexBox.get('k') as Map;
    expect(rawAfter['lastAccess'], frozen.toIso8601String());
  });

  test('get memperbarui lastAccess', () async {
    await store.put(key: 'k', body: 'x');
    final frozen = DateTime(2020, 1, 1).toUtc();
    final raw = Map<String, dynamic>.from(indexBox.get('k') as Map);
    raw['lastAccess'] = frozen.toIso8601String();
    await indexBox.put('k', raw);

    final entry = await store.get('k');
    expect(entry!.lastAccess.isAfter(frozen), isTrue);
  });

  test('delete menghapus index dan body', () async {
    await store.put(key: 'k', body: 'x');
    await store.delete('k');
    expect(await store.get('k'), isNull);
    expect(indexBox.get('k'), isNull);
    expect(bodyBox.get('k'), isNull);
    expect(store.entryCount, 0);
  });

  test('deleteByPrefix hanya prefix cocok', () async {
    await store.put(key: 'GET|/a|1', body: 'x');
    await store.put(key: 'GET|/a|2', body: 'x');
    await store.put(key: 'GET|/b|1', body: 'x');
    await store.deleteByPrefix('GET|/a|');
    expect(await store.get('GET|/a|1'), isNull);
    expect(await store.get('GET|/a|2'), isNull);
    expect(await store.get('GET|/b|1'), isNotNull);
  });

  test('wipeScope menghapus scope cocok saja', () async {
    await store.put(key: 'p1', body: 'x');
    await store.put(key: 'u1', body: 'x', scope: CacheScope.user);
    await store.wipeScope(CacheScope.user);
    expect(await store.get('p1'), isNotNull);
    expect(await store.get('u1'), isNull);
  });

  test('wipeAll mengosongkan semuanya', () async {
    await store.put(key: 'a', body: 'x');
    await store.put(key: 'b', body: 'x', scope: CacheScope.user);
    await store.wipeAll();
    expect(store.entryCount, 0);
    expect(store.totalBytes, 0);
    expect(store.listMeta(), isEmpty);
  });

  test('listMeta diurutkan lastAccess terbaru dulu', () async {
    await store.put(key: 'lama', body: 'x');
    await store.put(key: 'baru', body: 'x');
    final now = DateTime.now().toUtc();
    void setLastAccess(String key, DateTime t) {
      final raw = Map<String, dynamic>.from(indexBox.get(key) as Map);
      raw['lastAccess'] = t.toIso8601String();
      indexBox.put(key, raw);
    }

    setLastAccess('lama', now.subtract(const Duration(hours: 1)));
    setLastAccess('baru', now);

    final metas = store.listMeta();
    expect(metas.map((m) => m.key).toList(), ['baru', 'lama']);
  });

  test('index tanpa body → get null dan bersihkan kedua box', () async {
    // seed index saja tanpa body
    final now = DateTime.now().toUtc();
    await indexBox.put('yatim', {
      'cachedAt': now.toIso8601String(),
      'lastAccess': now.toIso8601String(),
      'size': 1,
      'scope': 'public',
      'schemaVersion': CachePolicy.schemaVersion,
    });
    expect(await store.get('yatim'), isNull);
    expect(indexBox.get('yatim'), isNull);
    expect(bodyBox.get('yatim'), isNull);
  });

  test('schema mismatch di index → open() memicu wipeAll', () async {
    final store2 = ResponseCacheStoreImpl();
    final now = DateTime.now().toUtc();
    await indexBox.put('lama', {
      'cachedAt': now.toIso8601String(),
      'lastAccess': now.toIso8601String(),
      'size': 1,
      'scope': 'public',
      'schemaVersion': 1, // versi kuno
    });
    await bodyBox.put('lama', 'x');

    await store2.open();

    expect(await store2.get('lama'), isNull);
    expect(indexBox.get('lama'), isNull);
    expect(bodyBox.get('lama'), isNull);
  });

  test('index korup (bukan Map) → open() memicu wipeAll', () async {
    final store2 = ResponseCacheStoreImpl();
    await indexBox.put('korup', 42);
    await bodyBox.put('korup', 'x');

    await store2.open();

    expect(indexBox.get('korup'), isNull);
    expect(bodyBox.get('korup'), isNull);
  });

  test('belum open() → semua operasi jadi no-op / miss', () async {
    await store.put(key: 'ada', body: 'x');
    final before = store.entryCount;

    final belum = ResponseCacheStoreImpl();
    expect(belum.isOpen, isFalse);

    expect(await belum.get('ada'), isNull);
    await belum.put(key: 'noop', body: 'x');
    expect(indexBox.get('noop'), isNull);
    await belum.delete('ada');
    expect(await store.get('ada'), isNotNull);
    await belum.deleteByPrefix('a');
    expect(await store.get('ada'), isNotNull);
    await belum.wipeScope(CacheScope.public);
    expect(await store.get('ada'), isNotNull);
    await belum.wipeAll();
    expect(store.entryCount, before);
    expect(belum.listMeta(), isEmpty);
    expect(belum.peek('ada'), isNull);
    expect(belum.entryCount, 0);
    expect(belum.totalBytes, 0);
  });

  test('key non-String di index diabaikan listMeta/totalBytes', () async {
    final now = DateTime.now().toUtc();
    await indexBox.put(1, {
      'cachedAt': now.toIso8601String(),
      'lastAccess': now.toIso8601String(),
      'size': 100,
      'scope': 'public',
      'schemaVersion': CachePolicy.schemaVersion,
    });
    await bodyBox.put(1, 'x');

    // entryCount menghitung semua key box (termasuk int)
    expect(store.entryCount, 1);
    expect(store.listMeta(), isEmpty);
    expect(store.totalBytes, 0);
  });

  test('index raw non-Map di String key diabaikan wipeScope/totalBytes',
      () async {
    await indexBox.put('bukan-map', 42);
    final now = DateTime.now().toUtc();
    await indexBox.put('valid', {
      'cachedAt': now.toIso8601String(),
      'lastAccess': now.toIso8601String(),
      'size': 5,
      'scope': 'public',
      'schemaVersion': CachePolicy.schemaVersion,
    });
    await bodyBox.put('valid', 'hello');

    await store.wipeScope(CacheScope.public);
    expect(await store.get('valid'), isNull);
    expect(indexBox.get('bukan-map'), 42); // tidak tersentuh

    expect(store.totalBytes, 0); // non-Map diabaikan
    expect(store.entryCount, 1);
  });

  test('evictToBudget: total > 40MB → evict LRU sampai masuk anggaran',
      () async {
    final now = DateTime.now().toUtc();
    // Anggaran = 40 * 1024 * 1024 = 41.943.040 byte.
    // 42 entry normal 1MB + 1 entry lastAccess rusak (epoch 1970) 1MB
    // = 43.000.000 byte + 1 byte entry baru > anggaran → evict 2 terlama.
    for (var i = 0; i < 42; i++) {
      // e0 pakai size string: jalur int.tryParse fallback saat skor evict.
      await indexBox.put('e$i', {
        'cachedAt': now.toIso8601String(),
        'lastAccess': now.add(Duration(seconds: i)).toIso8601String(),
        'size': i == 0 ? '1000000' : 1000000,
        'scope': 'public',
        'schemaVersion': CachePolicy.schemaVersion,
      });
      await bodyBox.put('e$i', 'x');
    }
    await indexBox.put('epoch', {
      'cachedAt': now.toIso8601String(),
      'lastAccess': 'bukan-tanggal',
      'size': 1000000,
      'scope': 'public',
      'schemaVersion': CachePolicy.schemaVersion,
    });
    await bodyBox.put('epoch', 'x');
    expect(store.entryCount, 43);

    // put ini menambah 1 byte → total 43.000.001 > 41.943.040 → evict.
    await store.put(key: 'baru', body: 'x');

    // 43 seed + 1 baru - 2 evicted = 42 entry.
    expect(store.entryCount, 42);
    expect(store.totalBytes, 41000001);
    expect(
      store.totalBytes,
      lessThanOrEqualTo(CachePolicy.maxBudgetBytes),
    );
    // Entry termuda + baru selamat; 'epoch' (lastAccess rusak → 1970)
    // dan e0 (tertua di antara seed normal) di-evict duluan.
    expect(store.peek('epoch'), isNull);
    expect(store.peek('e0'), isNull);
    expect(store.peek('baru'), isNotNull);
    expect(store.peek('e41'), isNotNull);
  });

  test('box tertutup setelah open() → StateError dari getter box', () async {
    await store.put(key: 'k', body: 'x');

    await bodyBox.close();
    await expectLater(store.get('k'), throwsStateError);
    await expectLater(store.put(key: 'k2', body: 'x'), throwsStateError);

    await indexBox.close();
    await expectLater(store.get('k'), throwsStateError);

    // Pulihkan box + store untuk tearDown dan test berikutnya.
    await Hive.openBox<dynamic>(ResponseCacheStoreImpl.indexBoxName);
    await Hive.openBox<dynamic>(ResponseCacheStoreImpl.bodyBoxName);
    store = ResponseCacheStoreImpl();
    await store.open();
    indexBox = Hive.box<dynamic>(ResponseCacheStoreImpl.indexBoxName);
    bodyBox = Hive.box<dynamic>(ResponseCacheStoreImpl.bodyBoxName);
    expect(store.isOpen, isTrue);
  });
}
