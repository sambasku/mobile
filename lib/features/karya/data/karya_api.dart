import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/models/public_author_ref.dart';
import '../../../core/network/api_error_text.dart';
import '../../../core/utils/https_url.dart';
import '../../../shared/models/content_related_link.dart';
import '../domain/karya.dart';

class KaryaException implements Exception {
  KaryaException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

class KaryaApi {
  KaryaApi(this._dio);

  final Dio _dio;

  Future<List<KaryaEntry>> list({
    String? kind,
    int? year,
    String? q,
    String? language,
    String? sambasType,
  }) async {
    final params = <String, dynamic>{};
    if (kind != null && kind.isNotEmpty) params['kind'] = kind;
    if (year != null) params['year'] = year;
    if (q != null && q.trim().isNotEmpty) params['q'] = q.trim();
    if (language != null && language.trim().isNotEmpty) {
      params['language'] = language.trim();
    }
    if (sambasType != null && sambasType.isNotEmpty) {
      params['sambas_type'] = sambasType;
    }
    final res = await _dio.get<dynamic>(
      '/api/v1/karya',
      queryParameters: params.isEmpty ? null : params,
    );
    final items = _map(res.data)['items'];
    if (items is! List) return const [];
    return items.whereType<Map>().map((raw) => _entry(raw)).toList();
  }

