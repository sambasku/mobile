import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/error/unexpected_error.dart';
import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_error_text.dart';
import '../../jinye/domain/jinye_models.dart';
import '../domain/bekesah_models.dart';

class BekesahRepository {
  BekesahRepository(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/bekesah';

  Future<Either<BekesahFailure, BekesahPage>> listFollowing({
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _base,
        queryParameters: {
          'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      return Either.right(_parsePage(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahLoadFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahLoadFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, BekesahCard>> getDetail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
      return Either.right(_parseCard(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahLoadFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahLoadFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, BekesahCard>> create({
    required String bodyMarkdown,
    double? lat,
    double? lng,
    String? locationLabel,
  }) async {
    try {
      final label = locationLabel?.trim();
      final res = await _dio.post<Map<String, dynamic>>(
        _base,
        data: {
          'body_markdown': bodyMarkdown.trim(),
          'lat': ?lat,
          'lng': ?lng,
          'location_label': ?(label == null || label.isEmpty ? null : label),
        },
      );
      return Either.right(_parseCard(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahSendFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahSendFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, BekesahCommentPage>> listComments(
    String bekesahId, {
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(bekesahId)}/comments',
        queryParameters: {
          'limit': limit,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      return Either.right(_parseComments(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahLoadFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahLoadFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, BekesahComment>> createComment({
    required String bekesahId,
    required String body,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(bekesahId)}/comments',
        data: {'body': body.trim()},
      );
      final data = res.data?['data'];
      if (data is! Map) {
        return Either.left(BekesahFailure(l10n.bekesahResponseIncomplete));
      }
      return Either.right(
        BekesahComment.fromJson(Map<String, dynamic>.from(data)),
      );
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahCommentFailed));
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahCommentFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, Unit>> deleteComment({
    required String bekesahId,
    required String commentId,
  }) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(bekesahId)}/comments/${Uri.encodeComponent(commentId)}',
      );
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.commentDeleteFailed));
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.commentDeleteFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, JinyeReactionSummary>> reactions({
    required String bekesahId,
    String? commentId,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _reactionPath(bekesahId, commentId),
      );
      return Either.right(_parseReactions(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahReactionFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahReactionFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, JinyeReactionSummary>> setReaction({
    required String bekesahId,
    required String kind,
    String? commentId,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        _reactionPath(bekesahId, commentId),
        data: {'kind': kind},
      );
      return Either.right(_parseReactions(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahReactionFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahReactionFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, JinyeReactionSummary>> clearReaction({
    required String bekesahId,
    String? commentId,
  }) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(
        _reactionPath(bekesahId, commentId),
      );
      return Either.right(_parseReactions(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahReactionFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahReactionFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, BekesahCard>> repost(String id) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(id)}/repost',
      );
      return Either.right(_parseCard(res.data));
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahRepostFailed));
    } on BekesahFailure catch (e) {
      return Either.left(e);
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahRepostFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, Unit>> unrepost(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '$_base/${Uri.encodeComponent(id)}/repost',
      );
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahRepostFailed));
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahRepostFailed),
        ),
      );
    }
  }

  Future<Either<BekesahFailure, Unit>> delete(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('$_base/$id');
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahDeleteFailed));
    } catch (e, stack) {
      return Either.left(
        BekesahFailure(
          unexpectedErrorText(e, stack, fallback: l10n.bekesahDeleteFailed),
        ),
      );
    }
  }

  BekesahPage _parsePage(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! List) {
      throw BekesahFailure(l10n.bekesahResponseIncomplete);
    }
    final items = <BekesahCard>[
      for (final row in data)
        if (row is Map) BekesahCard.fromJson(Map<String, dynamic>.from(row)),
    ];
    final meta = body?['meta'];
    String? cursor;
    var hasMore = false;
    if (meta is Map) {
      final raw = meta['next_cursor'];
      if (raw is String && raw.isNotEmpty) cursor = raw;
      hasMore = meta['has_more'] == true;
    }
    return BekesahPage(items: items, nextCursor: cursor, hasMore: hasMore);
  }

  String _reactionPath(String bekesahId, String? commentId) {
    final id = Uri.encodeComponent(bekesahId);
    if (commentId == null || commentId.isEmpty) {
      return '$_base/$id/reactions';
    }
    return '$_base/$id/comments/${Uri.encodeComponent(commentId)}/reactions';
  }

  BekesahCommentPage _parseComments(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! List) {
      throw BekesahFailure(l10n.bekesahResponseIncomplete);
    }
    final items = <BekesahComment>[
      for (final row in data)
        if (row is Map) BekesahComment.fromJson(Map<String, dynamic>.from(row)),
    ];
    final meta = body?['meta'];
    String? cursor;
    var hasMore = false;
    if (meta is Map) {
      final raw = meta['next_cursor'];
      if (raw is String && raw.isNotEmpty) cursor = raw;
      hasMore = meta['has_more'] == true;
    }
    return BekesahCommentPage(
      items: items,
      nextCursor: cursor,
      hasMore: hasMore,
    );
  }

  JinyeReactionSummary _parseReactions(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      throw BekesahFailure(l10n.bekesahResponseIncomplete);
    }
    return JinyeReactionSummary.fromJson(Map<String, dynamic>.from(data));
  }

  BekesahCard _parseCard(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      throw BekesahFailure(l10n.bekesahResponseIncomplete);
    }
    return BekesahCard.fromJson(Map<String, dynamic>.from(data));
  }

  BekesahFailure _mapDio(DioException error, String fallback) =>
      BekesahFailure(error.errorText(fallback), errorCode: error.apiCode);
}
