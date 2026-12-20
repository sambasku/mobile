import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/widgets/notification_header_action.dart' show UnreadBadge;
import '../../../../l10n/app_localizations.dart';
import '../../achievement_router.dart';
import '../providers/achievement_providers.dart';
import 'profile_achievement_tabs.dart';

/// Tata letak angka lencana di band cover.
enum ProfileAchievementLayout { overlay, stacked }

/// Medal di kanan band cover profil - tap buka daftar lencana.
class ProfileAchievementHeroButton extends ConsumerWidget {
  const ProfileAchievementHeroButton({
    super.key,
    required this.username,
    required this.isOwnProfile,
    this.dense = false,
    this.layout = ProfileAchievementLayout.overlay,
  });

  final String username;
  final bool isOwnProfile;
  final bool dense;

  /// [stacked]: ikon + angka di bawah (band cover). [overlay]: badge pojok.
  final ProfileAchievementLayout layout;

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
        child: layout == ProfileAchievementLayout.stacked
            ? _StackedAchievementMetric(
                ownedCount: ownedCount,
                dense: dense,
                iconColor: theme.colors.primary,
              )
            : Padding(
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

class _StackedAchievementMetric extends StatelessWidget {
  const _StackedAchievementMetric({
    required this.ownedCount,
    required this.dense,
    required this.iconColor,
  });

  final int ownedCount;
  final bool dense;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final label = ownedCount > 99 ? '99+' : '$ownedCount';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            FLucideIcons.medal,
            size: dense ? 18 : 22,
            color: iconColor,
          ),
          const Gap(2),
          Text(
            label,
            style: theme.typography.body.xs2.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}