import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/widgets/notification_header_action.dart' show UnreadBadge;
import '../../../../l10n/app_localizations.dart';
import '../../achievement_router.dart';
import '../providers/achievement_providers.dart';
import 'profile_achievement_tabs.dart';

/// Medal di kanan band cover profil - tap buka daftar lencana.
class ProfileAchievementHeroButton extends ConsumerWidget {
  const ProfileAchievementHeroButton({
    super.key,
    required this.username,
    required this.isOwnProfile,
    this.dense = false,
  });

  final String username;
  final bool isOwnProfile;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final async = isOwnProfile
        ? ref.watch(myAchievementsProvider())
        : ref.watch(userAchievementsProvider(username));

    final ownedCount = async.maybeWhen(
      data: (items) => items.where((e) => e.isBadge && e.isOwned).length,
      orElse: () => 0,
    );

    return Semantics(
      button: true,
      label: l10n.profileAchievementBadgesSection,
      child: GestureDetector(
        onTap: () {
          if (isOwnProfile) {
            context.push(AchievementRouter.list.path);
            return;
          }
          final items = async.asData?.value;
          if (items == null) return;
          showProfileAchievementListSheet(
            context,
            ref,
            username: username,
            items: items,
          );
        },
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: dense
              ? const EdgeInsets.fromLTRB(2, 2, 4, 2)
              : const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                FLucideIcons.medal,
                size: dense ? 18 : 22,
                color: theme.colors.primary,
              ),
              if (ownedCount > 0)
                Positioned(
                  top: -4,
                  right: -4,
                  child: UnreadBadge(count: ownedCount),
                ),
            ],
          ),
        ),
      ),
    );
  }
}