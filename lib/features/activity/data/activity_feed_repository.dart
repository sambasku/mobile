import 'package:dio/dio.dart';

import '../../../core/cache/cache_entry.dart';
import '../../../core/cache/cache_key.dart';
import '../../../core/cache/cached_json_client.dart';
import '../domain/entities/feed_activity_item.dart';
import 'map_feed_activity.dart';

/// Kategori chips feed beranda (#193). Nilai = query `category` di API.
enum FeedCategory {
  all('all'),
  /// Chip Rekomendasi (#472): trending + baru, disusun server.
  forYou('foryou'),
  correction('correction'),
  explore('explore'),
  jinye('jinye'),
  announcement('announcement'),
  joined('joined');

  const FeedCategory(this.wire);

  /// Nilai `category` yang dikirim ke API.
  final String wire;
}

class ActivityFeedPage {
  const ActivityFeedPage({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  final List<FeedActivityItem> items;
  final String? nextCursor;
  final bool hasMore;
}

class ActivityFeedRepository {
  ActivityFeedRepository(this._dio, {this._cache});

  final Dio _dio;
  final CachedJsonClient? _cache;

  static const path = '/api/v1/activity';

  Future<ActivityFeedPage> list({
    int limit = 20,
    String? cursor,
    bool forceRefresh = false,
    bool excludeSelf = false,
    // #497: id viewer login. Masuk cache key (bukan request) + scope `user`
    // supaya feed hasil exclude_self tidak dipakai ulang akun lain.
    String? viewerKey,
    // #193: filter kategori chips. `all` = tanpa filter (identik dengan
    // request tanpa param - perilaku lama tidak berubah).
    FeedCategory category = FeedCategory.all,
  }) async {
    final query = <String, dynamic>{
      'limit': limit,
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      // #167: server exclude otomatis saat Bearer sah. Flag ini tetap dikirim
      // saat login sebagai pembeda cache key L1 (buildCacheKey memuat query,
      // bukan Authorization) - feed login vs tamu tidak saling menimpa.
      if (excludeSelf) 'exclude_self': '1',
      // #193: kategori ikut masuk cache key L1 -> tiap kategori punya cache
      // terpisah, tidak saling menimpa.
      if (category != FeedCategory.all) 'category': category.wire,
    };
    final cache = _cache;
    final isFirstPage = cursor == null || cursor.isEmpty;

    Future<Map<String, dynamic>> getEnvelope() async {
      final res = await _dio.get<dynamic>(path, queryParameters: query);
      final body = res.data;
      if (body is! Map) {
        throw StateError('Envelope activity tidak valid');
      }
      return Map<String, dynamic>.from(body);
    }

    // #497: server soft-auth menelan token basi -> feed penuh (termasuk karya
    // sendiri) dengan `meta.self_excluded: false`. `GET /users/me` wajib login:
    // 401-nya memicu refresh di AuthInterceptor, lalu feed diulang SEKALI.
    // Masih false = lempar (tidak di-cache, tidak ditampilkan).
    bool leaksSelf(Map<String, dynamic> env) {
      final meta = env['meta'];
      return excludeSelf && meta is Map && meta['self_excluded'] == false;
    }

    Future<Map<String, dynamic>> fetchEnvelope() async {
      var env = await getEnvelope();
      if (leaksSelf(env)) {
        try {
          await _dio.get<dynamic>('/api/v1/users/me');
        } catch (_) {}
        env = await getEnvelope();
        if (leaksSelf(env)) {
          throw StateError('Feed belum mengecualikan karya sendiri');
        }
      }
      return env;
    }

    final Map<String, dynamic> envelope;
    if (cache != null && isFirstPage) {
      final key = buildCacheKey(
        method: 'GET',
        path: path,
        query: {
          ...query,
          if (excludeSelf && viewerKey != null) 'viewer': viewerKey,
        },
      );
      envelope = await cache.getOrFetch(
        key: key,
        cacheClass: CacheClass.feedList,
        scope: excludeSelf ? CacheScope.user : CacheScope.public,
        forceRefresh: forceRefresh,
        fetch: fetchEnvelope,
      );
    } else {
      envelope = await fetchEnvelope();
    }

    final meta = envelope['meta'];
    return ActivityFeedPage(
      items: mapFeedActivityList(envelope['data']),
      nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
      hasMore: meta is Map && meta['has_more'] == true,
    );
  }
}
