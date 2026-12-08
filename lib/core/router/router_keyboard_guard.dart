import 'dart:async';

import 'package:go_router/go_router.dart';

import '../../shared/splash/splash_router.dart';
import '../../shared/widgets/dismiss_keyboard_on_tap.dart';

/// Sembunyikan IME saat navigasi ke splash atau tab beranda.
void attachRouterKeyboardGuard(GoRouter router) {
  router.routerDelegate.addListener(() {
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (_pathsHideKeyboard.contains(path)) {
      unawaited(hideSoftKeyboard());
    }
  });
}

final _pathsHideKeyboard = <String>{
  SplashRouter.splash.path,
  '/',
};