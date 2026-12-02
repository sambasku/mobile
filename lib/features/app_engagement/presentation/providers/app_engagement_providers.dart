import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../../../core/services/app_engagement_coordinator.dart';
import '../../data/datasources/app_engagement_remote_datasource.dart';

final appEngagementRemoteDatasourceProvider = Provider<AppEngagementRemoteDatasource>(
  (ref) => AppEngagementRemoteDatasource(ref.watch(dioProvider)),
);

final appEngagementCoordinatorProvider = Provider<AppEngagementCoordinator>((ref) {
  final coordinator = AppEngagementCoordinator(
    datasource: ref.watch(appEngagementRemoteDatasourceProvider),
  );
  coordinator.attach();
  ref.onDispose(coordinator.detach);
  return coordinator;
});