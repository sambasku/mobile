import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/bejelujor_fan_chart_page.dart';
import 'presentation/pages/bejelujor_gallery_page.dart';
import 'presentation/pages/bejelujor_hub_page.dart';
import 'presentation/pages/bejelujor_invite_accept_page.dart';
import 'presentation/pages/bejelujor_members_page.dart';
import 'presentation/pages/bejelujor_pending_invites_page.dart';
import 'presentation/pages/bejelujor_tree_page.dart';

class BejelujorRouter {
  BejelujorRouter._();

  static const hub = RouteDefiner(
    path: '/bejelujor',
    name: 'BejelujorRouter.hub',
  );

  static const pendingInvites = RouteDefiner(
    path: '/bejelujor/invites',
    name: 'BejelujorRouter.pendingInvites',
  );

  static const tree = RouteDefiner(
    path: '/bejelujor/:treeId',
    name: 'BejelujorRouter.tree',
  );

  static const gallery = RouteDefiner(
    path: '/bejelujor/:treeId/gallery',
    name: 'BejelujorRouter.gallery',
  );

  static const fan = RouteDefiner(
    path: '/bejelujor/:treeId/fan/:personId',
    name: 'BejelujorRouter.fan',
  );

  static const members = RouteDefiner(
    path: '/bejelujor/:treeId/members',
    name: 'BejelujorRouter.members',
  );

  static const invite = RouteDefiner(
    path: '/bejelujor/invite/:token',
    name: 'BejelujorRouter.invite',
  );

  static String treePath(String treeId) => '/bejelujor/$treeId';

  static String galleryPath(String treeId) => '/bejelujor/$treeId/gallery';

  static String fanPath(String treeId, String personId) =>
      '/bejelujor/$treeId/fan/$personId';

  static String membersPath(String treeId) => '/bejelujor/$treeId/members';

  static String invitePath(String token) => '/bejelujor/invite/$token';

  static final List<GoRoute> routes = [
    GoRoute(
      path: hub.path,
      name: hub.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const BejelujorHubPage(),
    ),
    GoRoute(
      path: pendingInvites.path,
      name: pendingInvites.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const BejelujorPendingInvitesPage(),
    ),
    GoRoute(
      path: invite.path,
      name: invite.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final token = state.pathParameters['token']!;
        return BejelujorInviteAcceptPage(token: token);
      },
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
    GoRoute(
      path: gallery.path,
      name: gallery.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final treeId = state.pathParameters['treeId']!;
        return BejelujorGalleryPage(treeId: treeId);
      },
    ),
    GoRoute(
      path: members.path,
      name: members.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final treeId = state.pathParameters['treeId']!;
        return BejelujorMembersPage(treeId: treeId);
      },
    ),
    GoRoute(
      path: fan.path,
      name: fan.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final treeId = state.pathParameters['treeId']!;
        final personId = state.pathParameters['personId']!;
        return BejelujorFanChartPage(
          treeId: treeId,
          focalPersonId: personId,
        );
      },
    ),
  ];
}
