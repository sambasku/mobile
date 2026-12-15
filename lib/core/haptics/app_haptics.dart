import 'dart:async';

import 'package:flutter/services.dart';

/// Wrapper tipis di atas [HapticFeedback] supaya intensitas seragam di app.
///
/// Tidak menambah dependency. Semua call fire-and-forget (unawaited).
abstract final class AppHaptics {
  /// Ganti filter / tab / switch / salin clipboard.
  static void selection() {
    unawaited(HapticFeedback.selectionClick());
  }

  /// Toggle ringan: bookmark, love, clap, reaksi, share sukses.
  static void light() {
    unawaited(HapticFeedback.lightImpact());
  }

  /// Aksi keputusan: vote, visit mark-on, long-press menu, confirm destruktif.
  static void medium() {
    unawaited(HapticFeedback.mediumImpact());
  }

  /// Alias sukses ringan (share/save/submit OK).
  static void success() => light();

  /// Menang / celebratory: strong + durasi medium (rangkaian pulse).
  ///
  /// Flutter [HapticFeedback] tidak punya param durasi; dua pulse dengan jeda.
  static Future<void> celebrate() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 150));
    await HapticFeedback.mediumImpact();
  }
}
