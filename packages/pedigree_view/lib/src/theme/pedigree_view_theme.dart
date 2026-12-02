import 'dart:ui';

import 'package:flutter/material.dart' show ThemeData, TextStyle;

/// Warna dan tipografi minimal untuk kanvas pedigree (tanpa design system app).
class PedigreeViewTheme {
  const PedigreeViewTheme({
    required this.paperColor,
    required this.dotColor,
    required this.edgeColor,
    required this.foreground,
    required this.mutedForeground,
    required this.primary,
    required this.destructive,
    required this.success,
    required this.background,
    required this.border,
    required this.nameTextStyle,
    required this.secondaryTextStyle,
  });

  final Color paperColor;
  final Color dotColor;
  final Color edgeColor;
  final Color foreground;
  final Color mutedForeground;
  final Color primary;
  final Color destructive;

  /// Garis pasangan yang masih menikah.
  final Color success;
  final Color background;
  final Color border;

  /// Gaya nama di kartu node (2 baris).
  final TextStyle nameTextStyle;

  /// Gaya baris kedua (usia / tahun).
  final TextStyle secondaryTextStyle;

  factory PedigreeViewTheme.material(ThemeData theme) {
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.55);
    return PedigreeViewTheme(
      paperColor: theme.colorScheme.surfaceContainerHighest.withValues(
        alpha: 0.45,
      ),
      dotColor: muted.withValues(alpha: 0.18),
      edgeColor: theme.colorScheme.outline,
      foreground: theme.colorScheme.onSurface,
      mutedForeground: muted,
      primary: theme.colorScheme.primary,
      destructive: theme.colorScheme.error,
      success: const Color(0xFF2E7D32),
      background: theme.colorScheme.surface,
      border: theme.colorScheme.outlineVariant,
      nameTextStyle:
          theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14),
      secondaryTextStyle:
          theme.textTheme.bodySmall ?? const TextStyle(fontSize: 12),
    );
  }
}
