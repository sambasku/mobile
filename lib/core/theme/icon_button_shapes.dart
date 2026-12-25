import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/interaction_motion.dart';

/// Radius tombol ikon mengambang (overlay peta, cover profil, back-to-top).
const double kIconButtonOverlayRadius = 10;

/// Radius tombol ikon kompak inline (mis. vote +/-).
const double kIconButtonCompactRadius = 8;

/// Radius tombol ikon besar (rekam audio, aksi utama bulat lama).
const double kIconButtonLargeRadius = 16;

/// Bentuk default [IconButton] di app (rounded square, bukan lingkaran).
RoundedRectangleBorder iconButtonRoundedShape([
  double radius = kIconButtonOverlayRadius,
]) {
  return RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
  );
}

/// [ButtonStyle] dasar untuk semua [IconButton] (shape rounded square).
/// Ukuran 36 + shrinkWrap = seragam dengan FButton md (mobile#411); pemakai
/// yang butuh lain tetap bisa override lewat `constraints` / `style`.
ButtonStyle baseIconButtonStyle() {
  return IconButton.styleFrom(
    shape: iconButtonRoundedShape(kIconButtonOverlayRadius),
    minimumSize: const Size(36, 36),
    padding: const EdgeInsets.all(6),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ).copyWith(foregroundBuilder: AppMotion.buttonContent);
}

/// [ButtonStyle] dasar untuk semua [TextButton]: tinggi 36, teks 13 w600,
/// sama dengan FButton md (mobile#411).
ButtonStyle baseTextButtonStyle() {
  return TextButton.styleFrom(
    foregroundBuilder: AppMotion.buttonContent,
    minimumSize: const Size(0, 36),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    shape: iconButtonRoundedShape(kIconButtonCompactRadius),
  );
}
