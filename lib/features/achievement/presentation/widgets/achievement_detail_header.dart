import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/achievement.dart';
import 'achievement_reward_visual.dart';

/// Baris compact: lencana + judul sejajar, chevron di ujung.
class AchievementDetailHeader extends StatelessWidget {
  const AchievementDetailHeader({super.key, required this.item});

  final Achievement item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      children: [
        AchievementRewardVisual(
          item: item,
          size: 40,
          iconScale: 0.45,
          resizeWidth: 128,
        ),
        const Gap(12),
        Expanded(
          child: Text(
            item.title,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const Gap(8),
        Icon(
          FLucideIcons.chevronRight,
          size: 16,
          color: theme.colors.mutedForeground,
        ),
      ],
    );
  }
}