import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/word_enrichment_filters.dart';
import '../entities/word_summary.dart';
import '../failures/dictionary_failure.dart';
import '../repositories/dictionary_repository.dart';

/// Daftar semua kata A-Z (18-api-list-words.md) - browsing, bukan
/// pencarian: TIDAK ada rekaman search-miss di jalur ini.
class ListWordsUseCase {
  const ListWordsUseCase(this._repository);

  final DictionaryRepository _repository;

  Future<Either<DictionaryFailure, WordSearchPage>> call(
    ListWordsParams params,
  ) {
    // Gate publik: server memaksa verified; klien selalu kirim true.
    return _repository.listWords(
      q: params.q.trim(),
      limit: params.limit,
      cursor: params.cursor,
      letter: params.letter,
      isVerified: true,
      filters: params.filters,
      cancelToken: params.cancelToken,
    );
  }
}

class ListWordsParams {
  const ListWordsParams({
    required this.q,
    this.limit = 20,
    this.cursor,
    this.letter,
    this.isVerified,
    this.filters = WordEnrichmentFilters.empty,
    this.cancelToken,
  });

  final String q;
  final int limit;
  final String? cursor;

  /// Prefix lemma satu karakter A-Z (browse /huruf/:letter).
  final String? letter;

  /// Bila true, hanya kata terverifikasi (selaras web browse huruf).
  final bool? isVerified;

  final WordEnrichmentFilters filters;
  final CancelToken? cancelToken;
}