  Future<KaryaEntry?> bySlug(String slug) async {
    try {
      final res = await _dio.get<dynamic>(
        '/api/v1/karya/${Uri.encodeComponent(slug)}',
      );
      return _entry(_map(res.data));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> recordView(String slug) async {
    await _dio.post<dynamic>(
      '/api/v1/karya/${Uri.encodeComponent(slug)}/view',
      options: Options(sendTimeout: const Duration(seconds: 5)),
    );
  }

  Future<void> recordAccessClick(String slug, String accessKind) async {
    await _dio.post<dynamic>(
      '/api/v1/karya/${Uri.encodeComponent(slug)}/access-click',
      data: {'access_kind': accessKind},
      options: Options(sendTimeout: const Duration(seconds: 5)),
    );
  }

  Future<void> submit(Map<String, dynamic> body) async {
    await _dio.post<dynamic>('/api/v1/karya-contributions', data: body);
  }

  /// Unggah cover lagu / poster film - multipart ke
  /// `POST /api/v1/karya-contributions/images`.
  Future<String> uploadCover(File file) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });
    try {
      final res = await _dio.post<dynamic>(
        '/api/v1/karya-contributions/images',
        data: form,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: {Headers.contentTypeHeader: null},
        ),
      );
      final url = _map(res.data)['url'];
      if (url is! String || url.isEmpty) {
        throw KaryaException('Gagal mengunggah cover');
      }
      return url;
    } on DioException catch (e) {
      final msg = karyaErrorMessage(e);
      throw KaryaException(msg.isNotEmpty ? msg : 'Gagal mengunggah cover');
    }
  }

  Future<List<KaryaProposal>> mine() async {
    final res = await _dio.get<dynamic>('/api/v1/karya-contributions/mine');
    final items = _map(res.data)['items'];
    if (items is! List) return const [];
    return items.whereType<Map>().map((raw) {
      final payload = raw['payload'];
      final map = payload is Map ? payload : const {};
      final title = map['title'] is String
          ? map['title'] as String
          : (map['text'] is String ? map['text'] as String : '');
      return KaryaProposal(
        id: '${raw['id']}',
        kind: '${raw['kind']}',
        status: '${raw['status']}',
        title: title,
        revisionNote: raw['revision_note'] as String?,
      );
    }).toList();
  }

  Map<String, dynamic> _map(Object? body) {
    if (body is Map && body['data'] is Map) {
      return Map<String, dynamic>.from(body['data'] as Map);
    }
    if (body is Map) return Map<String, dynamic>.from(body);
    return const {};
  }

  KaryaEntry _entry(Map raw) {
    final updated = DateTime.tryParse('${raw['updated_at']}') ?? DateTime.now();
    return KaryaEntry(
      id: '${raw['id']}',
      slug: '${raw['slug']}',
      title: '${raw['title']}',
      kind: '${raw['kind']}',
      year: (raw['year'] as num?)?.toInt(),
      language: raw['language'] as String?,
      description: raw['description'] as String?,
      coverUrl: raw['cover_url'] as String?,
      sambasConnections: _sambas(raw['sambas_connections']),
      accessLinks: _access(raw['access_links']),
      credits: _credits(raw['credits']),
      excerpts: _excerpts(raw['excerpts']),
      musicReleaseType: raw['music_release_type'] as String?,
      musicAlbumTitle: raw['music_album_title'] as String?,
      musicDurationMs: (raw['music_duration_ms'] as num?)?.toInt(),
      musicIsCover: raw['music_is_cover'] == true,
      filmType: raw['film_type'] as String?,
      filmRuntimeMin: (raw['film_runtime_min'] as num?)?.toInt(),
      bookType: raw['book_type'] as String?,
      related: ContentRelatedLink.listFromJson(raw['related']),
      updatedAt: updated.toLocal(),
      author: PublicAuthorRef.fromJson(raw['author']),
    );
  }

  List<KaryaSambasConnection> _sambas(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (row) => KaryaSambasConnection(
            type: '${row['type'] ?? ''}',
            note: '${row['note'] ?? ''}',
          ),
        )
        .where((c) => c.type.isNotEmpty && c.note.isNotEmpty)
        .toList();
  }

  List<KaryaAccessLink> _access(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (row) => KaryaAccessLink(
            kind: '${row['kind'] ?? ''}',
            label: '${row['label'] ?? ''}',
            url: '${row['url'] ?? ''}',
            isPrimary: row['is_primary'] == true,
          ),
        )
        .where((l) => l.url.isNotEmpty && l.label.isNotEmpty)
        .toList();
  }

  List<KaryaCredit> _credits(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (row) => KaryaCredit(
            id: row['id'] as String?,
            role: '${row['role'] ?? ''}',
            nameText: '${row['name_text'] ?? ''}',
            kreatorId: row['kreator_id'] as String?,
            kreatorSlug: row['kreator_slug'] as String?,
            sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((c) => c.role.isNotEmpty && c.nameText.isNotEmpty)
        .toList();
  }

  Future<KreatorProfile?> kreatorBySlug(String slug) async {
    try {
      final res = await _dio.get<dynamic>(
        '/api/v1/kreators/${Uri.encodeComponent(slug)}',
      );
      final data = _map(res.data);
      final kreator = data['kreator'];
      if (kreator is! Map) return null;
      final karyasRaw = data['karyas'];
      final karyas = karyasRaw is List
          ? karyasRaw
                .whereType<Map>()
                .map(
                  (row) => KreatorKaryaSummary(
                    id: '${row['id']}',
                    slug: '${row['slug']}',
                    title: '${row['title']}',
                    kind: '${row['kind']}',
                    year: (row['year'] as num?)?.toInt(),
                    role: '${row['role'] ?? ''}',
                    musicAlbumTitle: row['music_album_title'] as String?,
                  ),
                )
                .where((k) => k.slug.isNotEmpty && k.title.isNotEmpty)
                .toList()
          : const <KreatorKaryaSummary>[];
      final linksRaw = kreator['links'];
      final links = linksRaw is List
          ? linksRaw
                .whereType<Map>()
                .map(
                  (row) => KreatorLink(
                    label: '${row['label'] ?? ''}',
                    url: '${row['url'] ?? ''}',
                  ),
                )
                .where((l) => l.url.isNotEmpty)
                .toList()
          : const <KreatorLink>[];
      final relatedRaw = data['related'] ?? kreator['related'];
      return KreatorProfile(
        id: '${kreator['id']}',
        slug: '${kreator['slug']}',
        displayName: '${kreator['display_name']}',
        kind: '${kreator['kind'] ?? 'person'}',
        bio: kreator['bio'] as String?,
        originRegion: kreator['origin_region'] as String?,
        links: links,
        karyas: karyas,
        related: ContentRelatedLink.listFromJson(relatedRaw),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> claimKreator(String slug, {required String proofNote}) async {
    await _dio.post<dynamic>(
      '/api/v1/kreators/${Uri.encodeComponent(slug)}/claim',
      data: {'proof_note': proofNote},
    );
  }

  /// Suggest / list kreator untuk form usul (debounce di UI).
  ///
  /// [q] kosong = daftar default (max 50, urut nama). Non-kosong = filter.
  /// Lempar [DioException] ke pemanggil supaya sheet bisa tampilkan error.
  Future<List<KreatorSuggest>> searchKreators(String q) async {
    final query = q.trim();
    final res = await _dio.get<dynamic>(
      '/api/v1/kreators',
      queryParameters: query.isEmpty ? null : {'q': query},
    );
    final items = _map(res.data)['items'];
    if (items is! List) return const [];
    return items
        .whereType<Map>()
        .map(
          (row) => KreatorSuggest(
            id: '${row['id']}',
            slug: '${row['slug']}',
            displayName: '${row['display_name']}',
          ),
        )
        .where((k) => k.id.isNotEmpty && k.displayName.isNotEmpty)
        .toList();
  }

  Future<void> createLemmaLink({
    required String excerptId,
    required int start,
    required int end,
    required String wordId,
  }) async {
    await _dio.post<dynamic>(
      '/api/v1/karya-excerpts/${Uri.encodeComponent(excerptId)}/lemma-links',
      data: {'start': start, 'end': end, 'word_id': wordId},
    );
  }

  Future<void> deleteLemmaLink(String id) async {
    await _dio.delete<dynamic>(
      '/api/v1/karya-lemma-links/${Uri.encodeComponent(id)}',
    );
  }

  List<KaryaLemmaLink> _lemmaLinks(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (row) => KaryaLemmaLink(
            id: '${row['id']}',
            excerptId: '${row['excerpt_id'] ?? ''}',
            start: (row['start'] as num?)?.toInt() ?? 0,
            end: (row['end'] as num?)?.toInt() ?? 0,
            wordId: '${row['word_id'] ?? ''}',
            lemma: row['lemma'] as String?,
            status: '${row['status'] ?? 'active'}',
            source: row['source'] as String? ?? 'author',
            proposedWordId: row['proposed_word_id'] as String?,
            proposedLemma: row['proposed_lemma'] as String?,
            proposedBy: row['proposed_by'] as String?,
          ),
        )
        .where((l) => l.id.isNotEmpty && l.wordId.isNotEmpty)
        .toList();
  }

  List<KaryaExcerpt> _excerpts(Object? raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
          (row) => KaryaExcerpt(
            id: '${row['id']}',
            kind: '${row['kind'] ?? ''}',
            text: '${row['text'] ?? ''}',
            language: row['language'] as String?,
            startLabel: row['start_label'] as String?,
            endLabel: row['end_label'] as String?,
            rightsStatus: '${row['rights_status'] ?? ''}',
            sourceUrl: row['source_url'] as String?,
            lemmaLinks: _lemmaLinks(row['lemma_links']),
          ),
        )
        .where((e) => e.text.isNotEmpty)
        .toList();
  }
}

String karyaErrorMessage(Object error) {
  if (error is KaryaException) return error.message;
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final text = apiErrorText(
        {
          'details': data['details'] ?? data['errors'],
          'message': data['message'],
        },
        '',
      );
      if (text.isNotEmpty) return text;
    }
  }
  return '';
}

