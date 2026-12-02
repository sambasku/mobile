import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../layout/pedigree_layout_engine.dart';
import '../layout/pedigree_layout_metrics.dart';

/// Ruang aman viewport (header / switcher melayang tidak menutup node).
class PedigreeViewportGutter {
  const PedigreeViewportGutter({
    this.left = 40,
    this.top = 40,
    this.right = 40,
    this.bottom = 40,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  /// Bejelujor: bar atas + switcher pojok kanan bawah.
  static const bejelujor = PedigreeViewportGutter(
    left: 24,
    top: 48,
    right: 24,
    bottom: 88,
  );
}

double pedigreeFitScale({
  required PedigreeLayout layout,
  required Size viewportSize,
  double padding = 40,
  PedigreeViewportGutter gutter = const PedigreeViewportGutter(),
}) {
  if (layout.nodeTopLeft.isEmpty || viewportSize.isEmpty) return 1;

  var minX = double.infinity;
  var minY = double.infinity;
  var maxX = double.negativeInfinity;
  var maxY = double.negativeInfinity;

  for (final tl in layout.nodeTopLeft.values) {
    minX = math.min(minX, tl.dx);
    minY = math.min(minY, tl.dy);
    maxX = math.max(maxX, tl.dx + kPedigreeNodeWidth);
    maxY = math.max(maxY, tl.dy + kPedigreeNodeHeight);
  }

  final contentW = math.max(maxX - minX, 1);
  final contentH = math.max(maxY - minY, 1);

  final availW = math.max(
    viewportSize.width - gutter.left - gutter.right - padding,
    1,
  );
  final availH = math.max(
    viewportSize.height - gutter.top - gutter.bottom - padding,
    1,
  );

  return math
      .min(availW / contentW, availH / contentH)
      .clamp(0.2, 1.05)
      .toDouble();
}

void pedigreeFocusOnFocal({
  required TransformationController controller,
  required Size viewportSize,
  required PedigreeLayout layout,
  double padding = 40,
  PedigreeViewportGutter gutter = const PedigreeViewportGutter(),
}) {
  final scale = pedigreeFitScale(
    layout: layout,
    viewportSize: viewportSize,
    padding: padding,
    gutter: gutter,
  );
  pedigreeFocusOnPerson(
    controller: controller,
    viewportSize: viewportSize,
    layout: layout,
    personId: layout.focalPersonId,
    scale: scale,
    gutter: gutter,
  );
}

void pedigreeFocusViewport({
  required TransformationController controller,
  required Size viewportSize,
  required PedigreeLayout layout,
  double padding = 40,
}) {
  if (layout.nodeTopLeft.isEmpty || viewportSize.isEmpty) return;

  var minX = double.infinity;
  var minY = double.infinity;
  var maxX = double.negativeInfinity;
  var maxY = double.negativeInfinity;

  for (final tl in layout.nodeTopLeft.values) {
    minX = math.min(minX, tl.dx);
    minY = math.min(minY, tl.dy);
    maxX = math.max(maxX, tl.dx + kPedigreeNodeWidth);
    maxY = math.max(maxY, tl.dy + kPedigreeNodeHeight);
  }

  final scale = pedigreeFitScale(
    layout: layout,
    viewportSize: viewportSize,
    padding: padding,
  );

  final focalCenter = layout.nodeCenter(layout.focalPersonId);
  final contentCenter = Offset((minX + maxX) / 2, (minY + maxY) / 2);

  final aim = Offset(
    contentCenter.dx * 0.35 + focalCenter.dx * 0.65,
    contentCenter.dy * 0.35 + focalCenter.dy * 0.65,
  );

  final safeScale = scale.isFinite && scale > 0 ? scale : 1.0;
  final tx = viewportSize.width / 2 - aim.dx * safeScale;
  final ty = viewportSize.height / 2 - aim.dy * safeScale;

  controller.value = Matrix4.identity()
    ..translateByDouble(tx, ty, 0, 1)
    ..scaleByDouble(safeScale, safeScale, 1, 1);
}

void pedigreeFocusOnPerson({
  required TransformationController controller,
  required Size viewportSize,
  required PedigreeLayout layout,
  required String personId,
  double scale = 1.0,
  PedigreeViewportGutter gutter = const PedigreeViewportGutter(),
}) {
  final topLeft = layout.nodeTopLeft[personId];
  if (topLeft == null || viewportSize.isEmpty) return;

  final center = layout.nodeCenter(personId);
  final clampedScale = scale.isFinite && scale > 0
      ? scale.clamp(0.35, 1.2).toDouble()
      : 1.0;

  final contentW = viewportSize.width - gutter.left - gutter.right;
  final contentH = viewportSize.height - gutter.top - gutter.bottom;
  final aimX = gutter.left + contentW / 2;
  final aimY = gutter.top + contentH / 2;

  final tx = aimX - center.dx * clampedScale;
  final ty = aimY - center.dy * clampedScale;

  controller.value = Matrix4.identity()
    ..translateByDouble(tx, ty, 0, 1)
    ..scaleByDouble(clampedScale, clampedScale, 1, 1);
}
