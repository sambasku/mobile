import 'package:dio/dio.dart';

import '../domain/search_hub_models.dart';

class SearchHubRepository {
  SearchHubRepository(this._dio);

  final Dio _dio;

  Future<List<TrendingHashtag>> fetchTrending({int limit = 10}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hashtags/trending',
      queryParameters: {'limit': limit},
    );
    final data = res.data?['data'];
    if (data is! Map) return const [];
    final raw = data['items'];
    if (raw is! List) return const [];
    final out = <TrendingHashtag>[];
    for (final row in raw) {
      if (row is! Map) continue;
      final tag = row['tag']?.toString() ?? '';
      if (tag.isEmpty) continue;
      final authors = row['recent_authors'];
      out.add(
        TrendingHashtag(
          tag: tag,
          recentAuthors: authors is num ? authors.toInt() : 0,
        ),
      );
    }
    return out;
  }

  Future<List<HubSearchItem>> search({
    required String q,
    required SearchHubChip chip,
    int limit = 20,
  }) async {
    final normalized = normalizeHubQuery(q);
    if (normalized.isEmpty) return const [];
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/v1/search',
      queryParameters: {
        'q': normalized,
        if (chip.apiKinds != null) 'kinds': chip.apiKinds,
        'limit': limit,
      },
    );
    final data = res.data?['data'];
    if (data is! Map) return const [];
    final raw = data['items'];
    if (raw is! List) return const [];
    final out = <HubSearchItem>[];
    for (final row in raw) {
      if (row is! Map) continue;
      final item = _parseItem(row);
      if (item != null) out.add(item);
    }
    return out;
  }

  HubSearchItem? _parseItem(Map<dynamic, dynamic> row) {
    final kind = row['kind']?.toString() ?? '';
    final id = row['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    switch (kind) {
      case 'hashtag':
        final tag = row['tag']?.toString() ?? '';
        if (tag.isEmpty) return null;
        return HubSearchHashtag(id: id, tag: tag);
      case 'user':
        return HubSearchUser(
          id: id,
          username: row['username']?.toString() ?? '',
          displayName: row['display_name']?.toString() ?? '',
          avatarUrl: row['avatar_url']?.toString(),
        );
      case 'word':
        final lemma = row['lemma']?.toString() ?? '';
        if (lemma.isEmpty) return null;
        return HubSearchWord(id: id, lemma: lemma);
      case 'content':
        final createdRaw = row['created_at']?.toString();
        final createdAt = createdRaw == null
            ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
            : DateTime.tryParse(createdRaw) ??
                  DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
        return HubSearchContent(
          id: id,
          sourceKind: row['source_kind']?.toString() ?? '',
          preview: row['preview']?.toString() ?? '',
          createdAt: createdAt,
        );
      case 'explore':
        final createdRaw = row['created_at']?.toString();
        final createdAt = createdRaw == null
            ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
            : DateTime.tryParse(createdRaw) ??
                  DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
        final slugRaw = row['slug']?.toString();
        return HubSearchExplore(
          id: id,
          sourceKind: row['source_kind']?.toString() ?? '',
          preview: row['preview']?.toString() ?? '',
          slug: slugRaw == null || slugRaw.isEmpty ? null : slugRaw,
          createdAt: createdAt,
        );
      default:
        return null;
    }
  }
}
