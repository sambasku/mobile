import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'cached_json_client.dart';
import 'response_cache_store.dart';
import 'response_cache_store_impl.dart';

part 'cache_providers.g.dart';

/// Dipanggil dari [main] sebelum [runApp].
final responseCacheStoreSingleton = ResponseCacheStoreImpl();

Future<void> initResponseCacheStore() async {
  try {
    await responseCacheStoreSingleton.open();
  } catch (e) {
    // Tanpa cache semua baca jadi miss dan app tetap jalan lewat jaringan
    // (mis. preview web/Windows/Linux, yang tidak didukung sqflite).
    debugPrint('initResponseCacheStore: cache L1 nonaktif: $e');
  }
}

@Riverpod(keepAlive: true)
ResponseCacheStore responseCacheStore(Ref ref) => responseCacheStoreSingleton;

@Riverpod(keepAlive: true)
CachedJsonClient cachedJsonClient(Ref ref) =>
    CachedJsonClient(ref.watch(responseCacheStoreProvider));
