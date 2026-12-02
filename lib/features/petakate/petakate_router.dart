import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'domain/petakate_models.dart';
import 'presentation/pages/petakate_page.dart';

class PetakateRouter {
  PetakateRouter._();

  static const daily = RouteDefiner(
    path: '/entertainment/petakate',
    name: 'PetakateRouter.daily',
  );

  static const practice = RouteDefiner(
    path: '/entertainment/petakate/latihan',
    name: 'PetakateRouter.practice',
  );

  static List<GoRoute> get routes => [
        GoRoute(
          path: daily.path,
          name: daily.name,
          parentNavigatorKey: AppRouter.rootNavigatorKey,
          builder: (context, state) =>
              const PetakatePage(mode: PetakateMode.daily),
        ),
        GoRoute(
          path: practice.path,
          name: practice.name,
          parentNavigatorKey: AppRouter.rootNavigatorKey,
          builder: (context, state) =>
              const PetakatePage(mode: PetakateMode.practice),
        ),
      ];
}