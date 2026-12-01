import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/datasources/app_engagement_admin_datasource.dart';
import '../../data/datasources/mobile_analytics_remote_datasource.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/entities/dashboard_stats.dart';
import '../../domain/entities/mobile_engagement_overview.dart';
import '../../domain/repositories/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepositoryImpl(ref.watch(dioProvider)),
);

final mobileAnalyticsDatasourceProvider = Provider<MobileAnalyticsRemoteDatasource>(
  (ref) => MobileAnalyticsRemoteDatasource(ref.watch(dioProvider)),
);

final mobileEngagementProvider =
    FutureProvider.autoDispose<MobileEngagementOverview>((ref) async {
  return ref.watch(mobileAnalyticsDatasourceProvider).fetchOverview();
});

final appEngagementAdminDatasourceProvider = Provider<AppEngagementAdminDatasource>(
  (ref) => AppEngagementAdminDatasource(ref.watch(dioProvider)),
);

final appEngagementTopUsersProvider =
    FutureProvider.autoDispose<List<AppEngagementTopUserRow>>((ref) async {
  return ref.watch(appEngagementAdminDatasourceProvider).fetchTopUsers();
});

final dashboardStatsProvider =
    FutureProvider.autoDispose<DashboardStats>((ref) async {
  return ref.watch(dashboardRepositoryProvider).getStats();
});

final analyticsActivityFeedProvider =
    FutureProvider.autoDispose<List<AnalyticsActivityItem>>((ref) async {
  // Tetap hidup di halaman Analitik saat scroll / rebuild.
  ref.keepAlive();
  return ref.watch(dashboardRepositoryProvider).latestActivity();
});

Future<void> refreshAdminAnalytics(WidgetRef ref) async {
  ref.invalidate(dashboardStatsProvider);
  ref.invalidate(analyticsActivityFeedProvider);
  ref.invalidate(mobileEngagementProvider);
  ref.invalidate(appEngagementTopUsersProvider);
  await Future.wait([
    ref.read(dashboardStatsProvider.future),
    ref.read(analyticsActivityFeedProvider.future),
    ref.read(mobileEngagementProvider.future),
    ref.read(appEngagementTopUsersProvider.future),
  ]);
}
