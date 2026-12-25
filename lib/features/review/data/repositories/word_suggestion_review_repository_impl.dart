import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../shared/domain/word_type_options.dart';
import '../../domain/entities/word_suggestion_review.dart';
import '../../domain/failures/review_failure.dart';
import '../../domain/repositories/word_suggestion_review_repository.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';
import 'review_repository_impl.dart';

const _base = '/api/v1/admin/word-suggestions';

WordSuggestionSummary _parseSummary(Map<String, dynamic> json) {
  final summary = asStringKeyMap(json['summary_changes']);
  return WordSuggestionSummary(
    id: json['id']?.toString() ?? '',
    wordId: json['word_id']?.toString() ?? '',
    wordLemma: json['word_lemma']?.toString() ?? '',
    contributorId: json['contributor_id']?.toString() ?? '',
    contributorUsername: json['contributor_username']?.toString(),
    contributorDisplayName: json['contributor_display_name']?.toString(),
    reason: json['reason']?.toString() ?? '',
    reasonCode: json['reason_code']?.toString() ?? 'other',
    status: json['status']?.toString() ?? '',
    createdAt: json['created_at']?.toString() ?? '',
    summaryLemma: summary['lemma']?.toString(),
    summaryNotes: summary['notes']?.toString(),
    meaningsCount: (summary['meanings_count'] as num?)?.toInt() ?? 0,
    examplesCount: (summary['examples_count'] as num?)?.toInt() ?? 0,
    imagesCount: (summary['images_count'] as num?)?.toInt() ?? 0,
  );
}

WordSuggestionFieldDiff _parseFieldDiff(Object? raw) {
  final map = asStringKeyMap(raw);
  return WordSuggestionFieldDiff(
    current: map['current']?.toString(),
    proposed: map['proposed']?.toString(),
    changed: map['changed'] == true,
  );
}

WordSuggestionDiffKind _diffKind(String? label, {required bool firstOfNew}) {
  switch (label) {
    case 'Kelas kata':
      return WordSuggestionDiffKind.wordClass;
    case 'Definisi':
      return WordSuggestionDiffKind.definition;
    case 'Kalimat contoh':
      return WordSuggestionDiffKind.example;
    case 'Arti contoh':
      return WordSuggestionDiffKind.exampleTranslation;
    case 'Pelafalan':
      return WordSuggestionDiffKind.pronunciation;
  }
  // Tanpa label dari API: baris pertama makna baru = definisi, sisanya terjemahan.
  return firstOfNew
      ? WordSuggestionDiffKind.definition
      : WordSuggestionDiffKind.translation;
}

/// Ubah `[{<idKey>, changes:[...]}]` jadi item diff; item tanpa perubahan dibuang.
List<WordSuggestionItemDiff> _parseItemDiffs(
  Object? raw,
  String idKey, {
  bool meaning = false,
}) {
  if (raw is! List) return const [];
  final items = <WordSuggestionItemDiff>[];
  for (final entry in raw.whereType<Map>()) {
    final itemId = entry[idKey]?.toString();
    final isNew = meaning && itemId == null;
    final changes = <WordSuggestionFieldDiff>[];
    final rawChanges = entry['changes'];
    if (rawChanges is List) {
      for (final change in rawChanges.whereType<Map>()) {
        if (change['changed'] != true) continue;
        final map = asStringKeyMap(change);
        final parsed = _parseFieldDiff(map);
        changes.add(
          WordSuggestionFieldDiff(
            current: parsed.current,
            proposed: parsed.proposed,
            changed: true,
            kind: _diffKind(
              map['label']?.toString(),
              firstOfNew: isNew && changes.isEmpty,
            ),
          ),
        );
      }
    }
    if (changes.isEmpty) continue;
    items.add(
      WordSuggestionItemDiff(itemId: itemId, isNew: isNew, changes: changes),
    );
  }
  return items;
}

List<String> _stringList(Object? raw, String key, String field) {
  final map = asStringKeyMap(raw);
  final list = map[key];
  if (list is! List) return const [];
  return [
    for (final item in list)
      if (item is Map)
        (item[field] ?? item['name'] ?? item['word_id'])?.toString() ?? ''
      else
        item.toString(),
  ].where((v) => v.isNotEmpty).toList();
}

