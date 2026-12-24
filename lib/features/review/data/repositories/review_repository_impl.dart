import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/network/api_error_text.dart';
import '../../domain/entities/review_contribution.dart';
import '../../domain/failures/review_failure.dart';
import '../../domain/repositories/review_repository.dart';
import '../../../../core/i18n/l10n.dart';

const _base = '/api/v1/admin/contributions';

ReviewItem parseReviewItem(Map<String, dynamic> json) {
  return ReviewItem(
    id: json['id']?.toString() ?? '',
    contributorUsername: json['contributor_username']?.toString(),
    contributorDisplayName: json['contributor_display_name']?.toString(),
    entityType: json['entity_type']?.toString() ?? '',
    entityId: json['entity_id']?.toString() ?? '',
    action: json['action']?.toString() ?? '',
    status: json['status']?.toString() ?? '',
    createdAt: json['created_at']?.toString() ?? '',
    wordLemma: json['word_lemma']?.toString(),
    reopenedBy: json['reopened_by']?.toString(),
    reviewStatus: json['review_status']?.toString(),
    reviewComment: json['review_comment']?.toString(),
    reviewedAt: json['reviewed_at']?.toString(),
  );
}

Map<String, dynamic> asStringKeyMap(Object? raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return const {};
}

List<ReviewPriorDecision> parsePriorReviews(Object? raw) {
  if (raw is! List) return const [];
  final out = <ReviewPriorDecision>[];
  for (final item in raw.whereType<Map>()) {
    final map = asStringKeyMap(item);
    out.add(
      ReviewPriorDecision(
        reviewerId: map['reviewer_id']?.toString(),
        status: map['status']?.toString() ?? '',
        comment: map['comment']?.toString(),
        createdAt: map['created_at']?.toString() ?? '',
      ),
    );
  }
  return out;
}

ReviewItem _withLemmaFallback(ReviewItem item, Map<String, dynamic> entity) {
  final existing = item.wordLemma?.trim();
  if (existing != null && existing.isNotEmpty) return item;
  for (final key in const ['wordLemma', 'word_lemma', 'lemma']) {
    final raw = entity[key]?.toString().trim();
    if (raw != null && raw.isNotEmpty) {
      return ReviewItem(
        id: item.id,
        contributorUsername: item.contributorUsername,
        contributorDisplayName: item.contributorDisplayName,
        entityType: item.entityType,
        entityId: item.entityId,
        action: item.action,
        status: item.status,
        createdAt: item.createdAt,
        wordLemma: raw,
        reopenedBy: item.reopenedBy,
        reviewStatus: item.reviewStatus,
        reviewComment: item.reviewComment,
        reviewedAt: item.reviewedAt,
      );
    }
  }
  return item;
}

class ReviewRepositoryImpl implements ReviewRepository {
  ReviewRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<ReviewFailure, ReviewListPage>> list({
    String? status,
    String? entityType,
    String? wordId,
    bool mine = false,
    bool hideSkipped = false,
    bool prioritySort = true,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _base,
        queryParameters: {
          'limit': limit,
          'status': ?status,
          'entity_type': ?entityType,
          if (mine) 'mine': true,
          if (hideSkipped) 'hide_skipped': true,
          // Antrean global diacak server per user supaya lemma tidak seragam.
          // Riwayat (mine) tetap kronologis.
          if (!mine) 'randomize': true,
          if (!prioritySort) 'priority_sort': false,
          if (wordId != null && wordId.isNotEmpty) 'word_id': wordId,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      final data = body['data'];
      final meta = body['meta'];
      final items = <ReviewItem>[];
      if (data is List) {
        for (final raw in data.whereType<Map>()) {
          items.add(parseReviewItem(asStringKeyMap(raw)));
        }
      }
      return Either.right(
        ReviewListPage(
          items: items,
          nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
          hasMore: meta is Map && meta['has_more'] == true,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoQueueLoadFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoQueueLoadFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, ReviewDetail>> detail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
      final data = asStringKeyMap(res.data?['data']);
      final contribution = parseReviewItem(
        asStringKeyMap(data['contribution']),
      );
      final entity = asStringKeyMap(data['entity']);
      final review = data['review'];
      // Lemma antrean kadang null; entity anak biasanya punya wordLemma.
      final enriched = _withLemmaFallback(contribution, entity);
      return Either.right(
        ReviewDetail(
          contribution: enriched,
          entity: entity,
          reviewComment: review is Map ? review['comment']?.toString() : null,
          priorReviews: parsePriorReviews(data['prior_reviews']),
        ),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, l10n.reviewRepoSuggestionDetailLoadFailed),
      );
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSuggestionDetailLoadFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> approve(
    String id, {
    String? comment,
  }) {
    return _decide(id, 'approve', {
      if (comment != null && comment.trim().isNotEmpty)
        'comment': comment.trim(),
    });
  }

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> reject(
    String id, {
    required String comment,
  }) {
    return _decide(id, 'reject', {'comment': comment.trim()});
  }

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> correct(
    String id,
    Map<String, dynamic> body,
  ) {
    return _decide(id, 'correct', body);
  }

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> reopen(String id) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>('$_base/$id/reopen');
      final data = asStringKeyMap(res.data?['data']);
      return Either.right(
        ReviewDecisionResult(
          status: data['status']?.toString() ?? 'pending',
          reopenedBy: data['reopened_by']?.toString(),
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoReopenFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoReopenFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> skip(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('$_base/$id/skip');
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoSkipFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSkipFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> unskip(String id) async {
    try {
      await _dio.delete<Map<String, dynamic>>('$_base/$id/skip');
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoRestoreFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoRestoreFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> unverifyWord(String wordId) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/admin/words/$wordId/unverify',
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoUnverifyFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoUnverifyFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> verifyMeaning(String meaningId) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/admin/words/meanings/$meaningId/verify',
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoVerifyMeaningFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoVerifyMeaningFailed,
          ),
        ),
      );
    }
  }

  Future<Either<ReviewFailure, ReviewDecisionResult>> _decide(
    String id,
    String action,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/$id/$action',
        data: body,
      );
      final data = asStringKeyMap(res.data?['data']);
      return Either.right(
        ReviewDecisionResult(
          status: data['status']?.toString() ?? '',
          mergedIntoWordId: data['merged_into_word_id']?.toString(),
          reopenedBy: data['reopened_by']?.toString(),
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoDecisionSaveFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoDecisionSaveFailed,
          ),
        ),
      );
    }
  }

  ReviewFailure _mapDio(DioException error, String fallback) => ReviewFailure(
    error.errorText(fallback, withDetails: true),
    errorCode: error.apiCode,
  );
}
