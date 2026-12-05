import 'package:go_router/go_router.dart';

import '../../core/router/route_definer.dart';
import 'presentation/pages/tutur_adat_contribution_page.dart';
import 'presentation/pages/tutur_adat_detail_page.dart';
import 'presentation/pages/tutur_adat_list_page.dart';
import 'presentation/pages/tutur_adat_my_contributions_page.dart';

class TuturAdatRouter {
  TuturAdatRouter._();

  static const list = RouteDefiner(
    path: '/tutur-adat',
    name: 'TuturAdatRouter.list',
  );

  static const detail = RouteDefiner(
    path: '/tutur-adat/:slug',
    name: 'TuturAdatRouter.detail',
  );

  static const contribute = RouteDefiner(
    path: '/tutur-adat/usulan',
    name: 'TuturAdatRouter.contribute',
  );

  static const myContributions = RouteDefiner(
    path: '/tutur-adat/usulan/saya',
    name: 'TuturAdatRouter.myContributions',
  );

  static String detailPath(String slug) =>
      detail.path.replaceFirst(':slug', Uri.encodeComponent(slug));

  static String contributeEditPath(String slug) =>
      '${contribute.path}?${Uri(queryParameters: {'entry_slug': slug}).query}';

  /// Literal (`usulan/saya`, `usulan`) WAJIB sebelum `/:slug`.
  static final List<GoRoute> routes = [
    GoRoute(
      path: list.path,
      name: list.name,
      builder: (context, state) {
        final categoryId = state.uri.queryParameters['category'];
        return TuturAdatListPage(initialCategoryId: categoryId);
      },
    ),
    GoRoute(
      path: myContributions.path,
      name: myContributions.name,
      builder: (context, state) => const TuturAdatMyContributionsPage(),
    ),
    GoRoute(
      path: contribute.path,
      name: contribute.name,
      builder: (context, state) {
        final entrySlug = state.uri.queryParameters['entry_slug'];
        final contributionId = state.uri.queryParameters['contribution_id'];
        return TuturAdatContributionPage(
          entrySlug: entrySlug,
          contributionId: contributionId,
        );
      },
    ),
    GoRoute(
      path: detail.path,
      name: detail.name,
      builder: (context, state) {
        final slug = state.pathParameters['slug'] ?? '';
        return TuturAdatDetailPage(slug: slug);
      },
    ),
  ];
}
