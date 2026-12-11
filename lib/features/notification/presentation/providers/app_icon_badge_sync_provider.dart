import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/app_icon_badge.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import 'notification_providers.dart';

void _syncUnreadToLauncherIcon(AsyncValue<int> unread) {
  if (!unread.hasValue || unread.hasError) return;
  unawaited(syncAppIconBadge(unread.requireValue));
}

/// Mendengarkan unread inbox + auth; sinkron ke badge icon launcher.
final appIconBadgeSyncProvider = Provider<void>((ref) {
  ref.listen(
    unreadNotificationCountControllerProvider,
    (prev, next) {
      if (next.hasError && prev?.hasValue == true) return;
      _syncUnreadToLauncherIcon(next);
    },
    fireImmediately: true,
  );

  ref.listen(authStatusProvider, (prev, next) {
    final isAuth = next.value?.isAuth ?? false;
    if (!isAuth) {
      unawaited(syncAppIconBadge(0));
    }
  });

  final lifecycle = AppLifecycleListener(
    onResume: () {
      final isAuth = ref.read(authStatusProvider).value?.isAuth ?? false;
      if (!isAuth) return;
      _syncUnreadToLauncherIcon(ref.read(unreadNotificationCountControllerProvider));
    },
  );
  ref.onDispose(lifecycle.dispose);
});