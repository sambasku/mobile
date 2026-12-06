import 'package:go_router/go_router.dart';

import '../../core/router/route_definer.dart';
import 'presentation/pages/phrase_contribute_page.dart';
import 'presentation/pages/phrase_type_list_page.dart';
import 'presentation/pages/tutur_adat_contribution_page.dart';
import 'presentation/pages/tutur_adat_detail_page.dart';
import 'presentation/pages/tutur_adat_list_page.dart';
import 'presentation/pages/tutur_adat_my_contributions_page.dart';

class TuturAdatRouter {
  TuturAdatRouter._();

  static const phrasePeribahasa = 'peribahasa';
  static const phraseIdiom = 'idiom';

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

  static const phraseType = RouteDefiner(
    path: '/tutur-adat/jenis/:type',
    name: 'TuturAdatRouter.phraseType',
  );

  static const phraseContribute = RouteDefiner(
    path: '/tutur-adat/jenis/:type/usul',
    name: 'TuturAdatRouter.phraseContribute',
  );

  static String detailPath(String slug) =>
      detail.path.replaceFirst(':slug', Uri.encodeComponent(slug));

  static String contributeEditPath(String slug) =>
      '${contribute.path}?${Uri(queryParameters: {'entry_slug': slug}).query}';

  static String phraseTypePath(String type) =>
      phraseType.path.replaceFirst(':type', Uri.encodeComponent(type));

  static String phraseContributePath(String type) => phraseContribute.path
      .replaceFirst(':type', Uri.encodeComponent(type));

  static bool isPhraseType(String type) =>
      type == phrasePeribahasa || type == phraseIdiom;

  /// Literal (`usulan/saya`, `usulan`, `jenis/...`) WAJIB sebelum `/:slug`.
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
      path: phraseContribute.path,
      name: phraseContribute.name,
      builder: (context, state) {
        final type = state.pathParameters['type'] ?? phrasePeribahasa;
        final wordType = isPhraseType(type) ? type : phrasePeribahasa;
        return PhraseContributePage(wordType: wordType);
      },
    ),
    GoRoute(
      path: phraseType.path,
      name: phraseType.name,
      builder: (context, state) {
        final type = state.pathParameters['type'] ?? phrasePeribahasa;
        final wordType = isPhraseType(type) ? type : phrasePeribahasa;
        return PhraseTypeListPage(wordType: wordType);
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
