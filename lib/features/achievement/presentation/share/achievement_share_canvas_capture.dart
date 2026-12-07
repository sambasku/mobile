import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Tunggu frame + repaint boundary siap sebelum `toImage`.
abstract final class AchievementShareCanvasCapture {
  static Future<void> waitForImages(GlobalKey repaintKey) async {
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null || !boundary.hasSize) {
      throw StateError('Kartu belum siap');
    }
  }
}