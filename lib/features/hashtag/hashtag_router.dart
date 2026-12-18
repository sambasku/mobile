import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/hashtag_timeline_page.dart';

class HashtagRouter {
  HashtagRouter._();

  /// Static `/trending` (Task 14 hub) harus didaftarkan sebelum path ini.
  static const timeline = RouteDefiner(
    path: '/hashtags/:tag',
    name: 'HashtagRouter.timeline',
  );

  static String timelinePath(String tag) {
    final t = tag.trim().toLowerCase();
    return '/hashtags/${Uri.encodeComponent(t)}';
  }

  static final List<GoRoute> routes = [
    GoRoute(
      path: timeline.path,
      name: timeline.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => HashtagTimelinePage(
        tag: state.pathParameters['tag'] ?? '',
      ),
    ),
  ];
}
