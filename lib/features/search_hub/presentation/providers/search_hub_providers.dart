import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/search_hub_repository.dart';
import '../../domain/search_hub_models.dart';

final searchHubRepositoryProvider = Provider<SearchHubRepository>((ref) {
  return SearchHubRepository(ref.watch(dioProvider));
});

class SearchHubState {
  const SearchHubState({
    this.query = '',
    this.chip = SearchHubChip.all,
    this.trending = const [],
    this.results = const [],
    this.trendingLoaded = false,
    this.trendingError = false,
    this.isLoadingTrending = false,
    this.isSearching = false,
    this.searchError = false,
  });

  final String query;
  final SearchHubChip chip;
  final List<TrendingHashtag> trending;
  final List<HubSearchItem> results;
  final bool trendingLoaded;
  final bool trendingError;
  final bool isLoadingTrending;
  final bool isSearching;
  final bool searchError;

  bool get hasQuery => normalizeHubQuery(query).isNotEmpty;

  SearchHubState copyWith({
    String? query,
    SearchHubChip? chip,
    List<TrendingHashtag>? trending,
    List<HubSearchItem>? results,
    bool? trendingLoaded,
    bool? trendingError,
    bool? isLoadingTrending,
    bool? isSearching,
    bool? searchError,
  }) {
    return SearchHubState(
      query: query ?? this.query,
      chip: chip ?? this.chip,
      trending: trending ?? this.trending,
      results: results ?? this.results,
      trendingLoaded: trendingLoaded ?? this.trendingLoaded,
      trendingError: trendingError ?? this.trendingError,
      isLoadingTrending: isLoadingTrending ?? this.isLoadingTrending,
      isSearching: isSearching ?? this.isSearching,
      searchError: searchError ?? this.searchError,
    );
  }
}

class SearchHubNotifier extends Notifier<SearchHubState> {
  static const _debounce = Duration(milliseconds: 320);
  static const _allLimit = 12;
  static const _chipLimit = 20;

  Timer? _timer;
  var _searchGen = 0;

  @override
  SearchHubState build() {
    ref.onDispose(() => _timer?.cancel());
    Future<void>.microtask(loadTrending);
    return const SearchHubState(isLoadingTrending: true);
  }

  Future<void> loadTrending() async {
    if (!ref.mounted) return;
    state = state.copyWith(isLoadingTrending: true, trendingError: false);
    try {
      final items = await ref
          .read(searchHubRepositoryProvider)
          .fetchTrending(limit: 10);
      if (!ref.mounted) return;
      state = state.copyWith(
        trending: items,
        trendingLoaded: true,
        isLoadingTrending: false,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingTrending: false,
        trendingLoaded: true,
        trendingError: true,
      );
    }
  }

  void onQueryChanged(String raw) {
    state = state.copyWith(query: raw, searchError: false);
    _timer?.cancel();
    final q = normalizeHubQuery(raw);
    if (q.isEmpty) {
      _searchGen++;
      state = state.copyWith(results: const [], isSearching: false);
      return;
    }
    state = state.copyWith(isSearching: true);
    _timer = Timer(_debounce, () => unawaited(_runSearch(q)));
  }

  void setChip(SearchHubChip chip) {
    if (state.chip == chip) return;
    state = state.copyWith(chip: chip, searchError: false);
    final q = normalizeHubQuery(state.query);
    if (q.isEmpty) {
      state = state.copyWith(results: const [], isSearching: false);
      return;
    }
    state = state.copyWith(isSearching: true);
    _timer?.cancel();
    unawaited(_runSearch(q));
  }

  Future<void> _runSearch(String q) async {
    final gen = ++_searchGen;
    final chip = state.chip;
    try {
      final items = await ref
          .read(searchHubRepositoryProvider)
          .search(
            q: q,
            chip: chip,
            limit: chip == SearchHubChip.all ? _allLimit : _chipLimit,
          );
      if (!ref.mounted || gen != _searchGen) return;
      state = state.copyWith(
        results: items,
        isSearching: false,
        searchError: false,
      );
    } catch (_) {
      if (!ref.mounted || gen != _searchGen) return;
      state = state.copyWith(
        isSearching: false,
        searchError: true,
        results: const [],
      );
    }
  }
}

final searchHubProvider =
    NotifierProvider<SearchHubNotifier, SearchHubState>(SearchHubNotifier.new);
