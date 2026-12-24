import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_providers.dart';
import '../models/content_related_link.dart';

typedef ContentRelatedPage = ({
  List<ContentRelatedLink> items,
  String? nextCursor,
});

/// Daftar publik per jenis konten. [cursorParam] null = API belum punya cursor,
/// jadi hasilnya dipotong per halaman di sini. `limit` tidak dikirim untuk
/// jenis itu: validator API maks 50, repo sudah membatasi sendiri (#487).
typedef _Source = ({String path, String? cursorParam, List<String> titleKeys});

const _defaultTitleKeys = ['title', 'name', 'lemma'];

const _sources = <String, _Source>{
  'word': (
    path: '/api/v1/words',
    cursorParam: 'cursor',
    titleKeys: ['lemma', 'title', 'name'],
  ),
  'article': (
    path: '/api/v1/encyclopedia/articles',
    cursorParam: 'cursor',
    titleKeys: _defaultTitleKeys,
  ),
  'place': (
    path: '/api/v1/places',
    cursorParam: 'before',
    titleKeys: _defaultTitleKeys,
  ),
  'event': (
    path: '/api/v1/events',
    cursorParam: 'before',
    titleKeys: _defaultTitleKeys,
  ),
  'usaha': (
    path: '/api/v1/usahas',
    cursorParam: 'before',
    titleKeys: _defaultTitleKeys,
  ),
  'cuisine': (
    path: '/api/v1/culinary/cuisines',
    cursorParam: 'before',
    titleKeys: ['name', 'title'],
  ),
  'karya': (
    path: '/api/v1/karyas',
    cursorParam: null,
    titleKeys: _defaultTitleKeys,
  ),
  'layanan': (
    path: '/api/v1/layanan',
    cursorParam: null,
    titleKeys: ['name', 'title'],
  ),
  'kreator': (
    path: '/api/v1/kreators',
    cursorParam: null,
    titleKeys: ['display_name', 'name', 'title'],
  ),
};

/// Pencarian konten untuk pemilih tautan terkait.
class ContentRelatedApi {
  const ContentRelatedApi(this._dio);

  static const pageSize = 12;

  final Dio _dio;

  Future<ContentRelatedPage> search({
    required String kind,
    required String query,
    required Set<String> exclude,
    String? cursor,
  }) async {
    final source = _sources[kind];
    if (source == null) {
      return (items: const <ContentRelatedLink>[], nextCursor: null);
    }
    final cursorParam = source.cursorParam;
    final res = await _dio.get<Map<String, dynamic>>(
      source.path,
      queryParameters: {
        if (query.isNotEmpty) 'q': query,
        if (kind == 'word') 'reference_eligible': true,
        if (cursorParam != null) ...{
          'limit': pageSize,
          if (cursor != null && cursor.isNotEmpty) cursorParam: cursor,
        },
      },
    );
    final page = _mapResponse(
      res.data,
      kind: kind,
      exclude: exclude,
      titleKeys: source.titleKeys,
    );
    if (cursorParam != null) return page;

    final all = page.items;
    final offset = int.tryParse(cursor ?? '0') ?? 0;
    final items = all.skip(offset).take(pageSize).toList();
    final next = offset + items.length;
    return (items: items, nextCursor: next < all.length ? '$next' : null);
  }

  /// Wire: `data: []` + `meta.next_cursor` (words) ATAU
  /// `data: { items, next_cursor }` (artikel/tempat/acara/usaha/kuliner/karya).
  ContentRelatedPage _mapResponse(
    Map<String, dynamic>? body, {
    required String kind,
    required Set<String> exclude,
    required List<String> titleKeys,
  }) {
    final data = body?['data'];
    final meta = body?['meta'];
    late final List list;
    String? next;
    if (data is List) {
      list = data;
      next = meta is Map ? meta['next_cursor']?.toString() : null;
    } else if (data is Map) {
      list = data['items'] is List ? data['items'] as List : const [];
      next =
          data['next_cursor']?.toString() ??
          (meta is Map ? meta['next_cursor']?.toString() : null);
    } else {
      list = const [];
    }
    final out = <ContentRelatedLink>[];
    for (final item in list) {
      if (item is! Map) continue;
      final id = item['id']?.toString() ?? '';
      String title = '';
      for (final key in titleKeys) {
        final v = item[key]?.toString().trim() ?? '';
        if (v.isNotEmpty) {
          title = v;
          break;
        }
      }
      final slug = item['slug']?.toString().trim();
      if (id.isEmpty || title.isEmpty || exclude.contains(id)) continue;
      out.add(
        ContentRelatedLink(
          kind: kind,
          id: id,
          title: title,
          slug: (slug == null || slug.isEmpty) ? null : slug,
          coverUrl: item['cover_url']?.toString(),
        ),
      );
    }
    return (
      items: out,
      nextCursor: (next == null || next.isEmpty) ? null : next,
    );
  }
}

final contentRelatedApiProvider = Provider<ContentRelatedApi>(
  (ref) => ContentRelatedApi(ref.watch(dioProvider)),
);
