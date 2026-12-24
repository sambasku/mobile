import 'dart:async';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/services/analytics_service.dart';
import '../../data/dict_search_q_match_prefs.dart';
import '../../domain/entities/lemma_search_match_mode.dart';
import '../../domain/entities/word_enrichment_filters.dart';
import '../../domain/entities/word_summary.dart';
import '../../domain/failures/dictionary_failure.dart';
import '../../domain/providers/dictionary_domain_providers.dart';
import '../../domain/usecases/list_words_use_case.dart';
import '../../domain/usecases/search_words_use_case.dart';
import '../models/word_list_state.dart';
import '../providers/letter_words_providers.dart';
import '../providers/search_history_provider.dart';

part 'word_list_providers.g.dart';

/// Debounce filter q. 700 ms = jeda ketikan; setelah settle baru fetch +
/// boleh rekam miss. Hit tengah ("sa" saat mengetik "sapaka") dibatalkan
/// lewat CancelToken, bukan lewat wajib tekan Enter.
const _kDebounceMs = 700;

/// Min huruf untuk commit miss (selaras API; lemma Sambas bisa 2 huruf).
const _kMinCommitLen = 2;

/// Notifier halaman Daftar Kata A-Z (18-api-list-words.md). Meniru
/// DictionarySearchNotifier: debounce, req id guard anti stale response,
/// sync lock anti double-fire. Bedanya: halaman 1 dimuat sejak build
/// (bukan idle menunggu query), q kosong = full A-Z.
///
/// keepAlive: cache list + posisi fetch tetap saat keluar ke detail /
/// beranda lalu kembali - jangan reload A-Z dari nol tiap buka.
///
/// PENTING: early-return (stale / !mounted) JANGAN tinggalkan
/// `isLoading: true` tanpa in-flight request - itu biang infinite
/// skeleton saat user back lalu masuk lagi (terutama korpus kosong).
@Riverpod(keepAlive: true)
class WordListNotifier extends _$WordListNotifier {
  Timer? _debounce;
  CancelToken? _httpCancel;
  int _loadReqId = 0;
  int _loadMoreReqId = 0;
  bool _isLoadingSync = false;
  bool _isLoadingMoreSync = false;

  /// Query terakhir yang sudah di-commit (debounce settle / Enter / blur).
  String? _missCommittedQ;

  @override
  WordListState build() {
    ref.onDispose(() {
      _debounce?.cancel();
      _debounce = null;
      _httpCancel?.cancel('dispose');
      _httpCancel = null;
    });

    // keepAlive: listener hilang saat pop, kembali saat push. Jika state
    // tersisa isLoading tanpa Future (race stale/dispose lama), pulihkan.
    // Riverpod 3: jangan baca/tulis `state` di dalam lifecycle - defer.
    ref.onResume(() {
      scheduleMicrotask(() {
        if (!ref.mounted) return;
        if (state.isLoading && !_isLoadingSync) {
          load();
        }
      });
    });

    scheduleMicrotask(() async {
      final saved = await DictSearchQMatchPrefs.read();
      if (ref.mounted && saved != state.qMatch) {
        state = state.copyWith(qMatch: saved);
      }
      if (ref.mounted) await load();
    });
    return const WordListState(isLoading: true);
  }

  /// Batalkan request yang masih di udara. Dipakai saat mode atau q
  /// berubah supaya jawaban lama tidak menimpa state yang baru.
  void _dropInFlight() {
    _httpCancel?.cancel('superseded');
    _httpCancel = null;
    _loadReqId++;
    _loadMoreReqId++;
    _isLoadingSync = false;
    _isLoadingMoreSync = false;
  }

  CancelToken _nextHttpToken() {
    _httpCancel?.cancel('superseded');
    final token = CancelToken();
    _httpCancel = token;
    return token;
  }

  bool _isCancelled(DictionaryFailure failure) =>
      failure.errorCode == 'REQUEST_CANCELLED';

