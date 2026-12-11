import 'package:forui/forui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/utils/profile_border_asset.dart';
import '../../../../shared/widgets/avatar_border_overlay.dart';
import 'achievement_share_brand.dart';
import 'achievement_share_card_data.dart';
import 'achievement_share_palette.dart';

/// Kartu share pencapaian 540x540 (capture @2x = 1080 PNG).
class AchievementShareCardCanvas extends StatelessWidget {
  const AchievementShareCardCanvas({
    super.key,
    required this.data,
    required this.categoryLabel,
    required this.palette,
  });

  final AchievementShareCardData data;
  final String categoryLabel;
  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AchievementShareBrand.logicalSize,
      height: AchievementShareBrand.logicalSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.gradientColors,
          ),
          border: Border.all(color: palette.assetFrameBorder, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AchievementShareBrand.navy,
                        AchievementShareBrand.gold,
                        AchievementShareBrand.navy,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AchievementShareBrand.edgePadding),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _CategoryChip(
                              label: categoryLabel,
                              palette: palette,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ShareCardWordmark(palette: palette),
                      ],
                    ),
                    Expanded(
                      child: Center(
                        child: _VisualSlot(data: data, palette: palette),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: palette.titleColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.description,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                        color: palette.descriptionColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '@${data.username}',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: palette.usernameColor,
                      ),
                    ),
                    if (data.repeatCount != null && data.repeatCount! > 1) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AchievementShareBrand.gold.withValues(
                            alpha: 0.22,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${data.repeatCount}x',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: palette.repeatPillText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareCardWordmark extends StatelessWidget {
  const _ShareCardWordmark({required this.palette});

  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    final height = AchievementShareBrand.wordmarkHeight;
    return SizedBox(
      height: height,
      child: Image.asset(
        palette.logoAsset,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            FLucideIcons.imageOff,
            size: height,
            color: palette.wordmarkErrorColor,
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.palette});

  final String label;
  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.chipBackground,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.chipBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.chipForeground,
          ),
        ),
      ),
    );
  }
}

class _VisualSlot extends StatelessWidget {
  const _VisualSlot({required this.data, required this.palette});

  final AchievementShareCardData data;
  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    return switch (data.rewardType) {
      'profile_border' => _BorderSlot(data: data, palette: palette),
      'sticker' => _StickerSlot(data: data, palette: palette),
      _ => _BadgeSlot(data: data, palette: palette),
    };
  }
}

class _BadgeSlot extends StatelessWidget {
  const _BadgeSlot({required this.data, required this.palette});

  final AchievementShareCardData data;
  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    return _AssetFrame(
      palette: palette,
      size: 186,
      child: _networkAsset(data, palette: palette, size: 156),
    );
  }
}

class _StickerSlot extends StatelessWidget {
  const _StickerSlot({required this.data, required this.palette});

  final AchievementShareCardData data;
  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.105,
      child: SizedBox(
        width: 168,
        height: 168,
        child: _networkAsset(data, palette: palette, size: 168),
      ),
    );
  }
}

class _BorderSlot extends StatelessWidget {
  const _BorderSlot({required this.data, required this.palette});

  final AchievementShareCardData data;
  final AchievementSharePalette palette;

  @override
  Widget build(BuildContext context) {
    const avatarSize = 120.0;
    final url = data.avatarUrl?.trim();
    Widget avatarChild;
    if (url != null && url.isNotEmpty) {
      avatarChild = ClipOval(
        child: Image.network(
          url,
          width: avatarSize,
          height: avatarSize,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _avatarFallback(avatarSize),
        ),
      );
    } else {
      avatarChild = _avatarFallback(avatarSize);
    }
    return AvatarBorderOverlay(
      size: avatarSize,
      borderUrl: data.badgeUrl,
      borderAssetKind: profileBorderAssetKindFromWire(data.badgeAssetKind),
      child: avatarChild,
    );
  }

  Widget _avatarFallback(double size) {
    final initial = data.username.isNotEmpty
        ? data.username[0].toUpperCase()
        : '?';
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AchievementShareBrand.navyMid, AchievementShareBrand.navy],
        ),
      ),
      child: Text(
        initial,
        style: GoogleFonts.inter(
          fontSize: 40,
          fontWeight: FontWeight.w700,
          color: AchievementShareBrand.gold,
        ),
      ),
    );
  }
}

class _AssetFrame extends StatelessWidget {
  const _AssetFrame({
    required this.palette,
    required this.size,
    required this.child,
  });

  final AchievementSharePalette palette;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.assetFrameFill,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.assetFrameBorder),
      ),
      child: child,
    );
  }
}

Widget _networkAsset(
  AchievementShareCardData data, {
  required AchievementSharePalette palette,
  required double size,
}) {
  final url = data.badgeUrl?.trim();
  if (url == null || url.isEmpty) {
    return Icon(
      FLucideIcons.award,
      size: size * 0.45,
      color: palette.fallbackIconColor,
    );
  }
  return ProfileBorderAssetLayer(
    url: url,
    assetKind: profileBorderAssetKindFromWire(data.badgeAssetKind),
    resizeWidth: 512,
    fallback: Icon(
      FLucideIcons.award,
      size: size * 0.45,
      color: palette.fallbackIconColor,
    ),
  );
}