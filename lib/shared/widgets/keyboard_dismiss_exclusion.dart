import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Sub-tree ini tidak memicu dismiss global keyboard (toolbar editor, dll.).
class KeyboardDismissExclusion extends SingleChildRenderObjectWidget {
  const KeyboardDismissExclusion({super.key, required Widget child})
      : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderKeyboardDismissExclusion();
}

/// Marker hit-test untuk [dismissKeyboardIfFocused].
class RenderKeyboardDismissExclusion extends RenderProxyBox {}