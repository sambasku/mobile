import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/create_jinye_page.dart';
import 'presentation/pages/jinye_archived_page.dart';
import 'presentation/pages/jinye_circle_viewer_page.dart';
import 'presentation/pages/jinye_detail_page.dart';
import 'presentation/pages/jinye_translation_review_page.dart';

class JinyeRouter {
  JinyeRouter._();

  static const create = RouteDefiner(
    path: '/jinye/create',
    name: 'JinyeRouter.create',
  );

  static const archived = RouteDefiner(
    path: '/jinye/archived',
    name: 'JinyeRouter.archived',
  );

  static const translationReview = RouteDefiner(
    path: '/jinye/translations',
    name: 'JinyeRouter.translationReview',
  );

  static const detail = RouteDefiner(
    path: '/jinye/:id',
    name: 'JinyeRouter.detail',
  );

  static const circlesViewer = RouteDefiner(
    path: '/jinye/circles/viewer',
    name: 'JinyeRouter.circlesViewer',
  );

  static String detailPath(String id) => '/jinye/$id';

  static final List<GoRoute> routes = [
    GoRoute(
      path: create.path,
      name: create.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const CreateJinyePage(),
    ),
    GoRoute(
      path: circlesViewer.path,
      name: circlesViewer.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => JinyeCircleViewerPage(
        args: state.extra is JinyeCircleViewerArgs
            ? state.extra! as JinyeCircleViewerArgs
            : const JinyeCircleViewerArgs(entries: [], initialIndex: 0),
      ),
    ),
    GoRoute(
      path: archived.path,
      name: archived.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const JinyeArchivedPage(),
    ),
    // Harus sebelum /jinye/:id supaya tidak tertelan param id.
    GoRoute(
      path: translationReview.path,
      name: translationReview.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const JinyeTranslationReviewPage(),
    ),
    GoRoute(
      path: detail.path,
      name: detail.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => JinyeDetailPage(
        id: state.pathParameters['id'] ?? '',
      ),
    ),
  ];
}
