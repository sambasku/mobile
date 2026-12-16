import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Back kanonik hub Diskusi (chat + ruang di [StatefulShellRoute]).
///
/// Branch 0 = Chat (default). Dari Ruang Diskusi (branch 1) → ke Chat dulu.
/// Dari Chat: `pop` bila ada stack; selain itu ke Home supaya system back aman.
void leaveDiscussionHub(
  BuildContext context,
  StatefulNavigationShell navigationShell,
) {
  if (navigationShell.currentIndex != 0) {
    navigationShell.goBranch(0);
    return;
  }
  if (discussionHubCanPop(context)) {
    context.pop();
    return;
  }
  context.go('/');
}

/// `canPop` aman untuk `build` / [PopScope] (tanpa throw di widget test).
///
/// Prioritas [ModalRoute.canPop]: reaktif (widget ikut rebuild saat stack
/// berubah) dan hanya menghitung route hub sendiri. `router.canPop()` bisa
/// basi / ikut true karena sheet atau halaman detail di atas hub, sehingga
/// [PopScope] salah (swipe-back mati atau back keluar app, #504).
bool discussionHubCanPop(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route != null) return route.canPop;
  final router = GoRouter.maybeOf(context);
  if (router != null) return router.canPop();
  return Navigator.maybeOf(context)?.canPop() ?? false;
}
