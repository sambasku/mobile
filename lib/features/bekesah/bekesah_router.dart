import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/bekesah_compose_page.dart';
import 'presentation/pages/bekesah_detail_page.dart';
import 'presentation/pages/bekesah_feed_page.dart';

class BekesahRouter {
  BekesahRouter._();

  static const feed = RouteDefiner(
    path: '/bekesah',
    name: 'BekesahRouter.feed',
  );

  static const compose = RouteDefiner(
    path: '/bekesah/compose',
    name: 'BekesahRouter.compose',
  );

  static const detail = RouteDefiner(
    path: '/bekesah/:id',
    name: 'BekesahRouter.detail',
  );

  static String detailPath(String id) => '/bekesah/${Uri.encodeComponent(id)}';

  /// Compose didaftar sebelum `/:id` supaya tidak tertelan sebagai id.
  static final List<GoRoute> routes = [
    GoRoute(
      path: feed.path,
      name: feed.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const BekesahFeedPage(),
    ),
    GoRoute(
      path: compose.path,
      name: compose.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const BekesahComposePage(),
    ),
    GoRoute(
      path: detail.path,
      name: detail.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      redirect: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        if (id == 'compose') return compose.path;
        return null;
      },
      builder: (context, state) =>
          BekesahDetailPage(id: state.pathParameters['id'] ?? ''),
    ),
  ];
}
