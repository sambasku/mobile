import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/app_icon_badge.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import 'notification_providers.dart';

/// Mendengarkan unread inbox + auth; sinkron ke badge icon launcher.
final appIconBadgeSyncProvider = Provider<void>((ref) {
  ref.listen(unreadNotificationCountControllerProvider, (prev, next) {
    if (!next.hasValue) return;
    if (next.hasError && prev?.hasValue == true) return;
    unawaited(syncAppIconBadge(next.requireValue));
  });

  ref.listen(authStatusProvider, (prev, next) {
    final isAuth = next.value?.isAuth ?? false;
    if (!isAuth) {
      unawaited(syncAppIconBadge(0));
    }
  });
});