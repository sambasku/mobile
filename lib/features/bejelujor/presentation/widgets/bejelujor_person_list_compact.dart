import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Ukuran dan gaya daftar anggota dalam layar silsilah (tab + sheet pencarian).
abstract final class BejelujorPersonListCompact {
  static const double avatarSize = 32;
  static const double listGap = 6;

  static FItemStyleDelta tileStyleDelta() => _style(vertical: 2);

  /// Sheet cari: padding atas-bawah sama dengan kiri-kanan.
  static FItemStyleDelta searchTileStyleDelta() => _style(vertical: 8);

  static FItemStyleDelta _style({required double vertical}) =>
      FItemStyleDelta.delta(
        contentStyle: FItemContentStyleDelta.delta(
          unsuffixedPadding: EdgeInsetsGeometryDelta.value(
            EdgeInsetsDirectional.fromSTEB(8, vertical, 8, vertical),
          ),
          prefixIconSpacing: 8,
          titleSpacing: 1,
          titleMaxLines: () => 1,
          subtitleMaxLines: () => 1,
        ),
      );
}
