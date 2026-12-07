import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/achievement.dart';
import 'achievement_reward_visual.dart';

/// Strip lencana profil. [FTile.raw] wajib: [ListView] di [FTile.title] tidak
/// pernah di-render (dok Forui overflow). Tap tile → daftar di bottom sheet.
class ProfileAchievementBadgeStrip extends StatelessWidget {
  const ProfileAchievementBadgeStrip({
    super.key,
    required this.badges,
    required this.onOpenAll,
  });

  final List<Achievement> badges;
  final VoidCallback onOpenAll;

  static const double cellExtent = 44;
  static const double iconSize = 32;
  static const double gap = 6;

  /// Berapa ikon yang muat di [maxIconWidth] (tanpa chevron).
  static int visibleIconCount(double maxIconWidth, int total) {
    if (total <= 0 || maxIconWidth <= 0) return 0;
    var count = 0;
    var used = 0.0;
    while (count < total) {
      final nextUsed = count == 0 ? cellExtent : used + gap + cellExtent;
      if (nextUsed > maxIconWidth + 0.5) break;
      used = nextUsed;
      count++;
    }
    return count;
  }

  static const double _suffixGap = 4;
  static const double _chevronSize = 18;

  (int visible, bool overflows) _resolveLayout(double maxWidth) {
    if (badges.isEmpty) return (0, false);
    if (visibleIconCount(maxWidth, badges.length) >= badges.length) {
      return (badges.length, false);
    }
    final iconMaxW = maxWidth - _suffixGap - _chevronSize;
    final visible = visibleIconCount(iconMaxW, badges.length).clamp(
      1,
      badges.length,
    );
    return (visible, visible < badges.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.achievementSeeAll,
      child: GestureDetector(
        onTap: onOpenAll,
        behavior: HitTestBehavior.opaque,
        child: FTileGroup(
          children: [
            FTile.raw(
              child: SizedBox(
                width: double.infinity,
                child: IgnorePointer(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final (visible, overflows) =
                          _resolveLayout(constraints.maxWidth);
                      final shown =
                          overflows ? badges.take(visible).toList() : badges;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ClipRect(
                              child: _BadgeIconRow(
                                badges: shown,
                                cellExtent: cellExtent,
                                iconSize: iconSize,
                                gap: gap,
                              ),
                            ),
                          ),
                          if (overflows) ...[
                            const SizedBox(width: _suffixGap),
                            Icon(
                              FLucideIcons.chevronRight,
                              size: _chevronSize,
                              color: theme.colors.mutedForeground,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeIconRow extends StatelessWidget {
  const _BadgeIconRow({
    required this.badges,
    required this.cellExtent,
    required this.iconSize,
    required this.gap,
  });

  final List<Achievement> badges;
  final double cellExtent;
  final double iconSize;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cellExtent,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < badges.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            _BadgeCell(
              item: badges[i],
              cellExtent: cellExtent,
              iconSize: iconSize,
            ),
          ],
        ],
      ),
    );
  }
}

class _BadgeCell extends StatelessWidget {
  const _BadgeCell({
    required this.item,
    required this.cellExtent,
    required this.iconSize,
  });

  final Achievement item;
  final double cellExtent;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cellExtent,
      height: cellExtent,
      child: Center(
        child: AchievementRewardVisual(
          item: item,
          size: iconSize,
          iconScale: 0.45,
          resizeWidth: 96,
        ),
      ),
    );
  }
}

/// Placeholder strip lencana. Bungkus dengan [Skeletonizer] di parent.
class ProfileAchievementStripSkeleton extends StatelessWidget {
  const ProfileAchievementStripSkeleton({super.key, this.showTitle = true});

  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTitle) ...[
          Bone.text(
            words: 1,
            style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w700),
          ),
          const Gap(8),
        ],
        FTileGroup(
          children: [
            FTile.raw(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: ClipRect(
                      child: SizedBox(
                        height: ProfileAchievementBadgeStrip.cellExtent,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: ProfileAchievementBadgeStrip.cellExtent,
                              height: ProfileAchievementBadgeStrip.cellExtent,
                              child: Center(
                                child: Bone.circle(
                                  size: ProfileAchievementBadgeStrip.iconSize,
                                ),
                              ),
                            ),
                            const Gap(ProfileAchievementBadgeStrip.gap),
                            SizedBox(
                              width: ProfileAchievementBadgeStrip.cellExtent,
                              height: ProfileAchievementBadgeStrip.cellExtent,
                              child: Center(
                                child: Bone.circle(
                                  size: ProfileAchievementBadgeStrip.iconSize,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: ProfileAchievementBadgeStrip.gap),
                  const Bone.square(size: 18),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}