WordSuggestionDetail _parseDetail(Map<String, dynamic> data) {
  final suggestion = asStringKeyMap(data['suggestion']);
  final diff = asStringKeyMap(data['diff']);
  final images = asStringKeyMap(diff['images']);
  final wordType = _parseFieldDiff(diff['word_type']);
  final groups = diff['groups'];

  List countList(Object? raw, String key) {
    final map = asStringKeyMap(raw);
    final list = map[key];
    return list is List ? list : const [];
  }

  return WordSuggestionDetail(
    id: suggestion['id']?.toString() ?? '',
    wordId: suggestion['word_id']?.toString() ?? '',
    wordLemma: suggestion['word_lemma']?.toString() ?? '',
    contributorId: suggestion['contributor_id']?.toString() ?? '',
    contributorUsername: suggestion['contributor_username']?.toString(),
    contributorDisplayName: suggestion['contributor_display_name']?.toString(),
    reason: suggestion['reason']?.toString() ?? '',
    reasonCode: suggestion['reason_code']?.toString() ?? 'other',
    status: suggestion['status']?.toString() ?? '',
    createdAt: suggestion['created_at']?.toString() ?? '',
    lemmaDiff: _parseFieldDiff(diff['lemma']),
    notesDiff: _parseFieldDiff(diff['notes']),
    wordTypeDiff: WordSuggestionFieldDiff(
      current: wordTypeOptionLabel(wordType.current),
      proposed: wordType.proposed == null
          ? null
          : wordTypeOptionLabel(wordType.proposed),
      changed: wordType.changed,
    ),
    meanings: _parseItemDiffs(diff['meanings'], 'meaning_id', meaning: true),
    examples: _parseItemDiffs(diff['examples'], 'example_id'),
    pronunciations: _parseItemDiffs(diff['pronunciations'], 'pronunciation_id'),
    categories: WordSuggestionListDiff(
      added: _stringList(diff['categories'], 'added', 'id'),
      removed: _stringList(diff['categories'], 'removed', 'id'),
    ),
    relations: WordSuggestionListDiff(
      added: _stringList(diff['relations'], 'added', 'lemma'),
      removed: _stringList(diff['relations'], 'removed', 'lemma'),
    ),
    variants: WordSuggestionListDiff(
      added: _stringList(diff['variants'], 'added', 'form'),
      removed: _stringList(diff['variants'], 'removed', 'form'),
    ),
    usageLabels: WordSuggestionListDiff(
      added: _stringList(diff['usage_labels'], 'added', 'name'),
      removed: _stringList(diff['usage_labels'], 'removed', 'name'),
    ),
    groups: WordSuggestionListDiff(
      added: [
        ..._stringList(groups, 'joined', 'name'),
        ..._stringList(groups, 'created', 'name'),
      ],
      removed: _stringList(groups, 'left', 'name'),
    ),
    imageUrlsAdded: _stringList(images, 'added', 'url'),
    imagesRemoved: countList(images, 'removed').length,
    primaryImageChanged: countList(images, 'set_primary').isNotEmpty,
    proposedChanges: asStringKeyMap(suggestion['proposed_changes']),
  );
}

class WordSuggestionReviewRepositoryImpl
    implements WordSuggestionReviewRepository {
  WordSuggestionReviewRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<ReviewFailure, WordSuggestionListPage>> list({
    String? status,
    int limit = 20,
    String? cursor,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        _base,
        queryParameters: {
          'limit': limit,
          if (status != null && status.isNotEmpty) 'status': status,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      final data = body['data'];
      final meta = body['meta'];
      final items = <WordSuggestionSummary>[];
      if (data is List) {
        for (final raw in data.whereType<Map>()) {
          items.add(_parseSummary(asStringKeyMap(raw)));
        }
      }
      return Either.right(
        WordSuggestionListPage(
          items: items,
          nextCursor: meta is Map ? meta['next_cursor']?.toString() : null,
          hasMore: meta is Map && meta['has_more'] == true,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoSuggestionsLoadFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSuggestionsLoadFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, WordSuggestionDetail>> detail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/$id');
      final data = asStringKeyMap(res.data?['data']);
      return Either.right(_parseDetail(data));
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoSuggestionLoadFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSuggestionLoadFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> approve(
    String id, {
    String? comment,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '$_base/$id/approve',
        data: {
          if (comment != null && comment.trim().isNotEmpty)
            'comment': comment.trim(),
        },
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, l10n.reviewRepoSuggestionApproveFailed),
      );
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSuggestionApproveFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> reject(
    String id, {
    required String comment,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '$_base/$id/reject',
        data: {'comment': comment.trim()},
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(_mapDio(error, l10n.reviewRepoSuggestionRejectFailed));
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSuggestionRejectFailed,
          ),
        ),
      );
    }
  }

  @override
  Future<Either<ReviewFailure, Unit>> correct(
    String id, {
    required Map<String, dynamic> correctedChanges,
    String? comment,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '$_base/$id/correct',
        data: {
          'entity_type': 'word_suggestion',
          'publish': true,
          'corrected_changes': correctedChanges,
          if (comment != null && comment.trim().isNotEmpty)
            'comment': comment.trim(),
        },
      );
      return Either.right(unit);
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, l10n.reviewRepoSuggestionCorrectFailed),
      );
    } catch (error, stack) {
      return Either.left(
        ReviewFailure(
          unexpectedErrorText(
            error,
            stack,
            fallback: l10n.reviewRepoSuggestionCorrectFailed,
          ),
        ),
      );
    }
  }
}

ReviewFailure _mapDio(DioException error, String fallback) => ReviewFailure(
  error.errorText(fallback),
  errorCode: error.apiCode ?? error.response?.statusCode?.toString(),
);
