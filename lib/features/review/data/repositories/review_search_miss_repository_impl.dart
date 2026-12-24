import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../domain/entities/review_search_miss.dart';
import '../../domain/failures/review_failure.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

const _base = '/api/v1/admin/search-misses';

ReviewSearchMiss _parse(Map<String, dynamic> json) {
  return ReviewSearchMiss(
    id: json['id']?.toString() ?? '',
    term: json['term']?.toString() ?? '',
    searchIn: json['direction']?.toString() ?? 'lemma',
    hitCount: int.tryParse(json['hit_count']?.toString() ?? '') ?? 0,
    isVisible: json['is_visible'] == true,
    isFulfilled: json['is_fulfilled'] == true,
  );
}

/// Repo panel pencarian kosong verifikator (#88).
/// List admin (semua miss) + toggle tayang ke beranda publik.
class ReviewSearchMissRepositoryImpl {
  ReviewSearchMissRepositoryImpl(this._dio);

  final Dio _dio;

  /// `fulfilled=false` = default panel: miss yang belum jadi kata.
  Future<Either<ReviewFailure, ReviewSearchMissPageData>> list({
    bool? fulfilled,
    bool? visible,
    int limit = 50,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _base,
        queryParameters: {
          'limit': limit,
          'fulfilled': ?fulfilled,
          'visible': ?visible,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      final data = body['data'];
      final meta = body['meta'];
      return Either.right(
        ReviewSearchMissPageData(
          items: [
            if (data is List)
              for (final raw in data)
                if (raw is Map) _parse(Map<String, dynamic>.from(raw)),
          ],
          nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
          hasMore: meta is Map && meta['has_more'] == true,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoSearchMissLoadFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSearchMissLoadFailed,
          ),
        ),
      );
    }
  }

  /// Toggle tayang beranda publik. API emit event feed search_miss
  /// show/hide otomatis — tidak ada kerjaan feed tambahan di sisi mobile.
  Future<Either<ReviewFailure, Unit>> setVisible(
    String id,
    bool visible,
  ) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '$_base/$id',
        data: {'is_visible': visible},
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, l10n.reviewRepoSearchMissPublishFailed),
      );
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSearchMissPublishFailed,
          ),
        ),
      );
    }
  }

  /// Koreksi term salah ketik warga (mis. "awdwdwa"). Gate verifikator;
  /// bentrok term lain → 409 dari API.
  Future<Either<ReviewFailure, Unit>> updateTerm(String id, String term) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '$_base/$id',
        data: {'term': term},
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, l10n.reviewRepoSearchMissCorrectFailed),
      );
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSearchMissCorrectFailed,
          ),
        ),
      );
    }
  }

  /// Singkirkan miss (soft delete) — spam / tidak layak. Swipe kiri.
  Future<Either<ReviewFailure, Unit>> dismiss(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('$_base/$id/dismiss');
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, l10n.reviewRepoSearchMissDismissFailed),
      );
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSearchMissDismissFailed,
          ),
        ),
      );
    }
  }

  /// Pass (lewati) — miss hilang dari panel user ini saja, per-user,
  /// idempotent (#88). Verifikator lain tetap melihatnya.
  Future<Either<ReviewFailure, Unit>> skip(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('$_base/$id/skip');
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoSearchMissSkipFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSearchMissSkipFailed,
          ),
        ),
      );
    }
  }

  ReviewFailure _mapDio(DioException error, String fallback) =>
      ReviewFailure(error.errorText(fallback), errorCode: error.apiCode);
}
