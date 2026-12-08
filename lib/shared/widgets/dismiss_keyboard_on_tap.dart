import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'keyboard_dismiss_exclusion.dart';

/// Lepas fokus + sembunyikan IME. Android sering tetap tampil setelah
/// [FocusNode.unfocus] saja.
Future<void> hideSoftKeyboard() async {
  final focus = FocusManager.instance.primaryFocus;
  if (focus != null && focus.hasFocus) {
    focus.unfocus();
  }
  try {
    await SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  } catch (_) {
    // Fail-soft: platform tidak mendukung atau channel gagal.
  }
}

/// Tutup keyboard jika ada fokus, kecuali [globalPosition] ada di dalam subtree
/// widget yang sedang fokus (tap untuk pindah kursor tetap aman), di zona
/// [KeyboardDismissExclusion] (editor Markdown + toolbar), atau di dalam
/// [TextFieldTapRegion] (context menu Paste/Copy/Cut/Select All, selection
/// handles, spell-check popup, autocomplete, dan field teks lain).
void dismissKeyboardIfFocused({Offset? globalPosition, int? viewId}) {
  final focus = FocusManager.instance.primaryFocus;
  if (focus == null || !focus.hasFocus) return;
  if (globalPosition != null) {
    if (_positionHitsFocusNode(globalPosition, focus)) return;
    if (_pointerHitsProtectedTarget(globalPosition, viewId: viewId)) return;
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

bool _pointerHitsProtectedTarget(Offset globalPosition, {int? viewId}) {
  final targetViewId =
      viewId ?? WidgetsBinding.instance.platformDispatcher.implicitView?.viewId;
  if (targetViewId == null) return false;
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(
    result,
    globalPosition,
    targetViewId,
  );
  for (final entry in result.path) {
    final target = entry.target;
    if (target is RenderKeyboardDismissExclusion) {
      return true;
    }
    if (target is RenderTapRegion && target.groupId == EditableText) {
      return true;
    }
  }
  return false;
}

/// True bila pointer di zona [KeyboardDismissExclusion] (footer composer, dll.).
bool pointerHitsKeyboardDismissExclusion(
  Offset globalPosition, {
  int? viewId,
}) {
  final targetViewId =
      viewId ?? WidgetsBinding.instance.platformDispatcher.implicitView?.viewId;
  if (targetViewId == null) return false;
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(
    result,
    globalPosition,
    targetViewId,
  );
  for (final entry in result.path) {
    if (entry.target is RenderKeyboardDismissExclusion) return true;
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
      onPointerDown: (event) => dismissKeyboardIfFocused(
        globalPosition: event.position,
        viewId: event.viewId,
      ),
      child: child,
    );
  }
}