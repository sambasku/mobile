import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../entities/lemma_search_match_mode.dart';
import '../entities/word_detail.dart';
import '../entities/word_enrichment_filters.dart';
import '../entities/word_of_day.dart';
import '../entities/word_summary.dart';
import '../failures/dictionary_failure.dart';

abstract interface class DictionaryRepository {
  /// Pencarian kata (cursor-based). [searchIn] 'lemma' = Sambas->Indonesia
  /// (default), 'translation' = Indonesia->Sambas (reverse).
  Future<Either<DictionaryFailure, WordSearchPage>> searchWords({
    required String query,
    required int limit,
    String? cursor,
    String searchIn = 'lemma',
    LemmaSearchMatchMode qMatch = LemmaSearchMatchMode.contains,
    /// false = ketikan/explore (jangan rekam miss). true = commit.
    bool recordMiss = true,
    WordEnrichmentFilters filters = WordEnrichmentFilters.empty,
    CancelToken? cancelToken,
  });

  /// Detail kata by id. 404 WORD_NOT_FOUND → Failure.
  /// [forceRefresh] = hard miss L1 (pull-to-refresh).
  Future<Either<DictionaryFailure, WordDetail>> getWordById(
    String id, {
    bool forceRefresh = false,
    /// Fokus makna dari Periksa Kata - API ikutkan meski belum verified.
    String? focusMeaningId,
    /// Feed usulan / lemma baru - tampilkan semua makna published.
    bool includeUnverified = false,
  });

  /// Detail kata published by lemma (URL publik web / deep link).
  /// [forceRefresh] = hard miss L1 (pull-to-refresh).
  Future<Either<DictionaryFailure, WordDetail>> getWordByLemma(
    String lemma, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  });

  /// Kata hari ini. Right(null) = korpus published kosong (bukan error).
  /// [forceRefresh] = hard miss L1 (pull-to-refresh).
  Future<Either<DictionaryFailure, WordOfDay?>> getWordOfDay({
    bool forceRefresh = false,
  });

  /// Daftar semua kata A-Z (18-api-list-words.md). Cursor komposit
  /// opaque; [q] = filter contains server-side; [letter] = prefix A-Z;
  /// [isVerified] diteruskan ke query bila diisi (browse huruf = true).
  Future<Either<DictionaryFailure, WordSearchPage>> listWords({
    required String q,
    required int limit,
    String? cursor,
    String? letter,
    bool? isVerified,
    WordEnrichmentFilters filters = WordEnrichmentFilters.empty,
    CancelToken? cancelToken,
  });

  /// Feed beranda: kata published urut waktu persetujuan.
  /// [forceRefresh] = hard miss L1 untuk halaman pertama (pull-to-refresh).
  Future<Either<DictionaryFailure, WordSearchPage>> listLatest({
    required int limit,
    String? cursor,
    bool forceRefresh = false,
  });

  /// Daftar kategori/glosarium (GET /api/v1/categories) untuk filter
  /// browse A-Z (#50).
  Future<Either<DictionaryFailure, List<WordCategory>>> listCategories();

  /// Catat 1 view detail kata (docs/api/59-api-word-views.md). Best-effort.
  Future<void> recordView(String wordId);
}
