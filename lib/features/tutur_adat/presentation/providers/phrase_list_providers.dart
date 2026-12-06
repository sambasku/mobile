import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dictionary/data/providers/dictionary_data_providers.dart';
import '../../../dictionary/domain/entities/word_summary.dart';
import '../../../dictionary/domain/failures/dictionary_failure.dart';

/// Query listing phrase by `word_type` (peribahasa | idiom).
class PhraseListQuery {
  const PhraseListQuery({required this.wordType, this.q = ''});

  final String wordType;
  final String q;

  @override
  bool operator ==(Object other) =>
      other is PhraseListQuery &&
      other.wordType == wordType &&
      other.q == q;

  @override
  int get hashCode => Object.hash(wordType, q);
}

class PhraseListState {
  const PhraseListState({
    this.items = const [],
    this.nextCursor,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  final List<WordSummary> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;

  PhraseListState copyWith({
    List<WordSummary>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return PhraseListState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final phraseListProvider = AsyncNotifierProvider.autoDispose
    .family<PhraseList, PhraseListState, PhraseListQuery>(PhraseList.new);

/// ponytail: panggil remote datasource langsung + `word_type` di query map
/// supaya tidak perlu sentuh interface DictionaryRepository (+ semua stub test).
class PhraseList extends AsyncNotifier<PhraseListState> {
  PhraseList(this.query);
  final PhraseListQuery query;

  Map<String, dynamic> _params({String? cursor}) => {
        'q': query.q,
        'limit': 20,
        'word_type': query.wordType,
        'is_verified': true,
        'cursor': ?cursor,
      };

  Future<PhraseListState> _fetch({String? cursor}) async {
    final remote = ref.read(dictionaryRemoteDatasourceProvider);
    final response = await remote.listWords(_params(cursor: cursor));
    if (response.success == false) {
      throw DictionaryFailure(
        response.message ?? 'Daftar gagal dimuat',
        errorCode: response.errorCode,
      );
    }
    final items = response.data ?? const [];
    final meta = response.meta;
    return PhraseListState(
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
              usageLabels: List<String>.from(dto.usageLabels),
            ),
          )
          .toList(growable: false),
      nextCursor: meta?['next_cursor'] as String?,
      hasMore: meta?['has_more'] as bool? ?? false,
    );
  }

  @override
  Future<PhraseListState> build() async {
    try {
      return await _fetch();
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return const PhraseListState();
      rethrow;
    }
  }

  Future<void> reload({bool keepItems = false}) async {
    if (!ref.mounted) return;
    final previous = state.value;
    if (!keepItems) state = const AsyncLoading();
    final next = await AsyncValue.guard(_fetch);
    if (!ref.mounted) return;
    state = keepItems && next.hasError && previous != null
        ? AsyncData(previous)
        : next;
  }

  Future<void> loadMore() async {
    if (!ref.mounted) return;
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.nextCursor == null) {
      return;
    }
    state = AsyncData(current.copyWith(isLoadingMore: true));
    try {
      final page = await _fetch(cursor: current.nextCursor);
      if (!ref.mounted) return;
      state = AsyncData(
        PhraseListState(
          items: [...current.items, ...page.items],
          nextCursor: page.nextCursor,
          hasMore: page.hasMore,
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }
}
