import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

/// Token semantik yang tidak ada di [FColors] Forui 0.22.
extension FColorsX on FColors {
  /// Hijau success adaptif - ikon/status terverifikasi.
  ///
  /// Light: Tailwind green-600 (`#16A34A`) ~4.5:1 di atas kartu putih.
  /// Dark: Tailwind green-400 (`#4ADE80`) ~8:1 di atas kartu zinc `#18181B`.
  /// Tidak mengikuti palet primary supaya tetap kebaca saat tema Zinc/Slate
  /// (primary hampir abu) maupun palet berwarna.
  Color get success => brightness == Brightness.dark
      ? const Color(0xFF4ADE80)
      : const Color(0xFF16A34A);

  /// Glyph di atas fill [success] (badge online, plus buat Jinye).
  Color get onSuccess => brightness == Brightness.dark
      ? const Color(0xFF09090B)
      : const Color(0xFFFAFAFA);

  /// Cincin Jinye yang belum dilihat - warna diambil dari logo SambasKu.
  ///
  /// Light: biru logo (`#224395`) ~9:1 di atas putih; emas logo hanya ~2:1.
  /// Dark: emas logo (`#E8C256`) ~10:1 di atas kartu zinc `#18181B`; biru
  /// logo hanya ~2:1.
  /// Tidak mengikuti palet primary supaya identitas logo tetap sama.
  Color get jinyeUnseen => brightness == Brightness.dark
      ? const Color(0xFFE8C256)
      : const Color(0xFF224395);

  /// Amber warning adaptif - status menunggu pengecekan / perhatian.
  ///
  /// Light: Tailwind amber-500 (`#F59E0B`).
  /// Dark: Tailwind amber-400 (`#FBBF24`).
  Color get warning => brightness == Brightness.dark
      ? const Color(0xFFFBBF24)
      : const Color(0xFFF59E0B);

  /// Biru peran verifikator - pembeda dari hijau status kata approved.
  ///
  /// Light: `#2A66FF`. Dark diputer lebih terang (`#5B8CFF`) supaya
  /// kontras cukup (~5:1) di kartu zinc gelap.
  Color get verifierBlue => brightness == Brightness.dark
      ? const Color(0xFF5B8CFF)
      : const Color(0xFF2A66FF);

  /// Warna lencana sponsor per tier (light/dark). Tier null/`_` → emas.
  Color sponsorTierColor(String? tier) {
    final dark = brightness == Brightness.dark;
    return switch (tier) {
      'perak' => Color(dark ? 0xFF94A3B8 : 0xFF64748B),
      'intan' => Color(dark ? 0xFF22D3EE : 0xFF0E7490),
      'mustika' => Color(dark ? 0xFFA78BFA : 0xFF7C3AED),
      _ => Color(dark ? 0xFFFBBF24 : 0xFFD97706),
    };
  }
}
