import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/cache/cache_entry.dart';
import 'package:sambasku_mobile/core/cache/cache_policy.dart';
import 'package:sambasku_mobile/core/cache/cached_json_client.dart';
import 'package:sambasku_mobile/core/cache/response_cache_store.dart';

class _FakeStore implements ResponseCacheStore {
  final Map<String, CacheEntry> entries = {};

  @override
  Future<CacheEntry?> get(String key) async => entries[key];

  @override
  Future<void> put({
    required String key,
    required String body,
    CacheScope scope = CacheScope.public,
  }) async {
    final now = DateTime.now().toUtc();
    entries[key] = CacheEntry(
      key: key,
      body: body,
      cachedAt: now,
      lastAccess: now,
      sizeBytes: body.length,
      scope: scope,
      schemaVersion: CachePolicy.schemaVersion,
    );
  }

  @override
  Future<void> delete(String key) async => entries.remove(key);

  @override
  Future<void> deleteByPrefix(String prefix) async =>
      entries.removeWhere((k, _) => k.startsWith(prefix));

  @override
  Future<void> wipeScope(CacheScope scope) async =>
      entries.removeWhere((_, e) => e.scope == scope);

  @override
  Future<void> wipeAll() async => entries.clear();

  @override
  Future<void> open() async {}

  @override
  List<CacheEntryMeta> listMeta() =>
      entries.values.map((e) => e.meta).toList();

  @override
  CacheEntry? peek(String key) => entries[key];

  @override
  Future<CacheEntry?> peekAsync(String key) async => peek(key);

  @override
  int get entryCount => entries.length;

  @override
  int get totalBytes =>
      entries.values.fold(0, (sum, e) => sum + e.sizeBytes);

  void seed(String key, String body, {Duration age = Duration.zero}) {
    final now = DateTime.now().toUtc();
    entries[key] = CacheEntry(
      key: key,
      body: body,
      cachedAt: now.subtract(age),
      lastAccess: now,
      sizeBytes: body.length,
      scope: CacheScope.public,
      schemaVersion: CachePolicy.schemaVersion,
    );
  }
}

void main() {
  late _FakeStore store;
  late CachedJsonClient client;

  setUp(() {
    store = _FakeStore();
    client = CachedJsonClient(store);
  });

  test('fresh entry → HIT tanpa memanggil fetch', () async {
    store.seed('GET|/x', jsonEncode({'v': 1}));
    var fetched = 0;

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      fetch: () async {
        fetched++;
        return {'v': 2};
      },
    );

    expect(data['v'], 1);
    expect(fetched, 0);
  });

  test('stale entry → sajikan stale + revalidate background', () async {
    store.seed(
      'GET|/x',
      jsonEncode({'v': 1}),
      age: const Duration(minutes: 3), // > fresh 2 menit, < staleMax 1 jam
    );
    var fetched = 0;

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      fetch: () async {
        fetched++;
        return {'v': 2};
      },
    );

    expect(data['v'], 1);
    // beri waktu revalidate unawaited selesai
    await Future<void>.delayed(Duration.zero);
    expect(fetched, 1);
    final updated = await store.get('GET|/x');
    expect(jsonDecode(updated!.body)['v'], 2);
  });

  test('revalidate gagal tidak melempar', () async {
    store.seed(
      'GET|/x',
      jsonEncode({'v': 1}),
      age: const Duration(minutes: 3),
    );

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      fetch: () async => throw StateError('boom'),
    );

    expect(data['v'], 1);
    await Future<void>.delayed(Duration.zero);
    final entry = await store.get('GET|/x');
    expect(jsonDecode(entry!.body)['v'], 1); // tidak tertimpa
  });

  test('expired entry → fetch sinkron + put', () async {
    store.seed(
      'GET|/x',
      jsonEncode({'v': 1}),
      age: const Duration(hours: 2), // > staleMax feedList 1 jam
    );

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      fetch: () async => {'v': 3},
    );

    expect(data['v'], 3);
    final entry = await store.get('GET|/x');
    expect(jsonDecode(entry!.body)['v'], 3);
  });

  test('body rusak → entry dihapus lalu fetch', () async {
    store.seed('GET|/x', 'bukan json');
    var fetched = 0;

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      fetch: () async {
        fetched++;
        return {'v': 9};
      },
    );

    expect(data['v'], 9);
    expect(fetched, 1);
    final entry = await store.get('GET|/x');
    expect(jsonDecode(entry!.body)['v'], 9);
  });

  test('JSON array (bukan map) → dianggap miss', () async {
    store.seed('GET|/x', '[1,2,3]');

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      fetch: () async => {'v': 4},
    );

    expect(data['v'], 4);
  });

  test('forceRefresh → lewati cache, fetch + put', () async {
    store.seed('GET|/x', jsonEncode({'v': 1}));

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      forceRefresh: true,
      fetch: () async => {'v': 5},
    );

    expect(data['v'], 5);
    final entry = await store.get('GET|/x');
    expect(jsonDecode(entry!.body)['v'], 5);
  });

  test('fetch gagal + ada stale → DEGRADED sajikan stale', () async {
    store.seed(
      'GET|/x',
      jsonEncode({'v': 1}),
      age: const Duration(minutes: 3),
    );

    final data = await client.getOrFetch(
      key: 'GET|/x',
      cacheClass: CacheClass.feedList,
      forceRefresh: true,
      fetch: () async => throw StateError('offline'),
    );

    expect(data['v'], 1);
  });

  test('fetch gagal + entry expired → rethrow', () async {
    store.seed(
      'GET|/x',
      jsonEncode({'v': 1}),
      age: const Duration(hours: 2),
    );

    await expectLater(
      client.getOrFetch(
        key: 'GET|/x',
        cacheClass: CacheClass.feedList,
        forceRefresh: true,
        fetch: () async => throw StateError('offline'),
      ),
      throwsStateError,
    );
  });

  test('fetch gagal + tanpa entry → rethrow', () async {
    await expectLater(
      client.getOrFetch(
        key: 'GET|/none',
        cacheClass: CacheClass.feedList,
        fetch: () async => throw StateError('offline'),
      ),
      throwsStateError,
    );
  });

  test('fetch gagal + entry rusak → rethrow (bukan sajikan)', () async {
    store.seed('GET|/x', 'bukan json');

    await expectLater(
      client.getOrFetch(
        key: 'GET|/x',
        cacheClass: CacheClass.feedList,
        forceRefresh: true,
        fetch: () async => throw StateError('offline'),
      ),
      throwsStateError,
    );
  });

  group('shouldCacheDioResponse', () {
    Response<dynamic> res(int? code) =>
        Response<dynamic>(requestOptions: RequestOptions(), statusCode: code);

    test('2xx boleh', () {
      expect(shouldCacheDioResponse(res(200)), isTrue);
      expect(shouldCacheDioResponse(res(204)), isTrue);
      expect(shouldCacheDioResponse(res(299)), isTrue);
    });

    test('429/5xx/3xx/null tidak boleh', () {
      expect(shouldCacheDioResponse(res(429)), isFalse);
      expect(shouldCacheDioResponse(res(500)), isFalse);
      expect(shouldCacheDioResponse(res(503)), isFalse);
      expect(shouldCacheDioResponse(res(304)), isFalse);
      expect(shouldCacheDioResponse(res(null)), isFalse);
    });
  });

  test('isNegativeCacheStatus hanya 404', () {
    expect(isNegativeCacheStatus(404), isTrue);
    expect(isNegativeCacheStatus(200), isFalse);
    expect(isNegativeCacheStatus(null), isFalse);
  });
}
