import 'package:material_ui/material_ui.dart';

/// Palet kartu share pencapaian (selaras `assets/logo/logo.png`, Bejelujor PDF).
abstract final class AchievementShareBrand {
  static const navy = Color(0xFF00205B);
  static const navyMid = Color(0xFF1A3066);
  static const gold = Color(0xFFC9A227);
  static const paper = Color(0xFFFFFFFF);
  static const paperTint = Color(0xFFF4F6FA);
  static const paperEdge = Color(0xFFE8EDF5);

  static const logicalSize = 540.0;
  static const edgePadding = 36.0;

  static const goldBorder = Color(0x59C9A227);

  static const logoAssetLight = 'assets/icons/logo_horizontal_light.png';
  static const logoAssetDark = 'assets/icons/logo_horizontal_dark.png';

  /// ~72 px di ekspor 1080 (@2x dari 540 logis).
  static const wordmarkHeight = 36.0;
}