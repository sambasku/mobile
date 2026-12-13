import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../core/theme/icon_button_shapes.dart';

/// Style tombol ikon mengambang di atas peta/cover.
///
/// Satu sumber untuk pins, wilayah, dan [ProfileHeroShell]: latar
/// `background`, `elevation: 2`, `shadowColor: black26`, padding IconButton
/// default (8). [fill] 1 = penuh (di atas media); 0 = tanpa isi/shadow
/// (bar solid sudah jadi latar).
///
/// [circle] true untuk back-to-top / map picker (#461) - FAB familiar;
/// default rounded square untuk overlay profil/pins yang belum diubah.
ButtonStyle floatingOverlayIconButtonStyle(
  BuildContext context, {
  double fill = 1,
  bool circle = false,
}) {
  final theme = context.theme;
  final t = fill.clamp(0.0, 1.0);
  return IconButton.styleFrom(
    backgroundColor: theme.colors.background.withValues(alpha: t),
    foregroundColor: theme.colors.foreground,
    elevation: 2 * t,
    shadowColor: Colors.black26,
    shape: circle
        ? const CircleBorder()
        : iconButtonRoundedShape(kIconButtonOverlayRadius),
  );
}
