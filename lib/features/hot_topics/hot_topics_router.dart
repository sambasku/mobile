import 'package:go_router/go_router.dart';

import 'data/hot_topics_prefs.dart';
import 'presentation/pages/hot_topics_page.dart';

class HotTopicsRouter {
  HotTopicsRouter._();

  static const path = '/sorotan';

  static final List<GoRoute> routes = [
    GoRoute(
      path: path,
      name: 'HotTopicsRouter.list',
      builder: (context, state) {
        final tabParam = int.tryParse(state.uri.queryParameters['tab'] ?? '');
        final initialTab = tabParam ?? HotTopicsPrefs.lastTab;
        return HotTopicsPage(initialTab: initialTab);
      },
    ),
  ];
}