/// Payload wire untuk usulan baru / edit.
/// `year` dan sambas opsional (bukan syarat approve).
Map<String, dynamic> karyaPayloadWire({
  required String title,
  required String kind,
  required List<Map<String, String>> credits,
  int? year,
  List<Map<String, String>> sambasConnections = const [],
  List<Map<String, dynamic>> accessLinks = const [],
  String? description,
  String? coverUrl,
  String? filmType,
  String? bookType,
  String? musicAlbumTitle,
  List<ContentRelatedLink>? related,
}) {
  final filmTypeWire = (filmType ?? '').trim();
  final bookTypeWire = (bookType ?? '').trim();
  final albumWire = (musicAlbumTitle ?? '').trim();
  return {
    'title': title,
    'kind': kind,
    'year': ?year,
    'sambas_connections': sambasConnections,
    'credits': credits.map((c) {
      final kreatorId = c['kreator_id'];
      return {
        'role': c['role'],
        'name_text': c['name_text'],
        'kreator_id': ?(kreatorId != null && kreatorId.isNotEmpty
            ? kreatorId
            : null),
      };
    }).toList(),
    'description': ?(description != null && description.isNotEmpty
        ? description
        : null),
    'access_links': ?(accessLinks.isNotEmpty ? accessLinks : null),
    'cover_url': ?(coverUrl != null && coverUrl.isNotEmpty ? coverUrl : null),
    // Musik: kirim null eksplisit saat dikosongkan (edit = hapus album).
    if (kind == 'music')
      'music_album_title': albumWire.isEmpty ? null : albumWire,
    'film_type': ?(kind == 'film' && filmTypeWire.isNotEmpty
        ? filmTypeWire
        : null),
    'book_type': ?(kind == 'book' && bookTypeWire.isNotEmpty
        ? bookTypeWire
        : null),
    'related': ?(related?.map((e) => e.toRefJson()).toList()),
  };
}

/// `true` bila URL bisa dinormalisasi ke https (termasuk bare host).
bool isKaryaHttpsUrl(String raw) => isHttpsUrl(raw);

/// Tautan form cepat `kind=new`.
/// `null` = ada URL terisi yang tidak valid. List kosong = tidak ada tautan.
List<Map<String, dynamic>>? quickKaryaAccessLinks({
  required String kind,
  required String primaryUrl,
  required String listenLabel,
  required String watchLabel,
  required String readLabel,
  required String buyLabel,
  /// Buku: `read` (default) atau `buy`. Diabaikan untuk kind lain.
  String bookAccessKind = 'read',
  String trailerUrl = '',
}) {
  final links = <Map<String, dynamic>>[];
  final primary = primaryUrl.trim();
  if (primary.isNotEmpty) {
    final normalized = normalizeHttpsUrl(primary);
    if (normalized == null) return null;
    final bookKind = bookAccessKind == 'buy' ? 'buy' : 'read';
    final accessKind = switch (kind) {
      'film' => 'watch',
      'book' => bookKind,
      _ => 'listen',
    };
    final label = switch (kind) {
      'film' => watchLabel,
      'book' => bookKind == 'buy' ? buyLabel : readLabel,
      _ => listenLabel,
    };
    links.add({
      'kind': accessKind,
      'label': label,
      'url': normalized,
      'is_primary': true,
    });
  }
  if (kind == 'film') {
    final trailer = trailerUrl.trim();
    if (trailer.isNotEmpty) {
      final normalized = normalizeHttpsUrl(trailer);
      if (normalized == null) return null;
      links.add({
        'kind': 'trailer',
        'label': 'Trailer',
        'url': normalized,
        'is_primary': false,
      });
    }
  }
  return links;
}
