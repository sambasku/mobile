import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_key.dart';
import '../../../../core/cache/cached_json_client.dart';
import '../../../../core/error/unexpected_error.dart';
import '../../../../core/models/api_response.dart';
import '../../../../core/models/image_attribution.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../domain/entities/lemma_search_match_mode.dart';
import '../../domain/entities/word_detail.dart';
import '../../domain/entities/meaning_visibility.dart';
import '../../domain/entities/word_enrichment_filters.dart';
import '../../domain/entities/word_of_day.dart';
import '../../domain/entities/word_summary.dart';
import '../../domain/failures/dictionary_failure.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../dataset/lemma_data_source_kind.dart';
import '../dataset/lemma_dataset_constants.dart';
import '../dataset/lemma_hybrid.dart';
import '../dataset/lemma_sticky_store.dart';
import '../datasources/dictionary_local_datasource.dart';
import '../datasources/dictionary_remote_datasource.dart';
import '../models/word_audio_dto.dart';
import '../models/word_detail_dto.dart';
import '../models/word_summary_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

class DictionaryRepositoryImpl implements DictionaryRepository {
  DictionaryRepositoryImpl(
    this._remoteDatasource, {
    this._dio,
    this._cache,
    this._local,
    LemmaStickyStore? sticky,
    bool Function()? isOffline,
    bool Function()? isVerifier,
    void Function(LemmaDataSourceKind kind)? onSource,
  }) : _isVerifier = isVerifier ?? (() => false),
       _gate = LemmaHybridGate(
         sticky: sticky ?? LemmaStickyStore(),
         isOffline: isOffline ?? () => false,
         onSource: onSource,
       );

  final DictionaryRemoteDatasource _remoteDatasource;
  final Dio? _dio;
  final CachedJsonClient? _cache;
  final DictionaryLocalDatasource? _local;
  final bool Function() _isVerifier;
  final LemmaHybridGate _gate;

  @override
  Future<Either<DictionaryFailure, WordSearchPage>> searchWords({
    required String query,
    required int limit,
    String? cursor,
    String searchIn = 'lemma',
    LemmaSearchMatchMode qMatch = LemmaSearchMatchMode.contains,
    bool recordMiss = true,
    WordEnrichmentFilters filters = WordEnrichmentFilters.empty,
    CancelToken? cancelToken,
  }) {
    return _gate.read(
      budget: LemmaDatasetConstants.searchTimeout,
      // Search miss = side-effect server; jangan bypass API karena sticky lokal.
      forceRemote: true,
      remote: () => _searchWordsRemote(
        query: query,
        limit: limit,
        cursor: cursor,
        searchIn: searchIn,
        qMatch: qMatch,
        recordMiss: recordMiss,
        filters: filters,
        cancelToken: cancelToken,
      ),
      local: () async {
        final local = _local;
        if (local == null) return null;
        return local.searchWords(
          query: query,
          limit: limit,
          cursor: cursor,
          searchIn: searchIn,
          qMatch: qMatch,
          filters: filters,
        );
      },
      localUnavailableMessage:
          'Kamus lokal belum siap. Coba lagi setelah online.',
    );
  }

  /// API hanya mengirim kata yang punya minimal satu makna terverifikasi ke
  /// pembaca umum, dan detail menyembunyikan makna yang masih menunggu.
  bool _showsAsVerified(WordSummaryDto dto) =>
      dto.isVerified || (!_isVerifier() && dto.status == 'published');

