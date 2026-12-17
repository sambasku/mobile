import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show BoxConstraints;
import 'package:forui/forui.dart';

/// Override ukuran tombol Forui (mobile#411): acuan tombol small Facebook.
/// md 44 -> 36, sm 40 -> 32, xs 32 -> 28; teks 13px semibold.
/// Satu titik edit - semua `FButton` / `FButton.icon` ikut.
FVariantsDelta<FButtonVariantConstraint, FButtonVariant, FButtonSizeStyles,
    FButtonSizesDelta> compactButtonStylesDelta() {
  FButtonStyleDelta size({
    required double height,
    required EdgeInsets padding,
    required EdgeInsets iconPadding,
    required double fontSize,
  }) {
    return FButtonStyleDelta.delta(
      contentStyle: FButtonContentStyleDelta.delta(
        textStyle: FVariantsDelta.delta([
          FVariantOperation.all(
            TextStyleDelta.delta(fontSize: fontSize, fontWeight: .w600),
          ),
        ]),
        constraints: BoxConstraints(minWidth: height, minHeight: height),
        padding: EdgeInsetsGeometryDelta.value(padding),
      ),
      iconContentStyle: FButtonIconContentStyleDelta.delta(
        constraints: BoxConstraints(minWidth: height, minHeight: height),
        padding: EdgeInsetsGeometryDelta.value(iconPadding),
      ),
    );
  }

  final md = size(
    height: 36,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    iconPadding: const EdgeInsets.all(9),
    fontSize: 13,
  );
  final sm = size(
    height: 32,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    iconPadding: const EdgeInsets.all(7),
    fontSize: 13,
  );
  final xs = size(
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    iconPadding: const EdgeInsets.all(5),
    fontSize: 12,
  );

  return FVariantsDelta.delta([
    FVariantOperation.all(
      FVariantsDelta.delta([
        FVariantOperation.base(md),
        FVariantOperation.match({FButtonSizeVariant.md}, md),
        FVariantOperation.match({FButtonSizeVariant.sm}, sm),
        FVariantOperation.match({FButtonSizeVariant.xs}, xs),
      ]),
    ),
  ]);
}
