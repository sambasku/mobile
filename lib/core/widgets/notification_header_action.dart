import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/auth_router.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/notification/notification_router.dart';
import '../../features/notification/presentation/providers/notification_providers.dart';
import '../../l10n/app_localizations.dart';
import 'header_action_icon.dart';

/// Bottom sheet CTA login untuk buka notifikasi (tamu).
Future<void> showNotificationLoginSheet(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final goLogin = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      top: false,
      child: FTileGroup(
        children: [
          FTile(title: Text(l10n.notificationLoginRequired)),
          FTile(
            title: Text(l10n.authLoginAction),
            onPress: () => Navigator.pop(ctx, true),
          ),
          FTile(
            title: Text(l10n.authLater),
            onPress: () => Navigator.pop(ctx, false),
          ),
        ],
      ),
    ),
  );
  if (goLogin == true && context.mounted) {
    context.push(AuthRouter.login.path);
  }
}

/// Tombol lonceng di header tab: inbox (login) atau sheet CTA (tamu).
class NotificationHeaderAction extends ConsumerWidget {
  const NotificationHeaderAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;
    // Selalu watch: provider guest = 0. Hindari ganti pohon Icon↔Stack.
    final unread =
        ref.watch(unreadNotificationCountControllerProvider).value ?? 0;
    final showBadge = isAuth && unread > 0;

    return FHeaderAction(
      icon: SizedBox(
        width: kHeaderActionIconSize,
        height: kHeaderActionIconSize,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const Icon(FLucideIcons.bell, size: kHeaderActionIconSize),
            if (showBadge)
              Positioned(
                top: -1,
                right: -1,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: FTheme.of(context).colors.destructive,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
      semanticsLabel: l10n.profileNotifications,
      onPress: () {
        if (!isAuth) {
          showNotificationLoginSheet(context);
          return;
        }
        context.push(NotificationRouter.list.path);
      },
    );
  }
}
