import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Keluar dari layar tinjau: pop jika ada history, else ke Profil.
///
/// Dipakai app bar dan [PopScope] supaya system back tidak menutup app
/// saat stack kosong (mis. setelah deep link atau `go` sebelumnya).
void leaveReview(BuildContext context) {
  if (reviewCanPop(context)) {
    context.pop();
  } else {
    context.go('/profile');
  }
}

/// `canPop` aman untuk `build` / [PopScope] (tanpa throw di widget test).
///
/// Prioritas [ModalRoute.canPop]: reaktif dan hanya route layar ini.
/// `canPop: false` permanen mematikan swipe-back iOS.
bool reviewCanPop(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route != null) return route.canPop;
  final router = GoRouter.maybeOf(context);
  if (router != null) return router.canPop();
  return Navigator.maybeOf(context)?.canPop() ?? false;
}

/// Saat [PopScope.canPop] false, iOS tidak punya swipe-back bawaan.
/// Overlay tepi kiri memanggil [onBack] yang sama dengan header.
Widget reviewIosEdgeBackIfNeeded({
  required bool canPop,
  required VoidCallback onBack,
  required Widget child,
}) {
  if (canPop || defaultTargetPlatform != TargetPlatform.iOS) return child;
  return Stack(
    children: [
      child,
      PositionedDirectional(
        start: 0,
        top: 0,
        bottom: 0,
        width: 20,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragEnd: (d) {
            if ((d.primaryVelocity ?? 0) > 200) onBack();
          },
        ),
      ),
    ],
  );
}
