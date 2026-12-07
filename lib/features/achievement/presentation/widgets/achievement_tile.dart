import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/achievement.dart';
import 'achievement_reward_visual.dart';

/// Baris satu pencapaian (semua kategori) untuk sub-tab Pencapaian.
///
/// Locked + aset: teaser dengan overlay gembok; locked tanpa aset = siluet.
/// FTileMixin supaya bisa jadi anak FTileGroup.
///
/// [dense] = ringkasan profil: ikon lebih kecil, hanya judul (tanpa
/// subtitle) supaya baris tidak mepet.
class AchievementTile extends StatelessWidget with FTileMixin {
  const AchievementTile({
    super.key,
    required this.item,
    required this.onTap,
    this.dense = false,
  });

  final Achievement item;
  final VoidCallback onTap;

  /// true → ikon 28 + title saja (preview profil).
  final bool dense;

  bool get _lockedHasTeaser {
    final url = item.badgeUrl?.trim();
    return !item.isOwned && url != null && url.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final owned = item.isOwned;
    final thumbSize = dense ? 28.0 : 40.0;
    final iconScale = dense ? 0.5 : 0.45;

    final thumb = AchievementRewardVisual(
      item: item,
      size: thumbSize,
      iconScale: iconScale,
      resizeWidth: dense ? 64 : 128,
    );

    final Widget? subtitle;
    if (dense) {
      subtitle = null;
    } else {
      final String text;
      if (owned) {
        text = item.description;
      } else if (item.progress != null) {
        text = l10n.achievementProgress(
          item.progress!.current,
          item.progress!.target,
        );
      } else {
        text = l10n.achievementLocked;
      }
      subtitle = Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: owned
            ? null
            : theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
                fontStyle: FontStyle.italic,
              ),
      );
    }

    final Widget suffix;
    if (owned) {
      suffix = Icon(FLucideIcons.chevronRight, size: dense ? 14 : 16);
    } else if (_lockedHasTeaser) {
      suffix = Icon(FLucideIcons.chevronRight, size: dense ? 14 : 16);
    } else {
      suffix = Icon(FLucideIcons.lock, size: dense ? 14 : 16);
    }

    return FTile(
      prefix: thumb,
      title: Text(
        item.title,
        style: owned ? null : theme.typography.body.sm,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitle,
      suffix: suffix,
      onPress: onTap,
    );
  }
}

/// Gambar lencana besar untuk bottom sheet detail.
class AchievementBadgeArt extends StatelessWidget {
  const AchievementBadgeArt({
    super.key,
    required this.item,
    this.size = 72,
  });

  final Achievement item;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AchievementRewardVisual(
      item: item,
      size: size,
      iconScale: 0.45,
      resizeWidth: 256,
    );
  }
}