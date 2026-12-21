import '../../domain/entities/lemma_search_match_mode.dart';
import '../../domain/entities/word_enrichment_filters.dart';
import '../../domain/entities/word_summary.dart';

/// State halaman Daftar Kata. q kosong + Sambas = browsing A-Z.
/// q terisi, atau mode Indonesia, memakai pencarian (`viaSearch`) supaya
/// hasil kosong tercatat sebagai search-miss.
class WordListState {
  const WordListState({
    this.q = '',
    this.filters = WordEnrichmentFilters.empty,
    this.letter,
    this.searchIn = 'lemma',
    this.qMatch = LemmaSearchMatchMode.contains,
    this.viaSearch = false,
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.lastSearchMissId,
  });

  final String q;

  /// Filter kategori multi + kelengkapan media.
  final WordEnrichmentFilters filters;

  /// Huruf awal lemma (a-z) saat browse A-Z. Null = semua huruf.
  final String? letter;

  /// `lemma` = Sambas, `translation` = Indonesia.
  final String searchIn;

  /// Cara cocok teks `q` saat panggil `/words/search`.
  final LemmaSearchMatchMode qMatch;

  /// Halaman ini datang dari `/words/search` (cursor id), bukan list A-Z.
  final bool viaSearch;

  final List<WordSummary> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;

  /// Miss id terakhir dari search 0 hasil (G3b koreksi ejaan).
  final String? lastSearchMissId;

  WordListState copyWith({
    String? q,
    WordEnrichmentFilters? filters,
    String? letter,
    bool clearLetter = false,
    String? searchIn,
    LemmaSearchMatchMode? qMatch,
    bool? viaSearch,
    List<WordSummary>? items,
    String? nextCursor,
    bool clearNextCursor = false,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? lastSearchMissId,
    bool clearLastSearchMissId = false,
  }) {
    return WordListState(
      q: q ?? this.q,
      filters: filters ?? this.filters,
      letter: clearLetter ? null : letter ?? this.letter,
      searchIn: searchIn ?? this.searchIn,
      qMatch: qMatch ?? this.qMatch,
      viaSearch: viaSearch ?? this.viaSearch,
      items: items ?? this.items,
      nextCursor: clearNextCursor ? null : nextCursor ?? this.nextCursor,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      lastSearchMissId: clearLastSearchMissId
          ? null
          : lastSearchMissId ?? this.lastSearchMissId,
    );
  }
}
