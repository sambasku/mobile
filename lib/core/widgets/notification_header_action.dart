import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/auth_router.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/notification/notification_router.dart';
import '../../features/notification/presentation/providers/notification_providers.dart';
import '../../l10n/app_localizations.dart';
import '../services/app_icon_badge.dart';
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

/// Buka inbox notifikasi; tamu dapat sheet CTA login.
void openNotificationsOrLogin(BuildContext context, {required bool isAuth}) {
  if (!isAuth) {
    showNotificationLoginSheet(context);
    return;
  }
  context.push(NotificationRouter.list.path);
}

/// Pill angka belum dibaca; di atas [kAppIconBadgeMax] tampil `99+` (#503).
class UnreadBadge extends StatelessWidget {
  const UnreadBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = FTheme.of(context).colors;
    final label = count > kAppIconBadgeMax ? '$kAppIconBadgeMax+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.destructive,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colors.destructiveForeground,
          fontSize: 10,
          height: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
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
              Positioned(top: -6, right: -8, child: UnreadBadge(count: unread)),
          ],
        ),
      ),
      semanticsLabel: showBadge
          ? l10n.notificationBellUnreadSemantics(unread)
          : l10n.profileNotifications,
      onPress: () => openNotificationsOrLogin(context, isAuth: isAuth),
    );
  }
}
