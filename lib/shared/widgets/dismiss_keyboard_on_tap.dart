import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'keyboard_dismiss_exclusion.dart';

/// Tutup keyboard jika ada fokus, kecuali [globalPosition] ada di dalam subtree
/// widget yang sedang fokus (tap untuk pindah kursor tetap aman), atau di zona
/// [KeyboardDismissExclusion] (editor Markdown + toolbar).
void dismissKeyboardIfFocused({Offset? globalPosition}) {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null || !focus.hasFocus) return;
  if (globalPosition != null) {
    if (_positionHitsFocusNode(globalPosition, focus)) return;
    if (_pointerHitsDismissExclusion(globalPosition)) return;
  }
  focus.unfocus();
}

bool _positionHitsFocusNode(Offset globalPosition, FocusNode focus) {
  final context = focus.context;
  if (context == null) return false;
  final renderObject = context.findRenderObject();
  if (renderObject is! RenderBox || !renderObject.hasSize) return false;
  final local = renderObject.globalToLocal(globalPosition);
  final result = BoxHitTestResult();
  return renderObject.hitTest(result, position: local);
}

bool _pointerHitsDismissExclusion(Offset globalPosition) {
  final view = WidgetsBinding.instance.platformDispatcher.implicitView;
  if (view == null) return false;
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(
    result,
    globalPosition,
    view.viewId,
  );
  for (final entry in result.path) {
    if (entry.target is RenderKeyboardDismissExclusion) {
      return true;
    }
  }
  return false;
}

/// Tap / pointer di luar field fokus menutup keyboard.
///
/// Dipasang sekali di [MaterialApp.builder]. Area yang bentrok dengan toolbar
/// / chip (editor Markdown, sticker, dll.) pakai [KeyboardDismissExclusion],
/// bukan [enabled] di sini - ancestor root tetap listen kalau hanya nested
/// [DismissKeyboardOnTap].
///
/// [enabled] false hanya mematikan [Listener] pada widget ini (mis. uji / nesting
/// ganda), bukan dismiss global app.
class DismissKeyboardOnTap extends StatelessWidget {
  const DismissKeyboardOnTap({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;

  /// Mematikan listener lokal widget ini saja; opt-out global pakai
  /// [KeyboardDismissExclusion].
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) =>
          dismissKeyboardIfFocused(globalPosition: event.position),
      child: child,
    );
  }
}