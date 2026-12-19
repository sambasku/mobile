import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/statistics_api.dart';
import '../../domain/statistics_list_query.dart';

const statisticsPageSize = 20;

final statisticsApiProvider = Provider<StatisticsApi>((ref) {
  return StatisticsApi(ref.watch(dioProvider));
});

final statisticCategoryFacetsProvider =
    FutureProvider.autoDispose<List<StatisticCategoryFacet>>((ref) {
      return ref.read(statisticsApiProvider).listCategories();
    });

class StatisticsListState {
  const StatisticsListState({
    this.items = const [],
    this.nextCursor,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  final List<StatisticListItem> items;
  final String? nextCursor;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  bool get hasMore => nextCursor != null;

  StatisticsListState copyWith({
    List<StatisticListItem>? items,
    String? nextCursor,
    bool clearCursor = false,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return StatisticsListState(
      items: items ?? this.items,
      nextCursor: clearCursor ? null : (nextCursor ?? this.nextCursor),
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

final statisticsListProvider = AsyncNotifierProvider.autoDispose
    .family<StatisticsList, StatisticsListState, StatisticsListQuery>(
      StatisticsList.new,
    );

class StatisticsList extends AsyncNotifier<StatisticsListState> {
  StatisticsList(this.query);

  final StatisticsListQuery query;

  @override
  Future<StatisticsListState> build() async {
    final page = await ref.read(statisticsApiProvider).listPage(
          geoScope: query.geoScope,
          categorySlug: query.categorySlug,
          q: query.q.isEmpty ? null : query.q,
          limit: statisticsPageSize,
        );
    return StatisticsListState(items: page.items, nextCursor: page.nextCursor);
  }

  Future<void> reload() async {
    final next = await AsyncValue.guard(build);
    if (!ref.mounted) return;
    if (next.hasError && state.hasValue) return;
    state = next;
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;
    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );
    try {
      final page = await ref
          .read(statisticsApiProvider)
          .listPage(
            geoScope: query.geoScope,
            categorySlug: query.categorySlug,
            q: query.q.isEmpty ? null : query.q,
            before: current.nextCursor,
            limit: statisticsPageSize,
          );
      if (!ref.mounted) return;
      final seen = current.items.map((i) => i.slug).toSet();
      final fresh = page.items.where((i) => seen.add(i.slug)).toList();
      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...fresh],
          nextCursor: fresh.isEmpty ? null : page.nextCursor,
          clearCursor: fresh.isEmpty || page.nextCursor == null,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreFailed: true),
      );
    }
  }
}

/// Query filter GET detail (`?field=value`) per slug.
class StatisticDetailFiltersNotifier extends Notifier<Map<String, String>> {
  StatisticDetailFiltersNotifier(this.slug);

  final String slug;

  @override
  Map<String, String> build() => const {};

  void replace(Map<String, String> filters) {
    state = Map<String, String>.from(filters);
  }

  void clear() => state = const {};
}

final statisticDetailFiltersProvider = NotifierProvider.autoDispose
    .family<StatisticDetailFiltersNotifier, Map<String, String>, String>(
  StatisticDetailFiltersNotifier.new,
);

typedef StatisticDetailScope = ({String statSlug, String? regionSlug});

final statisticDetailProvider = FutureProvider.autoDispose
    .family<StatisticDetail, StatisticDetailScope>((ref, scope) {
      final filters = ref.watch(statisticDetailFiltersProvider(scope.statSlug));
      return ref.watch(statisticsApiProvider).getBySlug(
            scope.statSlug,
            regionSlug: scope.regionSlug,
            enumFilters: filters,
          );
    });