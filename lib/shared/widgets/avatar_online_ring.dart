import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../core/theme/f_colors_x.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/presence/presentation/online_presence_provider.dart';
import '../../l10n/app_localizations.dart';

/// Cincin hijau di tepi foto bila user lain sedang online (#442 profil publik).
class AvatarOnlineRing extends ConsumerWidget {
  const AvatarOnlineRing({
    super.key,
    required this.userId,
    required this.username,
    required this.child,
  });

  final String? userId;
  final String? username;
  final Widget child;

  static const onlineRingKey = Key('avatarOnlineRing');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = userId?.trim() ?? '';
    final handle = username?.trim() ?? '';
    if (id.isEmpty && handle.isEmpty) return child;

    final auth = ref.watch(authStatusProvider).value;
    final online = ref
        .watch(onlinePresenceProvider)
        .isOtherOnline(
          userId: id,
          username: handle,
          selfUserId: auth?.userId,
          selfUsername: auth?.username,
        );
    if (!online) return child;

    final theme = context.theme;
    return Semantics(
      label: AppLocalizations.of(context).presenceOnline,
      child: DecoratedBox(
        key: onlineRingKey,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: theme.colors.success, width: 2.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: child,
        ),
      ),
    );
  }
}