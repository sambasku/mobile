import 'package:flutter/widgets.dart';

/// Inset bawah yang sama dengan FBottomNavigationBar di shell Home.
///
/// Forui default `safeAreaBottom: false`, lalu menambah
/// `viewPadding.bottom * 2 / 3`. Pakai [MediaQuery.paddingOf] supaya saat
/// keyboard terbuka inset jadi 0 (`padding` = `viewPadding` - `viewInsets`).
double shellBottomNavBarInset(BuildContext context) {
  return MediaQuery.paddingOf(context).bottom * 2 / 3;
}
