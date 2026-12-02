import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/comment_edit_history.dart';
import '../../domain/entities/comment_image.dart';
import '../../domain/entities/comment_page.dart';
import '../../domain/entities/word_comment.dart';
import '../../domain/failures/comment_failure.dart';
import '../../domain/repositories/comment_repository.dart';
import '../datasources/comment_remote_datasource.dart';
import '../models/comment_dto.dart';
import '../../../../shared/span_lemma/lemma_links_parse.dart';
import '../models/comment_image_dto.dart';
import '../models/create_comment_request_dto.dart';
import '../models/update_comment_request_dto.dart';
import '../../../../core/i18n/l10n.dart';

class CommentRepositoryImpl implements CommentRepository {
  CommentRepositoryImpl(this._remoteDatasource, this._dio);

  final CommentRemoteDatasource _remoteDatasource;
  final Dio _dio;

  @override
  Future<Either<CommentFailure, CommentPage>> listByWord({
    required String wordId,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final response = await _remoteDatasource.listByWord(
        wordId,
        {
          'limit': limit,
          'cursor': ?cursor,
        },
      );

      if (response.success == false) {
        return Either.left(
          CommentFailure(
            response.message ?? l10n.commentLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data ?? const <CommentDto>[];
      final meta = response.meta;
      return Either.right(
        CommentPage(
          items: items.map(_toEntity).toList(growable: false),
          nextCursor: meta?['next_cursor'] as String?,
          hasMore: meta?['has_more'] as bool? ?? false,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error, fallback: 'Gagal memuat komentar'));
    } catch (error) {
      return Either.left(CommentFailure(error.toString()));
    }
  }

  @override
  Future<CommentUploadCredentials> getUploadToken() async {
    try {
      final response = await _remoteDatasource.getUploadToken('/comments');
      if (response.success == false || response.data == null) {
        throw DioException(
          requestOptions: RequestOptions(path: '/api/v1/comments/upload-token'),
          message: response.message ?? l10n.commentPhotoUploadFailed,
        );
      }
      final dto = response.data!;
      return CommentUploadCredentials(
        token: dto.token,
        signature: dto.signature,
        expire: dto.expire,
        publicKey: dto.publicKey,
        uploadEndpoint: dto.uploadEndpoint,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 503) {
        final code = (e.response?.data is Map)
            ? (e.response!.data as Map)['error_code']
            : null;
        if (code == 'IMAGE_UPLOAD_UNAVAILABLE') {
          throw const CommentImageUploadUnavailable();
        }
      }
      rethrow;
    }
  }

  @override
  Future<Either<CommentFailure, WordComment>> create({
    required String wordId,
    required String body,
    CommentImageStaging? image,
    String? stickerId,
  }) async {
    try {
      final response = await _remoteDatasource.create(
        wordId,
        CreateCommentRequestDto(
          body: body,
          image: image == null
              ? null
              : CreateCommentImageInputDto(
                  url: image.url,
                  providerFileId: image.providerFileId,
                ),
          stickerId: stickerId,
        ),
      );

      if (response.success == false || response.data == null) {
        return Either.left(
          CommentFailure(
            response.message ?? l10n.commentSendFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      return Either.right(_toEntity(response.data!));
    } on DioException catch (error) {
      return Either.left(_mapDio(error, fallback: 'Gagal mengirim komentar'));
    } catch (error) {
      return Either.left(CommentFailure(error.toString()));
    }
  }

  @override
  Future<Either<CommentFailure, WordComment>> createAudio({
    required String wordId,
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
        '/api/v1/words/$wordId/comments/audio',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final envelope = res.data;
      if (envelope == null || envelope['success'] != true) {
        return Either.left(
          CommentFailure(
            (envelope?['message'] as String?) ?? l10n.commentVoiceFailed,
            errorCode: envelope?['error_code'] as String?,
          ),
        );
      }
      final data = envelope['data'];
      if (data is! Map) {
        return Either.left(
          const CommentFailure('Balasan suara tidak lengkap'),
        );
      }
      return Either.right(
        _toEntity(CommentDto.fromJson(Map<String, dynamic>.from(data))),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, fallback: 'Gagal mengirim rekaman suara'),
      );
    } catch (error) {
      return Either.left(CommentFailure(error.toString()));
    }
  }

  @override
  Future<Either<CommentFailure, WordComment>> update({
    required String commentId,
    required String body,
  }) async {
    try {
      final response = await _remoteDatasource.update(
        commentId,
        UpdateCommentRequestDto(body: body),
      );
      if (response.success == false || response.data == null) {
        return Either.left(
          CommentFailure(
            response.message ?? l10n.commentEditFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(_toEntity(response.data!));
    } on DioException catch (error) {
      return Either.left(_mapDio(error, fallback: l10n.commentEditFailed));
    } catch (error) {
      return Either.left(CommentFailure(error.toString()));
    }
  }

  @override
  Future<Either<CommentFailure, CommentEditHistory>> editHistory(
    String commentId,
  ) async {
    try {
      final response = await _remoteDatasource.editHistory(commentId);
      if (response.success == false || response.data == null) {
        return Either.left(
          CommentFailure(
            response.message ?? l10n.commentEditHistoryFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      final raw = response.data;
      if (raw is! Map) {
        return Either.left(
          CommentFailure(l10n.commentEditHistoryFailed),
        );
      }
      return Either.right(
        _parseEditHistory(Map<String, dynamic>.from(raw)),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, fallback: l10n.commentEditHistoryFailed),
      );
    } catch (error) {
      return Either.left(CommentFailure(error.toString()));
    }
  }

  CommentEditHistory _parseEditHistory(Map<String, dynamic> data) {
    final current = data['current'];
    final revisionsRaw = data['revisions'];
    final revisions = <CommentEditRevision>[];
    if (revisionsRaw is List) {
      for (final raw in revisionsRaw) {
        if (raw is! Map) continue;
        final map = Map<String, dynamic>.from(raw);
        final body = map['body']?.toString();
        if (body == null || body.isEmpty) continue;
        revisions.add(
          CommentEditRevision(
            body: body,
            editorId: map['editor_id']?.toString() ?? '',
            createdAt: map['created_at']?.toString() ?? '',
          ),
        );
      }
    }
    if (current is Map) {
      final c = Map<String, dynamic>.from(current);
      return CommentEditHistory(
        currentBody: c['body']?.toString(),
        currentUpdatedAt: c['updated_at']?.toString(),
        isEdited: c['is_edited'] == true,
        revisions: revisions,
      );
    }
    return CommentEditHistory(revisions: revisions);
  }

  @override
  Future<Either<CommentFailure, void>> delete(String commentId) async {
    try {
      final response = await _remoteDatasource.delete(commentId);

      if (response.success == false) {
        return Either.left(
          CommentFailure(
            response.message ?? l10n.commentDeleteFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(null);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, fallback: 'Gagal menghapus komentar'));
    } catch (error) {
      return Either.left(CommentFailure(error.toString()));
    }
  }

  WordComment _toEntity(CommentDto dto) => WordComment(
        id: dto.id,
        wordId: dto.wordId,
        userId: dto.userId,
        username: dto.username,
        displayName: dto.displayName,
        avatarUrl: dto.avatarUrl,
        isVerifier: dto.isVerifier,
        isSponsor: dto.isSponsor,
        sponsorTier: dto.sponsorTier,
        displayedRoleBadge: dto.displayedRoleBadge,
        body: dto.body,
        audioUrl: dto.audioUrl,
        audioMimeType: dto.audioMimeType,
        audioDurationMs: dto.audioDurationMs,
        image: dto.image == null
            ? null
            : CommentImage(
                status: dto.image!.status,
                publicUrl: dto.image!.publicUrl,
                contentWarnings: dto.image!.contentWarnings,
              ),
        stickerId: dto.stickerId,
        createdAt: dto.createdAt,
        status: dto.status,
        upvotes: dto.upvotes,
        downvotes: dto.downvotes,
        isEdited: dto.isEdited,
        updatedAt: dto.updatedAt,
        lemmaLinks: parseLemmaLinksWire(dto.lemmaLinks),
      );

  CommentFailure _mapDio(DioException error, {required String fallback}) {
    final data = error.response?.data;
    if (data is Map<String, dynamic>) {
      final code = data['error_code'] as String?;
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        final proper = switch (code) {
          'WORD_NOT_FOUND' => 'Kata tidak ditemukan',
          'COMMENT_NOT_FOUND' => 'Komentar tidak ditemukan',
          'FORBIDDEN' => 'Kamu tidak bisa menghapus komentar ini',
          _ => message,
        };
        return CommentFailure(proper, errorCode: code);
      }
      return CommentFailure(_fallbackForStatus(error.response?.statusCode, code),
          errorCode: code);
    }
    return CommentFailure(_fallbackForStatus(error.response?.statusCode, null));
  }

  String _fallbackForStatus(int? statusCode, String? errorCode) {
    if (statusCode == 429 || errorCode == 'RATE_LIMITED') {
      return l10n.commentRateLimited;
    }
    if (statusCode == 401) {
      return 'Sesi berakhir, silakan masuk kembali';
    }
    if (statusCode == 403) {
      return 'Kamu tidak bisa menghapus komentar ini';
    }
    if (statusCode != null && statusCode >= 500) {
      return l10n.commonServerError;
    }
    return l10n.commonGenericError;
  }
}
