import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_leveling_chip.dart';
import '../../domain/entities/public_profile.dart';
import '../../../achievement/presentation/widgets/profile_achievement_hero_button.dart';

/// Gelar level, XP, dan medal di kartu kaca dasar cover profil publik.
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
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final levelTitle = leveling == null
        ? null
        : ProfileLevelingChip.titleForCode(l10n, leveling.titleCode);

    return CoverGlassBand(
      dense: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leveling != null) ...[
            GestureDetector(
              onTap: () => showProfileLevelingSheet(
                context,
                leveling: leveling,
                username: profile.username,
              ),
              behavior: HitTestBehavior.opaque,
              child: ProfileLevelStackBadge(level: leveling.level),
            ),
            const Gap(6),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (levelTitle != null) ...[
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
                ],
                if (leveling != null)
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
          ProfileAchievementHeroButton(
            username: profile.username,
            isOwnProfile: isOwnProfile,
            dense: true,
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

    return CoverGlassBand(
      dense: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const ProfileLevelStackBadge(level: 12),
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
                    height: 3,
                    width: double.infinity,
                    child: ColoredBox(color: theme.colors.muted),
                  ),
                ),
              ],
            ),
          ),
          const Gap(4),
          Icon(
            FLucideIcons.medal,
            size: 18,
            color: theme.colors.primary,
          ),
        ],
      ),
    );
  }
}