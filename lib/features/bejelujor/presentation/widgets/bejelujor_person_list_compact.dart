import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Ukuran dan gaya daftar anggota dalam layar silsilah (tab + sheet pencarian).
abstract final class BejelujorPersonListCompact {
  static const double avatarSize = 32;
  static const double listGap = 6;

  static FItemStyleDelta tileStyleDelta() => FItemStyleDelta.delta(
        contentStyle: FItemContentStyleDelta.delta(
          unsuffixedPadding: EdgeInsetsGeometryDelta.value(
            const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 5),
          ),
          prefixIconSpacing: 8,
          titleSpacing: 1,
          titleMaxLines: () => 1,
          subtitleMaxLines: () => 1,
        ),
      );

  static FTextFieldStyleDelta searchFieldStyleDelta() =>
      FTextFieldStyleDelta.delta(
        contentPadding: EdgeInsetsGeometryDelta.value(
          const EdgeInsetsDirectional.fromSTEB(8, 5, 8, 5),
        ),
      );
}
