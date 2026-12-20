import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show BoxConstraints;
import 'package:forui/forui.dart';

/// Tinggi FTextField padat - selaras [compactButtonStylesDelta] (mobile#411).
/// md 44 -> 36, sm 40 -> 32, lg 48 -> 40.
const double kCompactTextFieldMdMinHeight = 36;
const double kCompactTextFieldSmMinHeight = 32;
const double kCompactTextFieldLgMinHeight = 40;

/// Padding content md - sama ritme FButton md (h:12 v:8).
const EdgeInsets kCompactTextFieldMdPadding = EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 8,
);

/// Padding content sm - sama ritme FButton sm (h:12 v:6).
const EdgeInsets kCompactTextFieldSmPadding = EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 6,
);

/// Padding content lg - sedikit lebih lega dari md.
const EdgeInsets kCompactTextFieldLgPadding = EdgeInsets.symmetric(
  horizontal: 12,
  vertical: 10,
);

/// Override ukuran TextField Forui supaya sejajar tombol compact.
///
/// Satu titik edit - semua `FTextField` tanpa `style` ikut.
/// Override lokal: `style: FTextFieldStyleDelta.delta(...)` atau
/// `size: FTextFieldSizeVariant.sm` / `.lg`. Pakai constant di atas
/// bila call-site tetap set `constraints` sendiri (jangan hardcode 44).
FVariantsDelta<
  FTextFieldSizeVariantConstraint,
  FTextFieldSizeVariant,
  FTextFieldStyle,
  FTextFieldStyleDelta
>
compactTextFieldStylesDelta() {
  FTextFieldStyleDelta size({
    required double minHeight,
    required EdgeInsets padding,
  }) {
    return FTextFieldStyleDelta.delta(
      constraints: BoxConstraints(minHeight: minHeight),
      contentPadding: EdgeInsetsGeometryDelta.value(padding),
    );
  }

  final md = size(
    minHeight: kCompactTextFieldMdMinHeight,
    padding: kCompactTextFieldMdPadding,
  );
  final sm = size(
    minHeight: kCompactTextFieldSmMinHeight,
    padding: kCompactTextFieldSmPadding,
  );
  final lg = size(
    minHeight: kCompactTextFieldLgMinHeight,
    padding: kCompactTextFieldLgPadding,
  );

  return FVariantsDelta.delta([
    FVariantOperation.base(md),
    FVariantOperation.match({FTextFieldSizeVariant.md}, md),
    FVariantOperation.match({FTextFieldSizeVariant.sm}, sm),
    FVariantOperation.match({FTextFieldSizeVariant.lg}, lg),
  ]);
}