  /// Filter q berubah (dari search box halaman list). Debounce 700 ms →
  /// reset + fetch halaman pertama dengan q baru (server-side). q kosong
  /// di mode Sambas → kembali full A-Z tanpa menunggu debounce.
  void onQueryChanged(String q) {
    final nextEmpty = q.trim().isEmpty;
    final alreadyIdleEmpty =
        nextEmpty &&
        state.q.trim().isEmpty &&
        !state.isLoading &&
        !_isLoadingSync &&
        state.items.isEmpty &&
        state.errorMessage == null;

    // Remount FTextField / echo onChange('') setelah empty load selesai
    // tidak boleh memicu refetch (bisa bikin skeleton + race).
    if (alreadyIdleEmpty) {
      if (q != state.q) state = state.copyWith(q: q);
      return;
    }

    state = state.copyWith(
      q: q,
      clearErrorMessage: true,
      clearLetter: !nextEmpty,
    );
    _missCommittedQ = null;
    if (nextEmpty) {
      _debounce?.cancel();
      if (state.searchIn == 'translation') {
        _dropInFlight();
        state = state.copyWith(
          items: const [],
          clearNextCursor: true,
          hasMore: false,
          isLoading: false,
          isLoadingMore: false,
          viaSearch: false,
        );
        return;
      }
      state = state.copyWith(
        items: const [],
        clearNextCursor: true,
        hasMore: false,
      );
      scheduleMicrotask(load);
      return;
    }
    _debounce?.cancel();
    // Setelah jeda ketikan: fetch + boleh rekam miss (0 hasil). Tidak perlu
    // Enter - user yang berhenti mengetik = sudah "mencari".
    _dropInFlight();
    if (state.isLoading) {
      state = state.copyWith(isLoading: false);
    }
    _debounce = Timer(const Duration(milliseconds: _kDebounceMs), () {
      final settled = state.q.trim();
      if (settled.length >= _kMinCommitLen) {
        _missCommittedQ = settled;
      }
      load(recordMiss: true);
    });
  }

  /// Commit segera: Enter, tombol Cari, blur idle, atau pilih riwayat.
  /// Debounce settle sudah merekam miss; ini untuk commit tanpa menunggu jeda.
  void commitSearch() {
    final q = state.q.trim();
    if (q.length < _kMinCommitLen) return;
    if (_missCommittedQ == q) return;
    _missCommittedQ = q;
    _debounce?.cancel();
    // Ada hasil → tidak perlu hit lagi hanya untuk miss.
    if (state.items.isNotEmpty && !state.isLoading && !_isLoadingSync) {
      return;
    }
    _dropInFlight();
    scheduleMicrotask(() => load(recordMiss: true));
  }

  /// Huruf awal lemma (browse A-Z). Hanya mode Sambas, q kosong.
  void onLetterChanged(String? rawLetter) {
    final normalized =
        rawLetter == null ? null : normalizeLetterParam(rawLetter);
    if (normalized == state.letter &&
        !state.isLoading &&
        state.items.isNotEmpty) {
      return;
    }
    if (state.searchIn != 'lemma' || state.q.trim().isNotEmpty) return;
    _debounce?.cancel();
    _dropInFlight();
    state = state.copyWith(
      letter: normalized,
      clearLetter: normalized == null,
      items: const [],
      clearNextCursor: true,
      hasMore: false,
      isLoading: true,
      isLoadingMore: false,
      viaSearch: false,
      clearErrorMessage: true,
    );
    scheduleMicrotask(load);
  }

  /// Filter kategori + kelengkapan berubah. Reset + fetch halaman pertama.
  void onFiltersChanged(WordEnrichmentFilters filters) {
    if (filters == state.filters) return;
    _debounce?.cancel();
    _dropInFlight();
    state = state.copyWith(
      filters: filters,
      items: const [],
      clearNextCursor: true,
      hasMore: false,
      isLoading: true,
      viaSearch: false,
      clearErrorMessage: true,
    );
    unawaited(
      AnalyticsService.instance.logDictFilterApply(
        categoryCount: filters.categories.length,
        hasAudio: filters.hasAudio,
        hasImage: filters.hasImage,
        hasExample: filters.hasExample,
        hasPronunciation: filters.hasPronunciation,
      ),
    );
    scheduleMicrotask(load);
  }

