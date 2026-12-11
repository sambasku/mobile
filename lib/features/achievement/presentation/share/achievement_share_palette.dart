import 'package:material_ui/material_ui.dart';

import 'achievement_share_brand.dart';

/// Warna kartu share mengikuti tema app (terang / gelap).
class AchievementSharePalette {
  const AchievementSharePalette({
    required this.gradientColors,
    required this.titleColor,
    required this.descriptionColor,
    required this.usernameColor,
    required this.chipBackground,
    required this.chipForeground,
    required this.chipBorder,
    required this.assetFrameFill,
    required this.assetFrameBorder,
    required this.fallbackIconColor,
    required this.repeatPillText,
    required this.logoAsset,
    required this.wordmarkErrorColor,
  });

  final List<Color> gradientColors;
  final Color titleColor;
  final Color descriptionColor;
  final Color usernameColor;
  final Color chipBackground;
  final Color chipForeground;
  final Color chipBorder;
  final Color assetFrameFill;
  final Color assetFrameBorder;
  final Color fallbackIconColor;
  final Color repeatPillText;
  final String logoAsset;
  final Color wordmarkErrorColor;

  static AchievementSharePalette of(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const AchievementSharePalette(
        gradientColors: [
          Color(0xFF0A1228),
          Color(0xFF101D3A),
          Color(0xFF162544),
        ],
        titleColor: Color(0xFFF8FAFC),
        descriptionColor: Color(0xCCE2E8F0),
        usernameColor: AchievementShareBrand.gold,
        chipBackground: AchievementShareBrand.navy,
        chipForeground: Color(0xFFFFF7ED),
        chipBorder: AchievementShareBrand.goldBorder,
        assetFrameFill: Color(0x1AFFFFFF),
        assetFrameBorder: AchievementShareBrand.goldBorder,
        fallbackIconColor: Color(0xFFCBD5E1),
        repeatPillText: Color(0xFFF8FAFC),
        logoAsset: AchievementShareBrand.logoAssetDark,
        wordmarkErrorColor: Color(0xFFCBD5E1),
      );
    }
    return const AchievementSharePalette(
      gradientColors: [
        AchievementShareBrand.paper,
        AchievementShareBrand.paperTint,
        AchievementShareBrand.paperEdge,
      ],
      titleColor: AchievementShareBrand.navy,
      descriptionColor: Color(0xC700205B),
      usernameColor: AchievementShareBrand.gold,
      chipBackground: AchievementShareBrand.navy,
      chipForeground: Color(0xFFFFF7ED),
      chipBorder: AchievementShareBrand.goldBorder,
      assetFrameFill: Color(0x0F00205B),
      assetFrameBorder: AchievementShareBrand.goldBorder,
      fallbackIconColor: AchievementShareBrand.navyMid,
      repeatPillText: AchievementShareBrand.navy,
      logoAsset: AchievementShareBrand.logoAssetLight,
      wordmarkErrorColor: AchievementShareBrand.navyMid,
    );
  }
}