import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_error_text.dart';
import '../domain/jinye_models.dart';

class JinyeRepository {
  JinyeRepository(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/jinye';

  /// Foto Jinye (post + komentar) langsung ke repo GitHub lewat API:
  /// multipart `POST /api/v1/jinye/images`.
  Future<JinyeImageRef> uploadImage(File file) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/images',
        data: form,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: {Headers.contentTypeHeader: null},
        ),
      );
      final data = res.data?['data'];
      final url = data is Map ? data['url'] : null;
      final fileId = data is Map ? data['provider_file_id'] : null;
      if (url is! String ||
          url.isEmpty ||
          fileId is! String ||
          fileId.isEmpty) {
        throw DioException(
          requestOptions: res.requestOptions,
          message: l10n.jinyeResponseIncomplete,
        );
      }
      return JinyeImageRef(url: url, providerFileId: fileId);
    } on DioException catch (e) {
      if (e.response?.statusCode == 503) {
        throw const JinyeImageUploadUnavailable();
      }
      rethrow;
    }
  }

  Future<JinyeCreateQuotaStatus> getCreateQuotaStatus() async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/create-quota');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeCreateQuotaStatus.fromJson(data);
  }

  Future<JinyeItem> create({
    String body = '',
    List<JinyeImageRef> images = const [],
    bool hasPendingAudio = false,
    String? canvasColor,
    String? textColor,
    String? askLemma,
  }) async {
    final lemma = askLemma?.trim();
    final res = await _dio.post<Map<String, dynamic>>(
      _base,
      data: {
        if (lemma != null && lemma.isNotEmpty) 'ask_lemma': lemma,
        'body': body.trim(),
        if (images.isNotEmpty) 'images': [for (final i in images) i.toJson()],
        if (hasPendingAudio) 'has_pending_audio': true,
        if (canvasColor != null && canvasColor.isNotEmpty)
          'canvas_color': canvasColor,
        if (textColor != null && textColor.isNotEmpty) 'text_color': textColor,
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<JinyeAskPreview> previewAsk(String lemma) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/ask-preview',
      queryParameters: {'lemma': lemma.trim()},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeAskPreview.fromJson(data);
  }

  Future<JinyeItem> attachAudio({
    required String jinyeId,
    required File audioFile,
    required int durationMs,
  }) async {
    final name = audioFile.path.split(Platform.pathSeparator).last;
    final lower = name.toLowerCase();
    final (mimeType, filename) = lower.endsWith('.wav')
        ? (
            DioMediaType('audio', 'wav'),
            name.endsWith('.wav') ? name : 'recording.wav',
          )
        : lower.endsWith('.webm')
        ? (DioMediaType('audio', 'webm'), 'recording.webm')
        : lower.endsWith('.ogg')
        ? (DioMediaType('audio', 'ogg'), 'recording.ogg')
        : lower.endsWith('.mp3')
        ? (DioMediaType('audio', 'mpeg'), 'recording.mp3')
        : (DioMediaType('audio', 'mp4'), 'recording.m4a');

    final formData = FormData.fromMap({
      'audio': await MultipartFile.fromFile(
        audioFile.path,
        filename: filename,
        contentType: mimeType,
      ),
      'duration_ms': durationMs,
    });

    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/audio',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<JinyePage> listPublished({
    int limit = 20,
    String? cursor,
    String? username,
    String? wordId,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: {
        'limit': limit,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        if (username != null && username.isNotEmpty) 'username': username,
        if (wordId != null && wordId.isNotEmpty) 'word_id': wordId,
      },
    );
    final raw = res.data?['data'];
    if (raw is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    final items = raw
        .whereType<Map<String, dynamic>>()
        .map(JinyeItem.fromJson)
        .toList();
    final meta = res.data?['meta'];
    final next = meta is Map ? meta['next_cursor'] as String? : null;
    return JinyePage(items: items, nextCursor: next);
  }

  Future<JinyeCirclePage> listCircles({int limit = 50}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/circles',
      queryParameters: {'limit': limit},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeCirclePage.fromJson(data);
  }

  Future<void> recordView(String id) async {
    await _dio.post<void>('$_base/$id/views');
  }

  Future<JinyeViewerPage> listViewers(
    String id, {
    int limit = 20,
    String? cursor,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$id/viewers',
      queryParameters: {
        'limit': limit,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final raw = res.data?['data'];
    final meta = res.data?['meta'];
    if (raw is! List || meta is! Map) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeViewerPage(
      items: raw
          .whereType<Map<String, dynamic>>()
          .map(JinyeViewer.fromJson)
          .toList(),
      nextCursor: meta['next_cursor'] as String?,
      hasMore: meta['has_more'] == true,
    );
  }

  Future<JinyeItem> getDetail(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<void> delete(String id) async {
    await _dio.delete<Map<String, dynamic>>('$_base/$id');
  }

  Future<JinyePage> listArchived({int limit = 20, String? cursor}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/archived',
      queryParameters: {
        'limit': limit,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final raw = res.data?['data'];
    if (raw is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    final items = raw
        .whereType<Map<String, dynamic>>()
        .map(JinyeItem.fromJson)
        .toList();
    final meta = res.data?['meta'];
    final next = meta is Map ? meta['next_cursor'] as String? : null;
    return JinyePage(items: items, nextCursor: next);
  }

  Future<JinyeItem> archive(String id) async {
    final res = await _dio.post<Map<String, dynamic>>('$_base/$id/archive');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<JinyeItem> unarchive(String id) async {
    final res = await _dio.post<Map<String, dynamic>>('$_base/$id/unarchive');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<JinyeItem> pin(String id) async {
    final res = await _dio.post<Map<String, dynamic>>('$_base/$id/pin');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<void> unpin(String id) async {
    await _dio.delete<Map<String, dynamic>>('$_base/$id/pin');
  }

  Future<List<JinyeLemmaLink>> listLemmaLinks(String jinyeId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$jinyeId/lemma-links',
    );
    final raw = res.data?['data'];
    if (raw is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return raw
        .whereType<Map>()
        .map((e) => JinyeLemmaLink.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<JinyeLemmaLink> createLemmaLink({
    required String jinyeId,
    required int start,
    required int end,
    required String wordId,
    String? commentId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/lemma-links',
      data: {
        'start': start,
        'end': end,
        'word_id': wordId,
        'comment_id': ?commentId,
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeLemmaLink.fromJson(data);
  }

  Future<JinyeLemmaLink> proposeLemmaCorrection({
    required String jinyeId,
    required String linkId,
    required String wordId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/lemma-links/$linkId/corrections',
      data: {'word_id': wordId},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeLemmaLink.fromJson(data);
  }

  Future<JinyeLemmaLink> resolveLemmaCorrection({
    required String jinyeId,
    required String linkId,
    required String action,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/lemma-links/$linkId/resolve',
      data: {'action': action},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeLemmaLink.fromJson(data);
  }

  Future<void> deleteLemmaLink({
    required String jinyeId,
    required String linkId,
  }) async {
    await _dio.delete<Map<String, dynamic>>(
      '$_base/$jinyeId/lemma-links/$linkId',
    );
  }

  Future<void> promoteAskAnswer({
    required String jinyeId,
    required String commentId,
    String? body,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/answers/$commentId/promote',
      data: {if (body != null && body.trim().isNotEmpty) 'body': body.trim()},
    );
  }

  Future<JinyePromoteResult> promoteExample({
    required String jinyeId,
    required String wordId,
    String? meaningId,
    bool includeAudio = false,
    String? targetSentence,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/promote-example',
      data: {
        'word_id': wordId,
        if (meaningId != null && meaningId.isNotEmpty) 'meaning_id': meaningId,
        'include_audio': includeAudio,
        if (targetSentence != null && targetSentence.trim().isNotEmpty)
          'target_sentence': targetSentence.trim(),
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyePromoteResult.fromJson(data);
  }

  /// Ajukan foto Jinye jadi foto lemma. `true` = langsung tayang (verifikator),
  /// `false` = masuk antrian review.
  Future<bool> promoteImage({
    required String jinyeId,
    required String wordId,
    required List<String> imageUrls,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/promote-image',
      data: {'word_id': wordId, 'image_urls': imageUrls},
    );
    final data = res.data?['data'];
    final images = data is Map<String, dynamic> ? data['images'] : null;
    if (images is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return images.every((i) => i is Map && i['is_verified'] == true);
  }

  static const _translationsBase = '/api/v1/translations';

  Future<List<JinyeTranslation>> listTranslations(String jinyeId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _translationsBase,
      queryParameters: {'reff': 'jinye', 'reff_id': jinyeId},
    );
    final raw = res.data?['data'];
    if (raw is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return raw
        .whereType<Map>()
        .map((e) => JinyeTranslation.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Antrian global per status (tanpa reff_id).
  Future<List<JinyeTranslation>> listTranslationQueue({
    String status = 'pending',
    int limit = 50,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _translationsBase,
      queryParameters: {'reff': 'jinye', 'status': status, 'limit': limit},
    );
    final raw = res.data?['data'];
    if (raw is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return raw
        .whereType<Map>()
        .map((e) => JinyeTranslation.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<JinyeTranslation> createTranslation({
    required String jinyeId,
    required String body,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      _translationsBase,
      data: {'reff': 'jinye', 'reff_id': jinyeId, 'body': body.trim()},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeTranslation.fromJson(data);
  }

  Future<JinyeTranslation> resolveTranslation({
    required String translationId,
    required String action,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_translationsBase/$translationId/resolve',
      data: {'action': action},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeTranslation.fromJson(data);
  }

  Future<List<JinyeComment>> listComments(String jinyeId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$jinyeId/comments',
    );
    final raw = res.data?['data'];
    if (raw is! List) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return raw
        .whereType<Map<String, dynamic>>()
        .map(JinyeComment.fromJson)
        .toList();
  }

  Future<JinyeComment> createComment({
    required String jinyeId,
    String body = '',
    String? parentId,
    String? stickerId,
    List<JinyeImageRef> images = const [],
    bool asAnswer = false,
  }) async {
    final sid = stickerId?.trim();
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$jinyeId/comments',
      data: {
        'body': body.trim(),
        if (asAnswer) 'as_answer': true,
        if (parentId != null && parentId.isNotEmpty) 'parent_id': parentId,
        if (sid != null && sid.isNotEmpty) 'sticker_id': sid,
        if (images.isNotEmpty) 'images': [for (final i in images) i.toJson()],
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeComment.fromJson(data);
  }

  Future<void> deleteComment({
    required String jinyeId,
    required String commentId,
  }) async {
    await _dio.delete<Map<String, dynamic>>(
      '$_base/$jinyeId/comments/$commentId',
    );
  }

  Future<JinyeComment> updateComment({
    required String jinyeId,
    required String commentId,
    required String body,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '$_base/$jinyeId/comments/$commentId',
      data: {'body': body},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeComment.fromJson(data);
  }

  Future<JinyeEditHistory> commentEditHistory({
    required String jinyeId,
    required String commentId,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$jinyeId/comments/$commentId/edit-history',
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeEditHistory.fromJson(data);
  }

  /// Laporkan Jinye / komen. [targetType] `jinye` | `jinye_comment`.
  Future<void> report({
    required String targetType,
    required String targetId,
    required String reasonCode,
    String? note,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '$_base/reports',
        data: {
          'target_type': targetType,
          'target_id': targetId,
          'reason_code': reasonCode,
          'note': ?note,
        },
      );
    } on DioException catch (e) {
      throw JinyeFailure(e.errorText(l10n.jinyeReportFailed));
    }
  }

  Future<JinyeItem> updateBody({
    required String id,
    required String body,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '$_base/$id',
      data: {'body': body},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<JinyeEditHistory> editHistory(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/$id/edit-history');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeEditHistory.fromJson(data);
  }

  Future<JinyeItem> repost(String id) async {
    final res = await _dio.post<Map<String, dynamic>>('$_base/$id/repost');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<void> unrepost(String id) async {
    await _dio.delete<Map<String, dynamic>>('$_base/$id/repost');
  }

  Future<JinyeItem> quote({
    required String id,
    required String quoteBody,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$id/quote',
      data: {'quote_body': quoteBody.trim()},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeItem.fromJson(data);
  }

  Future<JinyeReactionSummary> getReactionSummary(String id) async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/$id/reactions');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeReactionSummary.fromJson(data);
  }

  Future<JinyeReactionSummary> setReaction({
    required String id,
    required String kind,
  }) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '$_base/$id/reactions',
      data: {'kind': kind},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeReactionSummary.fromJson(data);
  }

  Future<JinyeReactionSummary> clearReaction(String id) async {
    final res = await _dio.delete<Map<String, dynamic>>('$_base/$id/reactions');
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeReactionSummary.fromJson(data);
  }

  Future<JinyeReactorPage> listReactors(
    String id, {
    String? kind,
    int limit = 20,
    String? cursor,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/$id/reactions/reactors',
      queryParameters: {
        'limit': limit,
        if (kind != null && kind.isNotEmpty) 'kind': kind,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      },
    );
    final raw = res.data?['data'];
    final meta = res.data?['meta'];
    if (raw is! List || meta is! Map) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.jinyeResponseIncomplete,
      );
    }
    return JinyeReactorPage(
      items: raw
          .whereType<Map<String, dynamic>>()
          .map(JinyeReactor.fromJson)
          .toList(),
      nextCursor: meta['next_cursor'] as String?,
      hasMore: meta['has_more'] == true,
    );
  }
}