  Future<Either<DictionaryFailure, WordSearchPage>> _searchWordsRemote({
    required String query,
    required int limit,
    String? cursor,
    String searchIn = 'lemma',
    LemmaSearchMatchMode qMatch = LemmaSearchMatchMode.contains,
    bool recordMiss = true,
    WordEnrichmentFilters filters = WordEnrichmentFilters.empty,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDatasource.searchWords(
        {
          'q': query,
          'limit': limit,
          'cursor': ?cursor,
          'search_in': searchIn,
          'q_match': qMatch.wireValue,
          'record_miss': recordMiss ? '1' : '0',
          ...filters.toQueryParams(),
        },
        cancelToken: cancelToken,
      );

      if (response.success == false) {
        return Either.left(
          DictionaryFailure(
            response.message ?? 'Pencarian gagal',
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data;
      if (items == null) {
        return Either.left(
          DictionaryFailure(
            response.message ?? 'Pencarian gagal',
            errorCode: response.errorCode,
          ),
        );
      }

      final meta = response.meta;
      return Either.right(
        WordSearchPage(
          items: items
              .map(
                (dto) => WordSummary(
                  id: dto.id,
                  lemma: dto.lemma,
                  languageCode: dto.languageCode,
                  wordType: dto.wordType,
                  status: dto.status,
                  isVerified: dto.isVerified,
                  showsAsVerified: _showsAsVerified(dto),
                  matchedTranslation: dto.matchedTranslation,
                  sense: dto.sense,
                  usageLabels: List<String>.from(dto.usageLabels),
                ),
              )
              .toList(),
          nextCursor: meta?['next_cursor'] as String?,
          hasMore: meta?['has_more'] as bool? ?? false,
          searchMissId: meta?['search_miss_id'] as String?,
        ),
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return Either.left(
          const DictionaryFailure('', errorCode: 'REQUEST_CANCELLED'),
        );
      }
      return Either.left(
        _mapDio(
          error,
          fallback: 'Pencarian gagal. Coba lagi dalam beberapa saat.',
        ),
      );
    } catch (error, stack) {
      return Either.left(DictionaryFailure(unexpectedErrorText(error, stack)));
    }
  }

  @override
  Future<Either<DictionaryFailure, WordSearchPage>> listWords({
    required String q,
    required int limit,
    String? cursor,
    String? letter,
    bool? isVerified,
    WordEnrichmentFilters filters = WordEnrichmentFilters.empty,
    CancelToken? cancelToken,
  }) {
    return _gate.read(
      budget: LemmaDatasetConstants.searchTimeout,
      remote: () => _listWordsRemote(
        q: q,
        limit: limit,
        cursor: cursor,
        letter: letter,
        isVerified: isVerified,
        filters: filters,
        cancelToken: cancelToken,
      ),
      local: () async {
        final local = _local;
        if (local == null) return null;
        return local.listWords(
          q: q,
          limit: limit,
          cursor: cursor,
          letter: letter,
          isVerified: isVerified,
          filters: filters,
        );
      },
      localUnavailableMessage:
          'Kamus lokal belum siap. Coba lagi setelah online.',
    );
  }

  Future<Either<DictionaryFailure, WordSearchPage>> _listWordsRemote({
    required String q,
    required int limit,
    String? cursor,
    String? letter,
    bool? isVerified,
    WordEnrichmentFilters filters = WordEnrichmentFilters.empty,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _remoteDatasource.listWords(
        {
          'q': q,
          'limit': limit,
          'cursor': ?cursor,
          'letter': ?letter,
          'is_verified': ?isVerified,
          ...filters.toQueryParams(),
        },
        cancelToken: cancelToken,
      );

      if (response.success == false) {
        return Either.left(
          DictionaryFailure(
            response.message ?? 'Daftar kata gagal dimuat',
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data;
      if (items == null) {
        return Either.left(
          DictionaryFailure(
            response.message ?? 'Daftar kata gagal dimuat',
            errorCode: response.errorCode,
          ),
        );
      }

      final meta = response.meta;
      return Either.right(
        WordSearchPage(
          items: items
              .map(
                (dto) => WordSummary(
                  id: dto.id,
                  lemma: dto.lemma,
                  languageCode: dto.languageCode,
                  wordType: dto.wordType,
                  status: dto.status,
                  isVerified: dto.isVerified,
                  showsAsVerified: _showsAsVerified(dto),
                  sense: dto.sense,
                  usageLabels: List<String>.from(dto.usageLabels),
                ),
              )
              .toList(),
          nextCursor: meta?['next_cursor'] as String?,
          hasMore: meta?['has_more'] as bool? ?? false,
        ),
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        return Either.left(
          const DictionaryFailure('', errorCode: 'REQUEST_CANCELLED'),
        );
      }
      return Either.left(
        _mapDio(
          error,
          fallback: 'Daftar kata gagal dimuat. Coba lagi dalam beberapa saat.',
        ),
      );
    } catch (error, stack) {
      return Either.left(DictionaryFailure(unexpectedErrorText(error, stack)));
    }
  }

  @override
  Future<Either<DictionaryFailure, WordSearchPage>> listLatest({
    required int limit,
    String? cursor,
    bool forceRefresh = false,
  }) {
    return _gate.read(
      budget: LemmaDatasetConstants.searchTimeout,
      remote: () => _listLatestRemote(
        limit: limit,
        cursor: cursor,
        forceRefresh: forceRefresh,
      ),
      local: () async {
        final local = _local;
        if (local == null) return null;
        return local.listLatest(limit: limit, cursor: cursor);
      },
      localUnavailableMessage:
          'Kamus lokal belum siap. Coba lagi setelah online.',
    );
  }

  Future<Either<DictionaryFailure, WordSearchPage>> _listLatestRemote({
    required int limit,
    String? cursor,
    bool forceRefresh = false,
  }) async {
    try {
      final query = <String, dynamic>{
        'limit': limit,
        if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
      };
      final cache = _cache;
      final dio = _dio;
      late final ApiResponse<List<WordSummaryDto>> response;
      if (cache != null && dio != null) {
        final key = buildCacheKey(
          method: 'GET',
          path: '/api/v1/words/latest',
          query: query,
        );
        // Halaman dengan cursor: TTL feed, tapi hard miss hanya page-1
        // lewat forceRefresh.
        final envelope = await cache.getOrFetch(
          key: key,
          cacheClass: CacheClass.feedList,
          forceRefresh: forceRefresh && (cursor == null || cursor.isEmpty),
          fetch: () async {
            final resp = await dio.get<dynamic>(
              '/api/v1/words/latest',
              queryParameters: query,
            );
            final body = resp.data;
            if (body is! Map) {
              throw StateError('Envelope latest tidak valid');
            }
            return Map<String, dynamic>.from(body);
          },
        );
        response = ApiResponse<List<WordSummaryDto>>.fromJson(envelope, (
          Object? j,
        ) {
          if (j is! List) return <WordSummaryDto>[];
          return j
              .whereType<Map>()
              .map((e) => WordSummaryDto.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        });
      } else {
        response = await _remoteDatasource.listLatestWords(query);
      }

      if (response.success == false) {
        return Either.left(
          DictionaryFailure(
            response.message ?? 'Feed gagal dimuat',
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data;
      if (items == null) {
        return Either.left(
          DictionaryFailure(
            response.message ?? 'Feed gagal dimuat',
            errorCode: response.errorCode,
          ),
        );
      }

      final meta = response.meta;
      return Either.right(
        WordSearchPage(
          items: items
              .map(
                (dto) => WordSummary(
                  id: dto.id,
                  lemma: dto.lemma,
                  languageCode: dto.languageCode,
                  wordType: dto.wordType,
                  status: dto.status,
                  isVerified: dto.isVerified,
                  sense: dto.sense,
                  approvedAt: dto.approvedAt == null
                      ? null
                      : DateTime.tryParse(dto.approvedAt!),
                  usageLabels: List<String>.from(dto.usageLabels),
                ),
              )
              .toList(),
          nextCursor: meta?['next_cursor'] as String?,
          hasMore: meta?['has_more'] as bool? ?? false,
        ),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(
          error,
          fallback: 'Feed gagal dimuat. Coba lagi dalam beberapa saat.',
        ),
      );
    } catch (error, stack) {
      return Either.left(DictionaryFailure(unexpectedErrorText(error, stack)));
    }
  }

  @override
  Future<Either<DictionaryFailure, WordDetail>> getWordById(
    String id, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  }) {
    return _gate.read(
      budget: LemmaDatasetConstants.detailTimeout,
      remote: () => _getWordByIdRemote(
        id,
        forceRefresh: forceRefresh,
        focusMeaningId: focusMeaningId,
        includeUnverified: includeUnverified,
      ),
      local: () async {
        final local = _local;
        if (local == null) return null;
        final detail = await local.getWordById(id);
        if (detail == null) return null;
        return _withPublicMeaningVisibility(
          detail,
          focusMeaningId: focusMeaningId,
          includeUnverified: includeUnverified,
        );
      },
      localUnavailableMessage: 'Kata tidak tersedia di kamus lokal',
      localUnavailableCode: 'WORD_NOT_FOUND',
    );
  }

  Future<Either<DictionaryFailure, WordDetail>> _getWordByIdRemote(
    String id, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  }) async {
    try {
      final cache = _cache;
      final dio = _dio;
      WordDetailDto? dto;
      String? errorMessage;
      String? errorCode;
      var success = true;
      final focus = focusMeaningId?.trim();
      final query = <String, dynamic>{
        if (focus != null && focus.isNotEmpty) 'meaning': focus,
        if (includeUnverified) 'include_unverified': '1',
      };

      var relatedRaw = const <ContentRelatedLink>[];
      if (cache != null && dio != null) {
        final key = buildCacheKey(
          method: 'GET',
          path: '/api/v1/words/$id',
          query: query.isEmpty ? null : query,
        );
        final envelope = await cache.getOrFetch(
          key: key,
          cacheClass: CacheClass.dictionaryDetail,
          // Fokus makna = payload beda; jangan pakai cache verified-only.
          forceRefresh: forceRefresh || query.isNotEmpty,
          fetch: () async {
            final resp = await dio.get<dynamic>(
              '/api/v1/words/$id',
              queryParameters: query.isEmpty ? null : query,
            );
            final body = resp.data;
            if (body is! Map) {
              throw StateError('Envelope detail kata tidak valid');
            }
            return Map<String, dynamic>.from(body);
          },
        );
        success = envelope['success'] != false;
        errorMessage = envelope['message'] as String?;
        errorCode = envelope['error_code'] as String?;
        final raw = envelope['data'];
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          dto = WordDetailDto.fromJson(map);
          relatedRaw = ContentRelatedLink.listFromJson(map['related']);
        }
      } else {
        final response = await _remoteDatasource.getWordById(id);
        success = response.success != false;
        errorMessage = response.message;
        errorCode = response.errorCode;
        dto = response.data;
      }

      if (!success) {
        return Either.left(
          DictionaryFailure(
            errorMessage ?? 'Kata tidak ditemukan',
            errorCode: errorCode,
          ),
        );
      }

      if (dto == null) {
        return Either.left(
          DictionaryFailure(
            errorMessage ?? 'Kata tidak ditemukan',
            errorCode: errorCode ?? 'WORD_NOT_FOUND',
          ),
        );
      }

      return Either.right(
        _withPublicMeaningVisibility(
          _mapDetail(dto, related: relatedRaw),
          focusMeaningId: focus,
          includeUnverified: includeUnverified,
        ),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(
          error,
          fallback: 'Gagal memuat detail kata',
          notFoundMessage: 'Kata tidak ditemukan',
        ),
      );
    } catch (error, stack) {
      return Either.left(DictionaryFailure(unexpectedErrorText(error, stack)));
    }
  }

  @override
  Future<Either<DictionaryFailure, WordDetail>> getWordByLemma(
    String lemma, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  }) {
    return _gate.read(
      budget: LemmaDatasetConstants.detailTimeout,
      remote: () => _getWordByLemmaRemote(
        lemma,
        forceRefresh: forceRefresh,
        focusMeaningId: focusMeaningId,
        includeUnverified: includeUnverified,
      ),
      local: () async {
        final local = _local;
        if (local == null) return null;
        final detail = await local.getWordByLemma(lemma);
        if (detail == null) return null;
        return _withPublicMeaningVisibility(
          detail,
          focusMeaningId: focusMeaningId,
          includeUnverified: includeUnverified,
        );
      },
      localUnavailableMessage: 'Kata tidak tersedia di kamus lokal',
      localUnavailableCode: 'WORD_NOT_FOUND',
    );
  }

  Future<Either<DictionaryFailure, WordDetail>> _getWordByLemmaRemote(
    String lemma, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  }) async {
    try {
      final encoded = Uri.encodeComponent(lemma);
      final cache = _cache;
      final dio = _dio;
      WordDetailDto? dto;
      String? errorMessage;
      String? errorCode;
      var success = true;
      final focus = focusMeaningId?.trim();
      final query = <String, dynamic>{
        if (focus != null && focus.isNotEmpty) 'meaning': focus,
        if (includeUnverified) 'include_unverified': '1',
      };
      var relatedRaw = const <ContentRelatedLink>[];

      if (cache != null && dio != null) {
        final key = buildCacheKey(
          method: 'GET',
          path: '/api/v1/words/lemma/$encoded',
          query: query.isEmpty ? null : query,
        );
        final envelope = await cache.getOrFetch(
          key: key,
          cacheClass: CacheClass.dictionaryDetail,
          forceRefresh: forceRefresh || query.isNotEmpty,
          fetch: () async {
            final resp = await dio.get<dynamic>(
              '/api/v1/words/lemma/$encoded',
              queryParameters: query.isEmpty ? null : query,
            );
            final body = resp.data;
            if (body is! Map) {
              throw StateError('Envelope detail lemma tidak valid');
            }
            return Map<String, dynamic>.from(body);
          },
        );
        success = envelope['success'] != false;
        errorMessage = envelope['message'] as String?;
        errorCode = envelope['error_code'] as String?;
        final raw = envelope['data'];
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          dto = WordDetailDto.fromJson(map);
          relatedRaw = ContentRelatedLink.listFromJson(map['related']);
        }
      } else {
        final response = await _remoteDatasource.getWordByLemma(lemma);
        success = response.success != false;
        errorMessage = response.message;
        errorCode = response.errorCode;
        dto = response.data;
      }

      if (!success) {
        return Either.left(
          DictionaryFailure(
            errorMessage ?? 'Kata tidak ditemukan',
            errorCode: errorCode,
          ),
        );
      }

      if (dto == null) {
        return Either.left(
          DictionaryFailure(
            errorMessage ?? 'Kata tidak ditemukan',
            errorCode: errorCode ?? 'WORD_NOT_FOUND',
          ),
        );
      }

      return Either.right(
        _withPublicMeaningVisibility(
          _mapDetail(dto, related: relatedRaw),
          focusMeaningId: focus,
          includeUnverified: includeUnverified,
        ),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(
          error,
          fallback: 'Gagal memuat detail kata',
          notFoundMessage: 'Kata tidak ditemukan',
        ),
      );
    } catch (error, stack) {
      return Either.left(DictionaryFailure(unexpectedErrorText(error, stack)));
    }
  }

  @override
  Future<Either<DictionaryFailure, List<WordCategory>>> listCategories() {
    return _gate.read(
      budget: LemmaDatasetConstants.searchTimeout,
      remote: _listCategoriesRemote,
      local: () async {
        final local = _local;
        if (local == null) return null;
        return local.listCategories();
      },
      localUnavailableMessage: l10n.dictCategoryLoadFailed,
    );
  }

  Future<Either<DictionaryFailure, List<WordCategory>>>
  _listCategoriesRemote() async {
    try {
      final response = await _remoteDatasource.listCategories();

      if (response.success == false) {
        return Either.left(
          DictionaryFailure(
            response.message ?? l10n.dictCategoryLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      final items = response.data;
      if (items == null) {
        return Either.left(
          DictionaryFailure(
            response.message ?? l10n.dictCategoryLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      return Either.right(
        items.map((c) => WordCategory(id: c.id, name: c.name)).toList(),
      );
    } on DioException catch (e) {
      return Either.left(
        DictionaryFailure(
          e.errorText(l10n.dictCategoryLoadFailed),
          errorCode: e.apiCode,
        ),
      );
    }
  }

  @override
  Future<Either<DictionaryFailure, WordOfDay?>> getWordOfDay({
    bool forceRefresh = false,
  }) async {
    // WOTD tidak di-fake dari SQLite (plan Fase 1).
    if (_gate.preferLocal) {
      return Either.right(null);
    }
    try {
      final result = await _getWordOfDayRemote(
        forceRefresh: forceRefresh,
      ).timeout(LemmaDatasetConstants.detailTimeout);
      return switch (result) {
        Left(value: final failure) =>
          failure.errorCode == 'WORD_NOT_FOUND'
              ? Either.left(failure)
              : Either.right(null),
        Right(value: final value) => Either.right(value),
      };
    } catch (_) {
      return Either.right(null);
    }
  }

  Future<Either<DictionaryFailure, WordOfDay?>> _getWordOfDayRemote({
    bool forceRefresh = false,
  }) async {
    try {
      final cache = _cache;
      final dio = _dio;
      WordDetailDto? dto;
      String? errorMessage;
      String? errorCode;
      var success = true;

      if (cache != null && dio != null) {
        final key = buildCacheKey(method: 'GET', path: '/api/v1/words/today');
        final envelope = await cache.getOrFetch(
          key: key,
          cacheClass: CacheClass.wordOfDay,
          forceRefresh: forceRefresh,
          fetch: () async {
            final resp = await dio.get<dynamic>('/api/v1/words/today');
            final body = resp.data;
            if (body is! Map) {
              throw StateError('Envelope word-of-day tidak valid');
            }
            return Map<String, dynamic>.from(body);
          },
        );
        success = envelope['success'] != false;
        errorMessage = envelope['message'] as String?;
        errorCode = envelope['error_code'] as String?;
        final raw = envelope['data'];
        if (raw is Map) {
          dto = WordDetailDto.fromJson(Map<String, dynamic>.from(raw));
        }
      } else {
        final response = await _remoteDatasource.getWordOfDay();
        success = response.success != false;
        errorMessage = response.message;
        errorCode = response.errorCode;
        dto = response.data;
      }

      if (!success) {
        return Either.left(
          DictionaryFailure(
            errorMessage ?? l10n.dictWordOfDayLoadFailed,
            errorCode: errorCode,
          ),
        );
      }

      if (dto == null) return Either.right(null);

      return Either.right(
        WordOfDay(
          word: _mapDetail(dto),
          date: dto.date ?? '',
          isNewThisWeek: dto.isNewThisWeek,
        ),
      );
    } on DioException catch (error) {
      return Either.left(
        _mapDio(error, fallback: 'Gagal memuat kata hari ini'),
      );
    } catch (error, stack) {
      return Either.left(DictionaryFailure(unexpectedErrorText(error, stack)));
    }
  }

  WordDetail _withPublicMeaningVisibility(
    WordDetail detail, {
    String? focusMeaningId,
    bool includeUnverified = false,
  }) {
    final visible = visibleMeaningsForPublicDetail(
      detail.meanings,
      viewerIsVerifier: _isVerifier(),
      focusMeaningId: focusMeaningId,
      includeUnverified: includeUnverified,
    );
    if (visible.length == detail.meanings.length) return detail;
    return detail.withMeanings(visible);
  }

    WordDetail _mapDetail(
    WordDetailDto dto, {
    List<ContentRelatedLink> related = const [],
  }) => WordDetail(
    id: dto.id,
    lemma: dto.lemma,
    languageId: dto.languageId,
    notes: dto.notes,
    wordType: dto.wordType,
    status: dto.status,
    isVerified: dto.isVerified,
    isCorrected: dto.isCorrected,
    selfVerified: dto.selfVerified,
    verifiedAt: dto.verifiedAt,
    verifiedBy: dto.verifiedBy == null
        ? null
        : WordVerifier(
            username: dto.verifiedBy!.username,
            displayName:
                (dto.verifiedBy!.displayName?.trim().isNotEmpty == true)
                ? dto.verifiedBy!.displayName!.trim()
                : dto.verifiedBy!.username,
            role: dto.verifiedBy!.role,
          ),
    createdBy: dto.createdBy == null
        ? null
        : WordVerifier(
            username: dto.createdBy!.username,
            displayName: (dto.createdBy!.displayName?.trim().isNotEmpty == true)
                ? dto.createdBy!.displayName!.trim()
                : dto.createdBy!.username,
            role: dto.createdBy!.role,
          ),
    meanings: dto.meanings
        .map(
          (m) => WordMeaning(
            id: m.id,
            wordClassId: m.wordClass?.id,
            wordClassCode: m.wordClass?.code,
            // ponytail: format di mapper biar UI cukup pakai wordClassName
            wordClassName: m.wordClass == null
                ? null
                : (m.wordClass!.alias == null || m.wordClass!.alias!.isEmpty)
                ? m.wordClass!.name
                : '${m.wordClass!.name} (${m.wordClass!.alias})',
            definition: m.definition,
            orderIndex: m.orderIndex,
            isVerified: m.isVerified,
            needsReview: m.needsReview,
            verifiedAt: m.verifiedAt,
            verifiedBy: m.verifiedBy == null
                ? null
                : WordVerifier(
                    username: m.verifiedBy!.username,
                    displayName:
                        (m.verifiedBy!.displayName?.trim().isNotEmpty == true)
                        ? m.verifiedBy!.displayName!.trim()
                        : m.verifiedBy!.username,
                    avatarUrl: m.verifiedBy!.avatarUrl,
                    role: m.verifiedBy!.role,
                  ),
            // WIP review-flow: kontributor per makna (belum di-commit).
            createdBy: m.createdBy == null
                ? null
                : WordVerifier(
                    username: m.createdBy!.username,
                    displayName:
                        (m.createdBy!.displayName?.trim().isNotEmpty == true)
                        ? m.createdBy!.displayName!.trim()
                        : m.createdBy!.username,
                    avatarUrl: m.createdBy!.avatarUrl,
                    role: m.createdBy!.role,
                  ),
            translations: m.translations
                .map(
                  (t) => WordTranslation(
                    text: t.translationText,
                    type: t.translationType,
                    languageId: t.languageId,
                  ),
                )
                .toList(),
            examples: m.examples
                .map(
                  (e) => WordExample(
                    id: e.id,
                    sourceSentence: e.sourceSentence,
                    targetSentence: e.targetSentence,
                    audios: e.audios.map(_mapAudio).toList(),
                  ),
                )
                .toList(),
          ),
        )
        .toList(),
    categories: dto.categories
        .map((c) => WordCategory(id: c.id, name: c.name))
        .toList(),
    usageLabels: List<String>.from(dto.usageLabels),
    pronunciations: dto.pronunciations
        .map(
          (p) => WordPronunciation(
            id: p.id,
            notation: p.notation,
            value: p.value,
          ),
        )
        .toList(),
    audios: sortWordAudios(dto.audios.map(_mapAudio).toList()),
    images: dto.images
        .map(
          (i) => WordImage(
            id: i.id,
            url: i.url,
            altText: i.altText,
            isPrimary: i.isPrimary,
            isVerified: i.isVerified,
            contentWarnings: List<String>.from(i.contentWarnings),
            attribution: ImageAttribution.fromJson(i.attribution),
            sourceJinyeId: i.sourceJinyeId,
          ),
        )
        .toList(),
    relatedWords: dto.relatedWords
        .map(
          (r) => RelatedWord(
            wordId: r.wordId,
            lemma: r.lemma,
            relationType: r.relationType,
          ),
        )
        .toList(),
    appearsIn: dto.appearsIn
        .map(
          (r) => RelatedWord(
            wordId: r.wordId,
            lemma: r.lemma,
            relationType: r.relationType,
          ),
        )
        .toList(),
    appearsInKarya: dto.appearsInKarya
        .map(
          (r) => WordAppearsInKarya(
            karyaSlug: r.karyaSlug,
            karyaTitle: r.karyaTitle,
            excerptId: r.excerptId,
            excerptKind: r.excerptKind,
            start: r.start,
            end: r.end,
            snippet: r.snippet,
          ),
        )
        .toList(),
    // PRD relasi-lemma: kelompok makna published. Grup tanpa anggota lain
    // tidak berguna di UI (kata ini satu-satunya anggota) -> dibuang.
    meaningGroups: dto.meaningGroups
        .map(
          (g) => MeaningGroup(
            groupId: g.groupId,
            name: g.name,
            description: g.description,
            members: g.members
                .map(
                  (m) => MeaningGroupMember(
                    wordId: m.wordId,
                    lemma: m.lemma,
                    notes: m.notes,
                  ),
                )
                .toList(),
          ),
        )
        .where((g) => g.members.isNotEmpty)
        .toList(),
    variants: dto.variants
        .map(
          (v) => WordVariant(
            form: v.form,
            variantType: v.variantType,
            affixType: v.affixType,
            affixValue: v.affixValue,
            notes: v.notes,
          ),
        )
        .toList(),
    related: related,
  );

  WordAudio _mapAudio(WordAudioDto dto) => WordAudio(
    id: dto.id,
    url: dto.url,
    dialectId: dto.dialectId,
    speakerName: dto.speakerName,
    durationMs: dto.durationMs,
    isPrimary: dto.isPrimary,
    mimeType: dto.mimeType,
    isVerified: dto.isVerified,
  );

  DictionaryFailure _mapDio(
    DioException error, {
    required String fallback,
    String? notFoundMessage,
  }) {
    // 404 tanpa envelope berasal dari host/CDN, bukan "kata tidak ada".
    if (error.response?.statusCode == 404 && error.response?.data is Map) {
      return DictionaryFailure(
        error.apiMessage ?? notFoundMessage ?? 'Tidak ditemukan',
        errorCode: error.apiCode ?? 'WORD_NOT_FOUND',
      );
    }
    return DictionaryFailure(
      error.errorText(fallback),
      errorCode: error.apiCode,
    );
  }

  @override
  Future<void> recordView(String wordId) async {
    final dio = _dio;
    if (dio == null) return;
    await dio.post<dynamic>(
      '/api/v1/words/${Uri.encodeComponent(wordId)}/view',
      options: Options(sendTimeout: const Duration(seconds: 5)),
    );
  }
}
