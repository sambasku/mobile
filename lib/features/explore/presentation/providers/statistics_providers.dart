import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/statistics_api.dart';

final statisticsApiProvider = Provider<StatisticsApi>((ref) {
  return StatisticsApi(ref.watch(dioProvider));
});

final enabledStatisticsProvider =
    FutureProvider.autoDispose<List<StatisticListItem>>((ref) {
      return ref.watch(statisticsApiProvider).listEnabled();
    });

final statisticDetailProvider = FutureProvider.autoDispose
    .family<StatisticDetail, String>((ref, slug) {
      return ref.watch(statisticsApiProvider).getBySlug(slug);
    });
