import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/search_hub_page.dart';

class SearchHubRouter {
  SearchHubRouter._();

  static const hub = RouteDefiner(
    path: '/search',
    name: 'SearchHubRouter.hub',
  );

  static final List<GoRoute> routes = [
    GoRoute(
      path: hub.path,
      name: hub.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const SearchHubPage(),
    ),
  ];
}
