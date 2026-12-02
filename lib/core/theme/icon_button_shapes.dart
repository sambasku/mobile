import 'package:material_ui/material_ui.dart';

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
ButtonStyle baseIconButtonStyle() {
  return IconButton.styleFrom(
    shape: iconButtonRoundedShape(kIconButtonOverlayRadius),
  );
}