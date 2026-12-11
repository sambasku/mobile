import 'package:material_ui/material_ui.dart';

/// Hex #RRGGBB untuk latar/teks Jiku (sinkron API `jinye-hex-color.ts`).
abstract final class JinyeHexColor {
  static final _hexRe = RegExp(r'^#[0-9A-Fa-f]{6}$');

  static String? normalize(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    final upper = input.trim().toUpperCase();
    if (!_hexRe.hasMatch(upper)) return null;
    return upper;
  }

  static Color toColor(String? hex, {Color fallback = Colors.white}) {
    final normalized = normalize(hex);
    if (normalized == null) return fallback;
    final raw = normalized.replaceFirst('#', '');
    final value = int.tryParse(raw, radix: 16);
    if (value == null) return fallback;
    return Color(0xFF000000 | value);
  }

  static String toHex(Color color) {
    final rgb = color.toARGB32() & 0xFFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }
}