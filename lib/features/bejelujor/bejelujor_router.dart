import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/bejelujor_hub_page.dart';
import 'presentation/pages/bejelujor_tree_page.dart';

class BejelujorRouter {
  BejelujorRouter._();

  static const hub = RouteDefiner(
    path: '/bejelujor',
    name: 'BejelujorRouter.hub',
  );

  static const tree = RouteDefiner(
    path: '/bejelujor/:treeId',
    name: 'BejelujorRouter.tree',
  );

  static String treePath(String treeId) => '/bejelujor/$treeId';

  static final List<GoRoute> routes = [
    GoRoute(
      path: hub.path,
      name: hub.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const BejelujorHubPage(),
    ),
    GoRoute(
      path: tree.path,
      name: tree.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final treeId = state.pathParameters['treeId']!;
        return BejelujorTreePage(treeId: treeId);
      },
    ),
  ];
}
