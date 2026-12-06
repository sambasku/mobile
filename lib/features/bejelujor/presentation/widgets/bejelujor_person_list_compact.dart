import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Ukuran dan gaya daftar anggota dalam layar silsilah (tab + sheet pencarian).
abstract final class BejelujorPersonListCompact {
  static const double avatarSize = 32;
  static const double listGap = 6;

  static FItemStyleDelta tileStyleDelta() => _style(vertical: 2);

  /// Item pertama di dalam FTileGroup: longgarkan atas supaya tidak mentok border.
  static FItemStyleDelta firstTileStyleDelta() => _style(
        top: 8,
        bottom: 2,
      );

  /// Sheet cari: padding atas-bawah sama dengan kiri-kanan.
  static FItemStyleDelta searchTileStyleDelta() => _style(vertical: 8);

  static FItemStyleDelta _style({
    double? vertical,
    double? top,
    double? bottom,
  }) {
    final t = top ?? vertical ?? 2;
    final b = bottom ?? vertical ?? 2;
    final pad = EdgeInsetsDirectional.fromSTEB(8, t, 8, b);
    return FItemStyleDelta.delta(
      contentStyle: FItemContentStyleDelta.delta(
        unsuffixedPadding: EdgeInsetsGeometryDelta.value(pad),
        suffixedPadding: EdgeInsetsGeometryDelta.value(pad),
        prefixIconSpacing: 8,
        titleSpacing: 1,
        titleMaxLines: () => 1,
        subtitleMaxLines: () => 1,
      ),
    );
  }
}
