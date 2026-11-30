import 'package:go_router/go_router.dart';

import '../../core/router/route_definer.dart';
import 'domain/oss_license.dart';
import 'presentation/pages/about_page.dart';
import 'presentation/pages/oss_licenses_page.dart';
import 'presentation/pages/sponsorship_form_page.dart';
import 'presentation/pages/team_contribute_page.dart';

class AboutRouter {
  AboutRouter._();

  static const about = RouteDefiner(path: '/about', name: 'AboutRouter.about');

  static const sponsorshipTeam = RouteDefiner(
    path: '/about/sponsorship',
    name: 'AboutRouter.sponsorshipTeam',
  );

  static const sponsorshipForm = RouteDefiner(
    path: SponsorshipFormPage.path,
    name: 'AboutRouter.sponsorshipForm',
  );

  static const teamContribute = RouteDefiner(
    path: TeamContributePage.path,
    name: 'AboutRouter.teamContribute',
  );

  static const ossLicenses = RouteDefiner(
    path: OssLicensesPage.path,
    name: 'AboutRouter.ossLicenses',
  );

  static const ossLicenseDetail = RouteDefiner(
    path: OssLicenseDetailPage.path,
    name: 'AboutRouter.ossLicenseDetail',
  );

  static final List<GoRoute> routes = [
    GoRoute(
      path: about.path,
      name: about.name,
      builder: (context, state) => const AboutPage(),
    ),
    // detail WAJIB sebelum `/about/licenses` supaya path tidak tertelan induk.
    GoRoute(
      path: ossLicenseDetail.path,
      name: ossLicenseDetail.name,
      builder: (context, state) {
        final extra = state.extra;
        final fromExtra = extra is OssLicense ? extra : null;
        final name = state.uri.queryParameters['name']?.trim();
        return OssLicenseDetailPage(
          license: fromExtra ??
              (name != null && name.isNotEmpty
                  ? OssLicense(name: name, text: '')
                  : null),
        );
      },
    ),
    GoRoute(
      path: ossLicenses.path,
      name: ossLicenses.name,
      builder: (context, state) => const OssLicensesPage(),
    ),
    // Form sebelum sponsorship induk supaya path tidak tertelan.
    GoRoute(
      path: sponsorshipForm.path,
      name: sponsorshipForm.name,
      builder: (context, state) => const SponsorshipFormPage(),
    ),
    GoRoute(
      path: sponsorshipTeam.path,
      name: sponsorshipTeam.name,
      builder: (context, state) {
        final tab = state.uri.queryParameters['tab'];
        return SponsorshipTeamPage(showTeam: tab == 'team');
      },
    ),
    GoRoute(
      path: teamContribute.path,
      name: teamContribute.name,
      builder: (context, state) => const TeamContributePage(),
    ),
  ];
}
