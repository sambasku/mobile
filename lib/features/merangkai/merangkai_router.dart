import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'domain/merangkai_constants.dart';
import 'domain/merangkai_models.dart';
import 'presentation/pages/merangkai_daily_leaderboard_page.dart';
import 'presentation/pages/merangkai_mode_page.dart';
import 'presentation/pages/merangkai_play_page.dart';

class MerangkaiRouter {
  MerangkaiRouter._();

  static const hub = RouteDefiner(
    path: '/entertainment/merangkai',
    name: 'MerangkaiRouter.hub',
  );

  static const play = RouteDefiner(
    path: '/entertainment/merangkai/play',
    name: 'MerangkaiRouter.play',
  );

  static const dailyLeaderboard = RouteDefiner(
    path: '/entertainment/merangkai/leaderboard/daily',
    name: 'MerangkaiRouter.dailyLeaderboard',
  );

  static String playPath(MerangkaiPlayMode mode) =>
      '${play.path}?mode=${merangkaiModeWire(mode)}';

  static String dailyLeaderboardPath({String? date}) {
    if (date == null || date.isEmpty) return dailyLeaderboard.path;
    return '${dailyLeaderboard.path}?date=${Uri.encodeComponent(date)}';
  }

  static List<GoRoute> get routes => [
    GoRoute(
      path: hub.path,
      name: hub.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const MerangkaiModePage(),
    ),
    GoRoute(
      path: play.path,
      name: play.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      redirect: (context, state) {
        if (merangkaiDailyFeaturesEnabled) return null;
        final raw = state.uri.queryParameters['mode'];
        if (raw == 'challenge_daily') return hub.path;
        return null;
      },
      builder: (context, state) {
        final raw = state.uri.queryParameters['mode'];
        final mode = merangkaiModeFromWire(raw ?? 'free');
        return MerangkaiPlayPage(mode: mode);
      },
    ),
    GoRoute(
      path: dailyLeaderboard.path,
      name: dailyLeaderboard.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      redirect: (context, state) =>
          merangkaiDailyFeaturesEnabled ? null : hub.path,
      builder: (context, state) {
        final date = state.uri.queryParameters['date'];
        return MerangkaiDailyLeaderboardPage(date: date);
      },
    ),
  ];
}