import 'package:flutter/widgets.dart';

/// Standar gerak aplikasi. Pakai ini supaya semua layar terasa seragam.
abstract final class AppMotion {
  /// Respons sentuhan, perubahan warna/ikon kecil.
  static const Duration fast = Duration(milliseconds: 150);

  /// Panel, sheet, pergantian isi.
  static const Duration medium = Duration(milliseconds: 250);

  /// Perpindahan besar, misalnya gambar menuju detail.
  static const Duration slow = Duration(milliseconds: 350);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// [duration], atau nol bila pengguna menyalakan "kurangi gerakan".
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
