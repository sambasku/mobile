import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../core/i18n/l10n.dart';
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
    } catch (e) {
      return Either.left(BekesahFailure(e.toString()));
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
    } catch (e) {
      return Either.left(BekesahFailure(e.toString()));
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
    } catch (e) {
      return Either.left(BekesahFailure(e.toString()));
    }
  }

  Future<Either<BekesahFailure, Unit>> delete(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('$_base/$id');
      return Either.right(unit);
    } on DioException catch (e) {
      return Either.left(_mapDio(e, l10n.bekesahDeleteFailed));
    } catch (e) {
      return Either.left(BekesahFailure(e.toString()));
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

  BekesahCard _parseCard(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is! Map) {
      throw BekesahFailure(l10n.bekesahResponseIncomplete);
    }
    return BekesahCard.fromJson(Map<String, dynamic>.from(data));
  }

  BekesahFailure _mapDio(DioException error, String fallback) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message']?.toString();
      return BekesahFailure(
        message == null || message.isEmpty ? fallback : message,
        errorCode: data['error_code']?.toString(),
      );
    }
    return BekesahFailure(switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => l10n.bekesahConnectionFailed,
      _ => fallback,
    });
  }
}
