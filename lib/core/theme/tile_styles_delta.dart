import 'package:flutter/painting.dart';
import 'package:forui/forui.dart';

/// Padding konten tile = FButton md (h:36, pad v:8 h:12).
/// Selaras menu Profil: baris FTile tidak lebih gembung dari tombol.
const EdgeInsets kCompactTileContentPadding = EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 8,
);

FTileStyleDelta _compactTileStyleDelta() {
  const pad = kCompactTileContentPadding;
  return FTileStyleDelta.delta(
    contentStyle: FItemContentStyleDelta.delta(
      unsuffixedPadding: EdgeInsetsGeometryDelta.value(pad),
      suffixedPadding: EdgeInsetsGeometryDelta.value(pad),
      prefixIconSpacing: 8,
      titleSpacing: 2,
    ),
  );
}

/// Override [FThemeData.tileStyles]: FTile lepas (di luar FTileGroup).
FVariantsDelta<FItemVariantConstraint, FItemVariant, FTileStyle, FTileStyleDelta>
compactTileStylesDelta() {
  return FVariantsDelta.delta([
    FVariantOperation.all(_compactTileStyleDelta()),
  ]);
}

/// Override [FThemeData.tileGroupStyle]: semua FTileGroup + label rapat.
FTileGroupStyleDelta compactTileGroupStyleDelta() {
  return FTileGroupStyleDelta.delta(
    labelPadding: EdgeInsetsGeometryDelta.value(
      const EdgeInsets.only(bottom: 4),
    ),
    tileStyles: FVariantsDelta.delta([
      FVariantOperation.all(_compactTileStyleDelta()),
    ]),
  );
}
