import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../core/i18n/app_l10n.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_cover_icon_metric.dart';
import '../../../../shared/widgets/profile_leveling_chip.dart';
import '../../domain/entities/public_profile.dart';
import '../../../achievement/presentation/widgets/profile_achievement_hero_button.dart';

/// Gelar level, XP, streak, dan lencana di kartu kaca dasar cover profil.
class ProfileCoverGlassBand extends StatelessWidget {
  const ProfileCoverGlassBand({
    super.key,
    required this.profile,
    required this.isOwnProfile,
  });

  final PublicProfile profile;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context) {
    final leveling = profile.leveling;
    if (leveling == null) return const SizedBox.shrink();

    final theme = context.theme;
    final l10n = appL10n(context);
    final levelTitle = ProfileLevelingChip.titleForCode(
      l10n,
      leveling.titleCode,
    );

    void openLevelingSheet() => showProfileLevelingSheet(
      context,
      leveling: leveling,
      username: profile.username,
    );

    return CoverGlassBand(
      dense: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: openLevelingSheet,
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProfileLevelStackBadge(level: leveling.level),
                const Gap(2),
                Text(
                  l10n.profileCoverLevelLabel,
                  style: theme.typography.body.xs2.copyWith(
                    color: theme.colors.foreground,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          const Gap(6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  levelTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs2.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
                const Gap(2),
                ProfileLevelingAppBar(
                  leveling: leveling,
                  username: profile.username,
                  expandProgress: true,
                  dense: true,
                  showCircleBadge: false,
                ),
              ],
            ),
          ),
          const Gap(4),
          ProfileCoverMetricPair(
            streak: ProfileCoverIconMetric(
              icon: FLucideIcons.flame,
              count: leveling.streakDays,
              iconColor: leveling.isStreakActive
                  ? theme.colors.destructive
                  : theme.colors.mutedForeground,
              semanticsLabel: l10n.profileCoverStreakSemantics(
                leveling.streakDays,
              ),
              onTap: openLevelingSheet,
            ),
            achievement: ProfileAchievementHeroButton(
              username: profile.username,
              isOwnProfile: isOwnProfile,
              dense: true,
              layout: ProfileAchievementLayout.stacked,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shimmer overlay cover - struktur sama [ProfileCoverGlassBand].
class ProfileCoverGlassBandSkeleton extends StatelessWidget {
  const ProfileCoverGlassBandSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);

    return CoverGlassBand(
      dense: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ProfileLevelStackBadge(level: 12),
              const Gap(2),
              Text(
                l10n.profileCoverLevelLabel,
                style: theme.typography.body.xs2.copyWith(
                  color: theme.colors.foreground,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
              ),
            ],
          ),
          const Gap(6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pencatat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs2.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
                const Gap(2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 5,
                    width: double.infinity,
                    child: ColoredBox(color: theme.colors.muted),
                  ),
                ),
              ],
            ),
          ),
          const Gap(4),
          ProfileCoverMetricPair(
            streak: ProfileCoverIconMetric(
              icon: FLucideIcons.flame,
              count: 0,
              iconColor: theme.colors.mutedForeground,
              semanticsLabel: l10n.profileCoverStreakSemantics(0),
            ),
            achievement: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(FLucideIcons.medal, size: 18, color: theme.colors.primary),
                const Gap(2),
                Text(
                  '0',
                  style: theme.typography.body.xs2.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
