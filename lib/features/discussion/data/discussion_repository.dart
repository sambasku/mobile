import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../domain/discussion_models.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../core/error/unexpected_error.dart';
import '../../../core/network/api_error_text.dart';

class DiscussionRepository {
  DiscussionRepository(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/discussions';

  Future<DiscussionUploadCredentials> getUploadToken() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/upload-token',
        queryParameters: {'folder': '/discussions'},
      );
      final data = res.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw DioException(
          requestOptions: res.requestOptions,
          message: l10n.discussionUploadCredsIncomplete,
        );
      }
      return DiscussionUploadCredentials.fromJson(data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 503) {
        final code = e.apiCode;
        if (code == 'IMAGE_UPLOAD_UNAVAILABLE') {
          throw const ImageUploadUnavailable();
        }
      }
      rethrow;
    }
  }

  Future<DiscussionSubmitResult> create({
    required String body,
    String? linkUrl,
    required List<DiscussionImageRef> images,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      _base,
      data: {
        'body': body.trim(),
        if (linkUrl != null && linkUrl.trim().isNotEmpty)
          'link_url': linkUrl.trim(),
        'images': images.map((e) => e.toJson()).toList(),
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.discussionResponseIncomplete,
      );
    }
    return DiscussionSubmitResult.fromJson(data);
  }

  Future<Either<DiscussionFailure, Unit>> attachTopicAudio({
    required String discussionId,
    required File audioFile,
    required int durationMs,
  }) async {
    try {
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

      await _dio.post<Map<String, dynamic>>(
        '$_base/$discussionId/audio',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionAudioSendFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionAudioSendFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionPage>> listPublished({
    int limit = 20,
    String? cursor,
    String sort = 'created',
    String order = 'desc',
  }) async {
    try {
      final query = <String, dynamic>{
        'limit': limit,
        'sort': sort,
        'order': order,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      };
      final res = await _dio.get<Map<String, dynamic>>(
        _base,
        queryParameters: query,
      );
      return Either.right(_parsePage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionFeedLoadFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionFeedLoadFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionPage>> listMine({
    int limit = 20,
    String? cursor,
    String? status,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/my',
        queryParameters: {
          'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          if (status != null && status.isNotEmpty) 'status': status,
        },
      );
      return Either.right(_parsePage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionHistoryLoadFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionHistoryLoadFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionItem>> getDetail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
      final raw = res.data?['data'];
      final data = (raw is Map) ? Map<String, dynamic>.from(raw) : null;
      if (data == null) {
        return Either.left(
          DiscussionFailure(l10n.discussionDetailIncomplete),
        );
      }
      return Either.right(DiscussionItem.fromJson(data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionDetailLoadFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionDetailLoadFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionReply>> createReply({
    required String discussionId,
    required String body,
    String? stickerId,
  }) async {
    try {
      final payload = <String, dynamic>{'body': body.trim()};
      final sid = stickerId?.trim();
      if (sid != null && sid.isNotEmpty) {
        payload['sticker_id'] = sid;
      }
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/$discussionId/replies',
        data: payload,
      );
      final data = res.data?['data'];
      if (data is! Map) {
        return Either.left(DiscussionFailure(l10n.discussionReplyIncomplete));
      }
      return Either.right(
        DiscussionReply.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionReplySendFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionReplySendFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionReply>> createReplyAudio({
    required String discussionId,
    required File audioFile,
    required int durationMs,
    String? body,
  }) async {
    try {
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

      final caption = body?.trim();
      final formData = FormData.fromMap({
        'audio': await MultipartFile.fromFile(
          audioFile.path,
          filename: filename,
          contentType: mimeType,
        ),
        'duration_ms': durationMs,
        if (caption != null && caption.isNotEmpty) 'body': caption,
      });

      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/$discussionId/replies/audio',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final data = res.data?['data'];
      if (data is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionReplyAudioIncomplete),
        );
      }
      return Either.right(
        DiscussionReply.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionAudioSendFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionAudioSendFailed,
          ),
        ),
      );
    }
  }

  /// Edit OP (#202): body + link opsional → server re-queue pending_review.
  Future<Either<DiscussionFailure, DiscussionItem>> updateDiscussion({
    required String discussionId,
    required String body,
    String? linkUrl,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '$_base/$discussionId',
        data: {
          'body': body,
          if (linkUrl != null) 'link_url': linkUrl.isEmpty ? null : linkUrl,
        },
      );
      final envelope = res.data;
      if (envelope?['success'] != true) {
        return Either.left(
          DiscussionFailure(
            (envelope?['message'] as String?) ?? l10n.discussionEditFailed,
          ),
        );
      }
      final data = envelope?['data'];
      if (data is! Map) {
        return Either.left(DiscussionFailure(l10n.discussionEditIncomplete));
      }
      return Either.right(
        DiscussionItem.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionEditFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(e, stack, fallback: l10n.discussionEditFailed),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, Unit>> deleteDiscussion(
    String discussionId,
  ) async {
    try {
      await _dio.delete<Map<String, dynamic>>('$_base/$discussionId');
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionWithdrawFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionWithdrawFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionReplyEditHistory>>
  discussionEditHistory(String discussionId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/$discussionId/edit-history',
      );
      final envelope = res.data;
      if (envelope?['success'] != true) {
        return Either.left(
          DiscussionFailure(
            (envelope?['message'] as String?) ??
                l10n.discussionEditHistoryFailed,
          ),
        );
      }
      final data = envelope?['data'];
      if (data is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionEditHistoryIncomplete),
        );
      }
      return Either.right(_parseReplyEditHistory(Map<String, dynamic>.from(data)));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionEditHistoryFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionEditHistoryFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionReply>> updateReply({
    required String replyId,
    required String body,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '$_base/replies/$replyId',
        data: {'body': body},
      );
      final envelope = res.data;
      if (envelope?['success'] != true) {
        return Either.left(
          DiscussionFailure(
            (envelope?['message'] as String?) ?? l10n.discussionReplyEditFailed,
          ),
        );
      }
      final data = envelope?['data'];
      if (data is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionReplyEditIncomplete),
        );
      }
      return Either.right(
        DiscussionReply.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionReplyEditFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionReplyEditFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionReplyEditHistory>> replyEditHistory(
    String replyId,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/replies/$replyId/edit-history',
      );
      final envelope = res.data;
      if (envelope?['success'] != true) {
        return Either.left(
          DiscussionFailure(
            (envelope?['message'] as String?) ??
                l10n.discussionReplyEditHistoryFailed,
          ),
        );
      }
      final data = envelope?['data'];
      if (data is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionReplyEditHistoryIncomplete),
        );
      }
      return Either.right(_parseReplyEditHistory(Map<String, dynamic>.from(data)));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionReplyEditHistoryFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionReplyEditHistoryFailed,
          ),
        ),
      );
    }
  }

  DiscussionReplyEditHistory _parseReplyEditHistory(Map<String, dynamic> data) {
    final current = data['current'];
    final revisionsRaw = data['revisions'];
    final revisions = <DiscussionReplyEditRevision>[];
    if (revisionsRaw is List) {
      for (final raw in revisionsRaw) {
        if (raw is! Map) continue;
        final map = Map<String, dynamic>.from(raw);
        final body = map['body']?.toString();
        if (body == null || body.isEmpty) continue;
        revisions.add(
          DiscussionReplyEditRevision(
            body: body,
            editorId: map['editor_id']?.toString() ?? '',
            createdAt: map['created_at']?.toString() ?? '',
          ),
        );
      }
    }
    if (current is Map) {
      final c = Map<String, dynamic>.from(current);
      return DiscussionReplyEditHistory(
        currentBody: c['body']?.toString(),
        currentUpdatedAt: c['updated_at']?.toString(),
        isEdited: c['is_edited'] == true,
        revisions: revisions,
      );
    }
    return DiscussionReplyEditHistory(revisions: revisions);
  }

  Future<Either<DiscussionFailure, Unit>> deleteReply(String replyId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('$_base/replies/$replyId');
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionReplyDeleteFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionReplyDeleteFailed,
          ),
        ),
      );
    }
  }

  // --- Admin moderasi (GET/POST /api/v1/admin/discussions) ---

  static const _adminBase = '/api/v1/admin/discussions';

  Future<Either<DiscussionFailure, DiscussionPage>> listAdmin({
    String? status,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _adminBase,
        queryParameters: {
          'limit': limit,
          if (status != null && status.isNotEmpty) 'status': status,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      return Either.right(_parsePage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionQueueLoadFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionQueueLoadFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionItem>> getAdminDetail(
    String id,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_adminBase/$id');
      final raw = res.data?['data'];
      if (raw is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionDetailIncomplete),
        );
      }
      return Either.right(
        DiscussionItem.fromJson(Map<String, dynamic>.from(raw)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionDetailLoadFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(
            e,
            stack,
            fallback: l10n.discussionDetailLoadFailed,
          ),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionItem>> approveAdmin(
    String id, {
    List<List<int>?>? censoredFiles,
    List<List<String>>? contentWarnings,
  }) async {
    try {
      final hasCensored =
          censoredFiles?.any((f) => f != null && f.isNotEmpty) ?? false;
      final hasWarnings = contentWarnings?.any((w) => w.isNotEmpty) ?? false;

      final Response<Map<String, dynamic>> res;
      if (!hasCensored && !hasWarnings) {
        res = await _dio.post<Map<String, dynamic>>(
          '$_adminBase/$id/approve',
          data: <String, dynamic>{},
        );
      } else if (!hasCensored && hasWarnings) {
        res = await _dio.post<Map<String, dynamic>>(
          '$_adminBase/$id/approve',
          data: {'content_warnings': contentWarnings},
        );
      } else {
        final form = FormData();
        final files = censoredFiles ?? const <List<int>?>[];
        for (var i = 0; i < files.length; i++) {
          final bytes = files[i];
          if (bytes != null && bytes.isNotEmpty) {
            form.files.add(
              MapEntry(
                'file_$i',
                MultipartFile.fromBytes(
                  bytes,
                  filename: 'censored_$i.png',
                  contentType: DioMediaType('image', 'png'),
                ),
              ),
            );
          } else {
            form.files.add(
              MapEntry(
                'file_$i',
                MultipartFile.fromBytes(
                  const <int>[],
                  filename: 'empty_$i.bin',
                  contentType: DioMediaType('application', 'octet-stream'),
                ),
              ),
            );
          }
        }
        if (contentWarnings != null) {
          form.fields.add(
            MapEntry('content_warnings', jsonEncode(contentWarnings)),
          );
        }
        res = await _dio.post<Map<String, dynamic>>(
          '$_adminBase/$id/approve',
          data: form,
        );
      }

      final raw = res.data?['data'];
      if (raw is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionApproveResponseIncomplete),
        );
      }
      return Either.right(
        DiscussionItem.fromJson(Map<String, dynamic>.from(raw)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionApproveFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(e, stack, fallback: l10n.discussionApproveFailed),
        ),
      );
    }
  }

  Future<Either<DiscussionFailure, DiscussionItem>> rejectAdmin({
    required String id,
    required String note,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_adminBase/$id/reject',
        data: {'note': note.trim()},
      );
      final raw = res.data?['data'];
      if (raw is! Map) {
        return Either.left(
          DiscussionFailure(l10n.discussionRejectResponseIncomplete),
        );
      }
      return Either.right(
        DiscussionItem.fromJson(Map<String, dynamic>.from(raw)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.discussionRejectFailed));
    } catch (e, stack) {
      return Either.left(
        DiscussionFailure(
          unexpectedErrorText(e, stack, fallback: l10n.discussionRejectFailed),
        ),
      );
    }
  }


  Future<DiscussionLemmaLink> createLemmaLink({
    required String discussionId,
    required int start,
    required int end,
    required String wordId,
    String? replyId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$discussionId/lemma-links',
      data: {
        'start': start,
        'end': end,
        'word_id': wordId,
        'reply_id': ?replyId,
      },
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.discussionResponseIncomplete,
      );
    }
    return DiscussionLemmaLink.fromJson(data);
  }

  Future<DiscussionLemmaLink> proposeLemmaCorrection({
    required String discussionId,
    required String linkId,
    required String wordId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$discussionId/lemma-links/$linkId/corrections',
      data: {'word_id': wordId},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.discussionResponseIncomplete,
      );
    }
    return DiscussionLemmaLink.fromJson(data);
  }

  Future<DiscussionLemmaLink> resolveLemmaCorrection({
    required String discussionId,
    required String linkId,
    required String action,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/$discussionId/lemma-links/$linkId/resolve',
      data: {'action': action},
    );
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw DioException(
        requestOptions: res.requestOptions,
        message: l10n.discussionResponseIncomplete,
      );
    }
    return DiscussionLemmaLink.fromJson(data);
  }

  Future<void> deleteLemmaLink({
    required String discussionId,
    required String linkId,
  }) async {
    await _dio.delete<Map<String, dynamic>>(
      '$_base/$discussionId/lemma-links/$linkId',
    );
  }

  DiscussionPage _parsePage(Map<String, dynamic>? body) {
    final data = body?['data'];
    final meta = body?['meta'];
    final items = <DiscussionItem>[];
    if (data is List) {
      for (final raw in data.whereType<Map>()) {
        items.add(DiscussionItem.fromJson(Map<String, dynamic>.from(raw)));
      }
    }
    return DiscussionPage(
      items: items,
      nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
      hasMore: meta is Map && meta['has_more'] == true,
    );
  }

  DiscussionFailure _mapDio(DioException error, String fallback) =>
      DiscussionFailure(
        error.errorText(fallback, withRetryAfter: true),
        errorCode: error.apiCode,
      );
}
