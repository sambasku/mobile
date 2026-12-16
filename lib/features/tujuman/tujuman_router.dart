import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'domain/tujuman_models.dart';
import 'presentation/pages/tujuman_page.dart';
import 'presentation/pages/tujuman_share_detail_page.dart';

class TujumanRouter {
  TujumanRouter._();

  static const daily = RouteDefiner(
    path: '/entertainment/tujuman',
    name: 'TujumanRouter.daily',
  );

  static const practice = RouteDefiner(
    path: '/entertainment/tujuman/latihan',
    name: 'TujumanRouter.practice',
  );

  static const shareDetail = RouteDefiner(
    path: '/entertainment/tujuman/share/:id',
    name: 'TujumanRouter.shareDetail',
  );

  static String shareDetailPath(String id) =>
      shareDetail.path.replaceFirst(':id', Uri.encodeComponent(id));

  static List<GoRoute> get routes => [
        GoRoute(
          path: daily.path,
          name: daily.name,
          parentNavigatorKey: AppRouter.rootNavigatorKey,
          builder: (context, state) =>
              const TujumanPage(mode: TujumanMode.daily),
        ),
        GoRoute(
          path: practice.path,
          name: practice.name,
          parentNavigatorKey: AppRouter.rootNavigatorKey,
          builder: (context, state) =>
              const TujumanPage(mode: TujumanMode.practice),
        ),
        GoRoute(
          path: shareDetail.path,
          name: shareDetail.name,
          parentNavigatorKey: AppRouter.rootNavigatorKey,
          builder: (context, state) =>
              TujumanShareDetailPage(id: state.pathParameters['id']!),
        ),
        // Deep link lama Petakate → Tujuman.
        GoRoute(
          path: '/entertainment/petakate',
          redirect: (_, _) => daily.path,
        ),
        GoRoute(
          path: '/entertainment/petakate/latihan',
          redirect: (_, _) => practice.path,
        ),
      ];
}