import 'package:flutter/painting.dart';
import 'package:forui/forui.dart';

/// Padding tile ringkas - selaras FButton md (`compactButtonStylesDelta`:
/// tinggi 36, pad h:12 v:8). Default Forui ~15×14.5 terlalu gembung dibanding
/// tombol di header/kartu.
const EdgeInsets _compactTilePad = EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 8,
);

FItemContentStyleDelta _compactContentStyle() => FItemContentStyleDelta.delta(
  unsuffixedPadding: EdgeInsetsGeometryDelta.value(_compactTilePad),
  suffixedPadding: EdgeInsetsGeometryDelta.value(_compactTilePad),
  prefixIconSpacing: 8,
  titleSpacing: 2,
);

/// Style satu `FTile` (di luar / dalam grup).
FTileStyleDelta compactTileStyleDelta() => FTileStyleDelta.delta(
  contentStyle: _compactContentStyle(),
);

/// Override `tileStyles` tema - semua `FTile` ikut padat.
FVariantsDelta<FItemVariantConstraint, FItemVariant, FTileStyle, FTileStyleDelta>
compactTileStylesDelta() {
  final tile = compactTileStyleDelta();
  return FVariantsDelta.delta([FVariantOperation.all(tile)]);
}

/// Override `tileGroupStyle` tema - semua `FTileGroup` ikut padat
/// (label lebih rapat + tile content padat).
FTileGroupStyleDelta compactTileGroupStyleDelta() => FTileGroupStyleDelta.delta(
  labelPadding: EdgeInsetsGeometryDelta.value(
    const EdgeInsets.only(bottom: 4),
  ),
  tileStyles: compactTileStylesDelta(),
);
