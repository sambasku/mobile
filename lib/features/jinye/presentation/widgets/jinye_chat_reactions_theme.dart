// flutter_chat_reactions baca Theme.of dari package:flutter/material.dart
// (_InheritedTheme beda dari material_ui). Host wajib SDK Material.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as material;
import 'package:flutter_chat_reactions/flutter_chat_reactions.dart';
import 'package:forui/forui.dart';

/// `flutter_chat_reactions` baca [material.Theme]; extension harus dari SDK
/// Material (bukan `material_ui`), selaras warna Forui.
ChatReactionsTheme chatReactionsThemeForFui(FThemeData f) {
  final radius = material.BorderRadius.circular(10);
  final countStyle = f.typography.body.xs.copyWith(
    color: f.colors.mutedForeground,
    fontWeight: material.FontWeight.w600,
  );
  final countSelectedStyle = f.typography.body.xs.copyWith(
    color: f.colors.primary,
    fontWeight: material.FontWeight.w600,
  );
  return ChatReactionsTheme(
    barStyle: ReactionBarStyle(
      backgroundColor: f.colors.secondary,
      highlightColor: f.colors.primary.withValues(alpha: 0.14),
      shape: material.RoundedRectangleBorder(
        borderRadius: radius,
        side: material.BorderSide(color: f.colors.border),
      ),
      shadows: const [],
      padding: const material.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      emojiSize: 26,
      itemSpacing: 2,
    ),
    chipStyle: ReactionChipStyle(
      backgroundColor: f.colors.secondary,
      selectedBackgroundColor: f.colors.primary.withValues(alpha: 0.12),
      border: material.BorderSide(color: f.colors.border),
      selectedBorder: material.BorderSide(color: f.colors.primary),
      textStyle: countStyle,
      selectedTextStyle: countSelectedStyle,
      // Chip ringkas: hampir lingkaran (emoji + count).
      borderRadius: material.BorderRadius.circular(20),
      emojiSize: 15,
    ),
    menuStyle: ReactionMenuStyle(
      backgroundColor: f.colors.background,
      shape: material.RoundedRectangleBorder(
        borderRadius: radius,
        side: material.BorderSide(color: f.colors.border),
      ),
      shadows: const [],
      textStyle: f.typography.body.sm.copyWith(color: f.colors.foreground),
      iconColor: f.colors.mutedForeground,
      destructiveColor: f.colors.destructive,
      dividerColor: f.colors.border,
    ),
    overlayStyle: ReactionOverlayStyle(
      barrierColor: f.colors.foreground.withValues(alpha: 0.35),
      blurSigma: 6,
      messageShadows: const [],
      lift: 1.02,
    ),
    animationDuration: const Duration(milliseconds: 220),
    animationCurve: material.Curves.easeOutCubic,
    haptics: ReactionHaptics.adaptive,
  );
}

/// Reaksi di atas kanvas gelap (circle viewer): chip/bar terang.
ChatReactionsTheme chatReactionsThemeForOnDark() {
  final radius = material.BorderRadius.circular(10);
  const countStyle = material.TextStyle(
    color: material.Colors.white,
    fontSize: 12,
    fontWeight: material.FontWeight.w600,
    height: 1.2,
  );
  const countSelected = material.TextStyle(
    color: material.Colors.white,
    fontSize: 12,
    fontWeight: material.FontWeight.w700,
    height: 1.2,
  );
  final chipBg = material.Colors.white.withValues(alpha: 0.22);
  final chipBorder = material.Colors.white.withValues(alpha: 0.5);
  const barFill = material.Color(0xFF3A3A3C);
  return ChatReactionsTheme(
    barStyle: ReactionBarStyle(
      backgroundColor: barFill,
      highlightColor: material.Colors.white.withValues(alpha: 0.24),
      shape: material.RoundedRectangleBorder(
        borderRadius: radius,
        side: material.BorderSide(color: chipBorder),
      ),
      shadows: const [],
      padding: const material.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      emojiSize: 28,
      itemSpacing: 4,
    ),
    chipStyle: ReactionChipStyle(
      backgroundColor: chipBg,
      selectedBackgroundColor: material.Colors.white.withValues(alpha: 0.28),
      border: material.BorderSide(color: chipBorder),
      selectedBorder: material.BorderSide(
        color: material.Colors.white.withValues(alpha: 0.72),
      ),
      textStyle: countStyle,
      selectedTextStyle: countSelected,
      borderRadius: material.BorderRadius.circular(20),
      emojiSize: 16,
    ),
    menuStyle: ReactionMenuStyle(
      backgroundColor: const material.Color(0xFF2C2C2E),
      shape: material.RoundedRectangleBorder(
        borderRadius: radius,
        side: material.BorderSide(color: chipBorder),
      ),
      shadows: const [],
      textStyle: const material.TextStyle(
        color: material.Colors.white,
        fontSize: 14,
        height: 1.3,
      ),
      iconColor: material.Colors.white,
      destructiveColor: const material.Color(0xFFFF6B6B),
      dividerColor: material.Colors.white24,
    ),
    overlayStyle: ReactionOverlayStyle(
      barrierColor: material.Colors.black.withValues(alpha: 0.55),
      blurSigma: 8,
      messageShadows: const [],
      lift: 1.02,
    ),
    animationDuration: const Duration(milliseconds: 220),
    animationCurve: material.Curves.easeOutCubic,
    haptics: ReactionHaptics.adaptive,
  );
}

/// Warna dasar Material saat overlay pakai ColorScheme (extension bisa kosong
/// di pohon material_ui).
material.ColorScheme _chatReactionsHostScheme({
  required material.Brightness brightness,
  required bool onDark,
}) {
  if (onDark) {
    return const material.ColorScheme.dark(
      surface: material.Color(0xFF2C2C2E),
      onSurface: material.Color(0xFFFFFFFF),
      onSurfaceVariant: material.Color(0xFFEBEBF5),
      surfaceContainerHigh: material.Color(0xFF3A3A3C),
      surfaceContainerHighest: material.Color(0xFF48484A),
      surfaceContainer: material.Color(0xFF363638),
      outlineVariant: material.Color(0xFF636366),
      primary: material.Color(0xFF0A84FF),
      primaryContainer: material.Color(0xFF5E5CE6),
      onPrimaryContainer: material.Color(0xFFFFFFFF),
      error: material.Color(0xFFFF453A),
    );
  }
  return material.ColorScheme.fromSeed(
    seedColor: const material.Color(0xFF6750A4),
    brightness: brightness,
  );
}

/// Host [material.Theme] untuk subtree reaksi (long-press overlay + bar).
material.Widget chatReactionsThemeHost({
  required FThemeData fTheme,
  required material.Brightness brightness,
  required material.Widget child,
  bool onDark = false,
}) {
  final extension = onDark
      ? chatReactionsThemeForOnDark()
      : chatReactionsThemeForFui(fTheme);
  final hostBrightness =
      onDark ? material.Brightness.dark : brightness;
  return material.Theme(
    data: material.ThemeData(
      brightness: hostBrightness,
      colorScheme: _chatReactionsHostScheme(
        brightness: brightness,
        onDark: onDark,
      ),
      extensions: [extension],
    ),
    child: child,
  );
}