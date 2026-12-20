import 'package:dio/dio.dart';

import '../domain/hashtag_timeline.dart';

class HashtagRepository {
  HashtagRepository(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/hashtags';

  Future<HashtagTimelineResult> fetchTimeline({
    required String tag,
    int limit = 20,
    String? cursor,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$tag/timeline',
      queryParameters: {
        'limit': limit,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final data = res.data?['data'];
    if (data is! Map) {
      throw StateError('Envelope timeline hashtag tidak valid');
    }
    final rawItems = data['items'];
    final items = <HashtagTimelineItem>[];
    if (rawItems is List) {
      for (final row in rawItems) {
        if (row is! Map) continue;
        final author = row['author'];
        if (author is! Map) continue;
        final createdRaw = row['created_at']?.toString();
        final createdAt = createdRaw == null
            ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
            : DateTime.tryParse(createdRaw) ??
                  DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
        items.add(
          HashtagTimelineItem(
            kind: row['kind']?.toString() ?? '',
            id: row['id']?.toString() ?? '',
            createdAt: createdAt,
            authorId: author['id']?.toString() ?? '',
            authorUsername: author['username']?.toString() ?? '',
            authorDisplayName: author['display_name']?.toString() ?? '',
            authorAvatarUrl: author['avatar_url']?.toString(),
          ),
        );
      }
    }
    final next = data['next_cursor'];
    return HashtagTimelineResult(
      tag: data['tag']?.toString() ?? tag,
      items: items,
      nextCursor: next is String && next.isNotEmpty ? next : null,
    );
  }
}
