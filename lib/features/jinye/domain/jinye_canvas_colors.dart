import 'package:material_ui/material_ui.dart';

import 'jinye_hex_color.dart';

/// Sinkron dengan `api/.../jinye-canvas-colors.ts`.
abstract final class JinyeCanvasColors {
  static const values = <String>[
    '#000000',
    '#1E3A5F',
    '#5C1A1A',
    '#1B4332',
    '#4A1942',
    '#5C3D1A',
    '#2D3142',
  ];

  static const defaultHex = '#000000';

  static int indexOf(String? hex) {
    if (hex == null || hex.isEmpty) return 0;
    final upper = hex.toUpperCase();
    final i = values.indexOf(upper);
    return i >= 0 ? i : 0;
  }

  static String hexAt(int index) =>
      values[index.clamp(0, values.length - 1)];

  static int nextIndex(int current) => (current + 1) % values.length;

  static Color toColor(String? hex) {
    final normalized = JinyeHexColor.normalize(hex);
    if (normalized != null) {
      return JinyeHexColor.toColor(normalized, fallback: Colors.black);
    }
    if (hex == null || hex.isEmpty) return Colors.black;
    return JinyeHexColor.toColor(hexAt(indexOf(hex)), fallback: Colors.black);
  }

  /// Footer composer: selaras dengan latar, bukan hitam polos.
  static Color footerBackground(Color canvas) {
    return Color.alphaBlend(
      Colors.black.withValues(alpha: 0.5),
      canvas,
    );
  }
}