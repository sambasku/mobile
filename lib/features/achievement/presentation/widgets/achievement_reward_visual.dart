import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../../../shared/utils/profile_border_asset.dart';
import '../../domain/entities/achievement.dart';

/// Thumbnail / art pencapaian: owned penuh; locked + URL teaser + overlay;
/// locked tanpa URL fallback ikon.
class AchievementRewardVisual extends StatelessWidget {
  const AchievementRewardVisual({
    super.key,
    required this.item,
    required this.size,
    this.iconScale = 0.45,
    this.resizeWidth = 128,
    this.shape = BoxShape.circle,
    this.borderRadius,
  });

  final Achievement item;
  final double size;
  final double iconScale;
  final int resizeWidth;
  final BoxShape shape;
  final BorderRadius? borderRadius;

  static const Color _lockedOverlay = Color(0xB3000000);

  bool get _hasAsset {
    final url = item.badgeUrl?.trim();
    return url != null && url.isNotEmpty;
  }

  bool get _lockedTeaser => !item.isOwned && _hasAsset;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final iconSize = size * iconScale;

    Widget fallback() => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colors.muted,
        shape: shape,
        borderRadius: shape == BoxShape.circle ? null : borderRadius,
      ),
      child: Icon(
        item.isSticker ? FLucideIcons.stickyNote : FLucideIcons.award,
        size: iconSize,
        color: theme.colors.mutedForeground,
      ),
    );

    if (!_hasAsset) {
      return fallback();
    }

    final asset = ProfileBorderAssetLayer(
      url: item.badgeUrl!,
      assetKind: profileBorderAssetKindFromWire(item.badgeAssetKind),
      resizeWidth: resizeWidth,
      fallback: fallback(),
    );

    final clipRadius = shape == BoxShape.circle
        ? BorderRadius.circular(size / 2)
        : (borderRadius ?? BorderRadius.zero);

    final clipped = ClipRRect(
      borderRadius: clipRadius,
      child: SizedBox(width: size, height: size, child: asset),
    );

    if (!_lockedTeaser) {
      return clipped;
    }

    final inset = (size * 0.1).clamp(3.0, 8.0);
    final overlayExtent = size - 2 * inset;
    final overlayRadius = shape == BoxShape.circle
        ? BorderRadius.circular(overlayExtent / 2)
        : (borderRadius ?? BorderRadius.circular(overlayExtent * 0.15));
    final lockSize = (size * 0.32).clamp(12.0, 22.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          clipped,
          SizedBox(
            width: overlayExtent,
            height: overlayExtent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _lockedOverlay,
                borderRadius: overlayRadius,
              ),
              child: Center(
                child: Icon(
                  FLucideIcons.lock,
                  size: lockSize,
                  color: const Color(0xFFFFFFFF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}