  /// Bersihkan field pencarian + reset ke A-Z (issue mobile#296).
  /// Dipanggil sebelum buka `/words` dari beranda supaya query lama di
  /// keepAlive tidak ikut tampil lagi.
  void clearSearchSession() {
    _debounce?.cancel();
    _dropInFlight();
    state = WordListState(isLoading: true, qMatch: state.qMatch);
    scheduleMicrotask(load);
  }

  void onQMatchChanged(LemmaSearchMatchMode qMatch) {
    if (qMatch == state.qMatch) return;
    unawaited(DictSearchQMatchPrefs.write(qMatch));
    _debounce?.cancel();
    _dropInFlight();
    state = state.copyWith(
      qMatch: qMatch,
      items: const [],
      clearNextCursor: true,
      hasMore: false,
      isLoading: true,
      isLoadingMore: false,
      clearErrorMessage: true,
    );
    scheduleMicrotask(load);
  }

  /// Sambas (`lemma`) atau Indonesia (`translation`).
  void onSearchInChanged(String searchIn) {
    if (searchIn == state.searchIn) return;
    _debounce?.cancel();
    _dropInFlight();
    final idleTranslation = searchIn == 'translation' && state.q.trim().isEmpty;
    state = state.copyWith(
      searchIn: searchIn,
      clearLetter: true,
      items: const [],
      clearNextCursor: true,
      hasMore: false,
      viaSearch: false,
      isLoading: !idleTranslation,
      isLoadingMore: false,
      clearErrorMessage: true,
    );
    if (idleTranslation) return;
    scheduleMicrotask(load);
  }

  /// Halaman berikutnya (infinite scroll: `maxScrollExtent - 200`).
  Future<void> loadMore() async {
    if (_isLoadingMoreSync ||
        _isLoadingSync ||
        !ref.mounted ||
        state.isLoading ||
        state.isLoadingMore ||
        !state.hasMore ||
        state.nextCursor == null) {
      return;
    }
    _isLoadingMoreSync = true;
    final reqId = ++_loadMoreReqId;
    final useSearch = state.searchIn == 'translation' || state.viaSearch;

    state = state.copyWith(isLoadingMore: true, clearErrorMessage: true);

    try {
      final result = useSearch
          ? await ref.read(searchWordsUseCaseProvider)(
              SearchWordsParams(
                query: state.q,
                cursor: state.nextCursor,
                searchIn: state.searchIn,
                qMatch: state.qMatch,
                recordMiss: false,
                filters: state.filters,
              ),
            )
          : await ref.read(listWordsUseCaseProvider)(
              ListWordsParams(
                q: state.q,
                letter: state.letter,
                cursor: state.nextCursor,
                filters: state.filters,
              ),
            );

      if (!ref.mounted || reqId != _loadMoreReqId) return;

      result.match(
        (failure) => state = state.copyWith(
          isLoadingMore: false,
          errorMessage: failure.message,
        ),
        (page) {
          final merged = [...state.items, ...page.items];
          state = state.copyWith(
            isLoadingMore: false,
            items: merged,
            nextCursor: page.nextCursor,
            clearNextCursor: page.nextCursor == null,
            hasMore: page.hasMore,
          );
        },
      );
    } catch (e, stack) {
      if (ref.mounted && reqId == _loadMoreReqId) {
        state = state.copyWith(
          isLoadingMore: false,
          errorMessage: unexpectedErrorText(e, stack),
        );
      }
    } finally {
      if (reqId == _loadMoreReqId) {
        _isLoadingMoreSync = false;
      }
    }
  }

