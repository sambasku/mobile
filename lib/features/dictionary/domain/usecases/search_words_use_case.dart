import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/lemma_search_match_mode.dart';
import '../entities/word_enrichment_filters.dart';
import '../entities/word_summary.dart';
import '../failures/dictionary_failure.dart';
import '../repositories/dictionary_repository.dart';

class SearchWordsUseCase {
  const SearchWordsUseCase(this._repository);

  final DictionaryRepository _repository;

  Future<Either<DictionaryFailure, WordSearchPage>> call(
    SearchWordsParams params,
  ) {
    return _repository.searchWords(
      query: params.query.trim(),
      limit: params.limit,
      cursor: params.cursor,
      searchIn: params.searchIn,
      qMatch: params.qMatch,
      recordMiss: params.recordMiss,
      filters: params.filters,
      cancelToken: params.cancelToken,
    );
  }
}

class SearchWordsParams {
  const SearchWordsParams({
    required this.query,
    this.limit = 20,
    this.cursor,
    this.searchIn = 'lemma',
    this.qMatch = LemmaSearchMatchMode.contains,
    this.recordMiss = true,
    this.filters = WordEnrichmentFilters.empty,
    this.cancelToken,
  });

  final String query;
  final int limit;
  final String? cursor;
  final String searchIn;
  final LemmaSearchMatchMode qMatch;

  /// false = explore/typeahead; true = Enter / Cari / blur idle.
  final bool recordMiss;
  final WordEnrichmentFilters filters;
  final CancelToken? cancelToken;
}
