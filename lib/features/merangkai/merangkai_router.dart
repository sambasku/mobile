import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'domain/merangkai_models.dart';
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

  static String playPath(MerangkaiPlayMode mode) =>
      '${play.path}?mode=${mode == MerangkaiPlayMode.challenge ? 'challenge' : 'free'}';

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
      builder: (context, state) {
        final raw = state.uri.queryParameters['mode'];
        final mode = raw == 'challenge'
            ? MerangkaiPlayMode.challenge
            : MerangkaiPlayMode.free;
        return MerangkaiPlayPage(mode: mode);
      },
    ),
  ];
}