  void _applyPage(WordSearchPage page, {required bool viaSearch}) {
    state = state.copyWith(
      isLoading: false,
      isLoadingMore: false,
      items: page.items,
      nextCursor: page.nextCursor,
      clearNextCursor: page.nextCursor == null,
      hasMore: page.hasMore,
      viaSearch: viaSearch,
      lastSearchMissId: page.searchMissId,
      clearLastSearchMissId: page.searchMissId == null,
    );
    if (viaSearch && state.q.trim().isNotEmpty) {
      AnalyticsService.instance.logSearchSubmit(
        queryLen: state.q.trim().length,
        searchIn: state.searchIn,
        qMatch: state.qMatch.wireValue,
        hasResults: page.items.isNotEmpty,
      );
      // Riwayat hanya untuk query bermakna (bukan browse A-Z) dan ada
      // hasilnya - menyimpan query tanpa hasil menumpuk riwayat dengan
      // ketikan yang salah.
      if (page.items.isNotEmpty) {
        unawaited(
          ref.read(searchHistoryControllerProvider.notifier).record(state.q),
        );
      }
    }
  }

  /// Halaman pertama (buka halaman / q berubah / pull-to-refresh / commit).
  /// [recordMiss] true setelah debounce settle atau [commitSearch].
  Future<void> load({bool recordMiss = false}) async {
    if (_isLoadingSync || !ref.mounted) return;
    _isLoadingSync = true;
    final reqId = ++_loadReqId;
    _loadMoreReqId++;
    _isLoadingMoreSync = false;
    final token = _nextHttpToken();

    final q = state.q;
    final searchIn = state.searchIn;

    state = state.copyWith(
      isLoading: true,
      isLoadingMore: false,
      clearErrorMessage: true,
    );

    try {
      if (searchIn == 'translation' && q.trim().isEmpty) {
        if (!ref.mounted || reqId != _loadReqId) return;
        state = state.copyWith(
          isLoading: false,
          items: const [],
          clearNextCursor: true,
          hasMore: false,
          viaSearch: false,
        );
        return;
      }

      if (searchIn == 'translation') {
        final result = await ref.read(searchWordsUseCaseProvider)(
          SearchWordsParams(
            query: q,
            searchIn: 'translation',
            qMatch: state.qMatch,
            recordMiss: recordMiss,
            filters: state.filters,
            cancelToken: token,
          ),
        );
        if (!ref.mounted || reqId != _loadReqId) return;
        result.match(
          (failure) {
            if (_isCancelled(failure)) return;
            state = state.copyWith(
              isLoading: false,
              errorMessage: failure.message,
            );
          },
          (page) => _applyPage(page, viaSearch: true),
        );
        return;
      }

      final listed = await ref.read(listWordsUseCaseProvider)(
        ListWordsParams(
          q: q,
          letter: q.trim().isEmpty ? state.letter : null,
          filters: state.filters,
          cancelToken: token,
        ),
      );
      if (!ref.mounted || reqId != _loadReqId) return;

      DictionaryFailure? failure;
      WordSearchPage? page;
      listed.match((error) => failure = error, (value) => page = value);
      final error = failure;
      if (error != null) {
        if (_isCancelled(error)) return;
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return;
      }

      final found = page;
      if (found == null) return;
      // Saringan Sambas kosong + q cukup panjang: coba pencarian lemma
      // (variasi + miss hanya bila [recordMiss]).
      if (found.items.isEmpty && q.trim().length >= 2) {
        final searched = await ref.read(searchWordsUseCaseProvider)(
          SearchWordsParams(
            query: q,
            searchIn: 'lemma',
            qMatch: state.qMatch,
            recordMiss: recordMiss,
            filters: state.filters,
            cancelToken: token,
          ),
        );
        if (!ref.mounted || reqId != _loadReqId) return;
        searched.match(
          (fail) {
            if (_isCancelled(fail)) return;
            _applyPage(found, viaSearch: false);
          },
          (hits) => _applyPage(hits, viaSearch: true),
        );
        return;
      }

      _applyPage(found, viaSearch: false);
    } catch (e, stack) {
      if (ref.mounted && reqId == _loadReqId) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: unexpectedErrorText(e, stack),
        );
      }
    } finally {
      if (reqId == _loadReqId) {
        _isLoadingSync = false;
      }
    }
  }
}
