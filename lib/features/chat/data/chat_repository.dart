import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/unexpected_error.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_error_text.dart';
import '../../jinye/domain/jinye_models.dart';
import '../domain/chat_models.dart';

/// API chat publik.
///
/// Histori + mutasi lewat REST (Turso SoT). Realtime: subscribe Supabase
/// `chat_messages` di [ChatRealtime] (F3) - gagal/kosong env → REST saja.
class ChatRepository {
  ChatRepository(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/chat';

  Future<Either<ChatFailure, ChatCapabilities>> getCapabilities() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/capabilities');
      final data = res.data?['data'];
      if (data is! Map) {
        return Either.left(ChatFailure(l10n.chatLoadFailed));
      }
      return Either.right(
        ChatCapabilities.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatLoadFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatLoadFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatMessagePage>> listMessages({
    int limit = 50,
    String? beforeCreatedAt,
    String? beforeId,
    String? afterCreatedAt,
    String? afterId,
    String? aroundId,
  }) async {
    try {
      final query = <String, dynamic>{
        'limit': limit,
        if (aroundId != null && aroundId.isNotEmpty) 'around_id': aroundId,
        if (aroundId == null || aroundId.isEmpty) ...{
          if (beforeCreatedAt != null && beforeId != null) ...{
            'before_created_at': beforeCreatedAt,
            'before_id': beforeId,
          },
          if (afterCreatedAt != null && afterId != null) ...{
            'after_created_at': afterCreatedAt,
            'after_id': afterId,
          },
        },
      };
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/messages',
        queryParameters: query,
      );
      return Either.right(_parsePage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatLoadFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatLoadFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatSearchPage>> searchMessages({
    required String q,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/messages/search',
        queryParameters: {
          'q': q.trim(),
          'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      return Either.right(_parseSearchPage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatLoadFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatLoadFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatMessage>> sendText({
    required String body,
    String? replyToId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/messages',
        data: {
          'kind': 'text',
          'body': body.trim(),
          if (replyToId != null && replyToId.isNotEmpty)
            'reply_to_id': replyToId,
        },
      );
      return Either.right(_parseMessage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatSendFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatSendFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatMessage>> sendSticker({
    required String stickerId,
    String? replyToId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/messages',
        data: {
          'kind': 'sticker',
          'sticker_id': stickerId,
          if (replyToId != null && replyToId.isNotEmpty)
            'reply_to_id': replyToId,
        },
      );
      return Either.right(_parseMessage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatSendFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatSendFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatMessage>> sendVoice({
    required File audioFile,
    required int durationMs,
    String? replyToId,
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
        if (replyToId != null && replyToId.isNotEmpty) 'reply_to_id': replyToId,
      });

      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/messages/voice',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return Either.right(_parseMessage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatVoiceSendFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatVoiceSendFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatMessage>> editMessage({
    required String id,
    required String body,
  }) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '$_base/messages/$id',
        data: {'body': body.trim()},
      );
      return Either.right(_parseMessage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatEditFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatEditFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, List<ChatMessageRevision>>> listRevisions(
    String id,
  ) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/messages/$id/revisions',
      );
      final data = res.data?['data'];
      if (data is! List) return Either.right(const []);
      return Either.right([
        for (final raw in data.whereType<Map>())
          ChatMessageRevision.fromJson(Map<String, dynamic>.from(raw)),
      ]);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatEditHistoryFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatEditHistoryFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ChatMessage>> deleteMessage(String id) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(
        '$_base/messages/$id',
      );
      return Either.right(_parseMessage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatDeleteFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatDeleteFailed),
        ),
      );
    }
  }


  Future<Either<ChatFailure, JinyeReactionSummary>> setReaction({
    required String messageId,
    required String kind,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '$_base/messages/$messageId/reactions',
        data: {'kind': kind},
      );
      return Either.right(_parseReactionSummary(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatReactionFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatReactionFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, JinyeReactionSummary>> clearReaction({
    required String messageId,
  }) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(
        '$_base/messages/$messageId/reactions',
      );
      return Either.right(_parseReactionSummary(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatReactionFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatReactionFailed),
        ),
      );
    }
  }

  JinyeReactionSummary _parseReactionSummary(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      return const JinyeReactionSummary(countsByKind: {}, total: 0);
    }
    return JinyeReactionSummary.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Either<ChatFailure, ChatPingStatus>> getPingStatus() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/ping');
      final data = res.data?['data'];
      if (data is! Map) {
        return Either.left(ChatFailure(l10n.chatLoadFailed));
      }
      return Either.right(
        ChatPingStatus.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatLoadFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatLoadFailed),
        ),
      );
    }
  }

  Future<Either<ChatFailure, ({ChatMessage message, ChatPingStatus status})>>
  sendPing() async {
    try {
      final res = await _dio.post<Map<String, dynamic>>('$_base/ping');
      final data = res.data?['data'];
      if (data is! Map) {
        return Either.left(ChatFailure(l10n.chatSendFailed));
      }
      final messageRaw = data['message'];
      final statusRaw = data['status'];
      if (messageRaw is! Map || statusRaw is! Map) {
        return Either.left(ChatFailure(l10n.chatSendFailed));
      }
      return Either.right((
        message: ChatMessage.fromJson(Map<String, dynamic>.from(messageRaw)),
        status: ChatPingStatus.fromJson(Map<String, dynamic>.from(statusRaw)),
      ));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.chatSendFailed));
    } catch (e, stack) {
      return Either.left(
        ChatFailure(
          unexpectedErrorText(e, stack, fallback: l10n.chatSendFailed),
        ),
      );
    }
  }

  ChatMessagePage _parsePage(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      return const ChatMessagePage(items: [], hasMore: false);
    }
    final items = <ChatMessage>[];
    final rawItems = data['items'];
    if (rawItems is List) {
      for (final raw in rawItems.whereType<Map>()) {
        items.add(ChatMessage.fromJson(Map<String, dynamic>.from(raw)));
      }
    }
    return ChatMessagePage(
      items: items,
      hasMore: data['has_more'] == true,
      hasMoreNewer: data.containsKey('has_more_newer')
          ? data['has_more_newer'] == true
          : null,
    );
  }

  ChatSearchPage _parseSearchPage(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      return const ChatSearchPage(items: [], hasMore: false);
    }
    final items = <ChatSearchHit>[];
    final rawItems = data['items'];
    if (rawItems is List) {
      for (final raw in rawItems.whereType<Map>()) {
        items.add(ChatSearchHit.fromJson(Map<String, dynamic>.from(raw)));
      }
    }
    final cursor = data['next_cursor']?.toString();
    return ChatSearchPage(
      items: items,
      hasMore: data['has_more'] == true,
      nextCursor: (cursor == null || cursor.isEmpty) ? null : cursor,
    );
  }

  ChatMessage _parseMessage(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      throw DioException(
        requestOptions: RequestOptions(path: _base),
        message: l10n.chatSendFailed,
      );
    }
    return ChatMessage.fromJson(Map<String, dynamic>.from(data));
  }

  ChatFailure _mapDio(DioException error, String fallback) => ChatFailure(
    error.errorText(fallback, withRetryAfter: true),
    errorCode: error.apiCode,
  );
}
