import 'package:material_ui/material_ui.dart';

/// Ambang + state tarik-turun dismiss (mirror Jinye circle viewer).
///
/// Pakai lewat [PullDownDismissible], atau wire manual di Listener induk
/// (Jinye) lewat [applyDelta] / [finish].
class PullDownDismissTracker {
  static const slop = 18.0;
  static const closeThreshold = 72.0;
  static const clampMax = 420.0;

  double pullDy = 0;
  double _slopRemainder = 0;

  static double opacityFor(double pullDy) =>
      (1 - (pullDy / 360)).clamp(0.4, 1.0);

  /// Terapkan delta vertikal. Return `true` kalau [pullDy] berubah.
  bool applyDelta({
    required double dy,
    required bool enabled,
    int activePointers = 1,
  }) {
    if (!enabled || activePointers != 1) return false;
    if (dy == 0) return false;
    if (pullDy == 0) {
      if (dy <= 0) {
        _slopRemainder = 0;
        return false;
      }
      _slopRemainder += dy;
      if (_slopRemainder < slop) return false;
      final firstPull = _slopRemainder;
      _slopRemainder = 0;
      pullDy = firstPull.clamp(0.0, clampMax);
      return true;
    }
    final next = (pullDy + dy).clamp(0.0, clampMax);
    if (next == pullDy) return false;
    pullDy = next;
    return true;
  }

  void clearSlop() => _slopRemainder = 0;

  void reset() {
    pullDy = 0;
    _slopRemainder = 0;
  }

  /// Lepas gesture. `true` = caller harus dismiss.
  bool finish({required bool blocked}) {
    if (blocked) {
      reset();
      return false;
    }
    if (pullDy > closeThreshold) {
      return true;
    }
    reset();
    return false;
  }
}

/// Bungkus konten fullscreen: slide down → [onDismiss].
///
/// [Listener] (bukan VerticalDrag) supaya pinch InteractiveViewer tidak
/// kalah arena. Multi-pointer / [enabled] false = tidak tarik.
class PullDownDismissible extends StatefulWidget {
  const PullDownDismissible({
    super.key,
    required this.child,
    required this.onDismiss,
    this.enabled = true,
    this.shouldHandlePointer,
    this.applyVisualEffects = true,
    this.onPullChanged,
  });

  final Widget child;
  final VoidCallback onDismiss;
  final bool enabled;

  /// Kalau return false, pointer event diabaikan (mis. zona keyboard Jinye).
  final bool Function(Offset position, {required int viewId})?
  shouldHandlePointer;

  /// `false` = hanya track + [onPullChanged]; parent yang transform (Jinye).
  final bool applyVisualEffects;

  final ValueChanged<double>? onPullChanged;

  @override
  State<PullDownDismissible> createState() => _PullDownDismissibleState();
}

class _PullDownDismissibleState extends State<PullDownDismissible> {
  final PullDownDismissTracker _tracker = PullDownDismissTracker();
  int _activePointers = 0;

  bool _allowPointer(PointerEvent event) {
    final gate = widget.shouldHandlePointer;
    if (gate == null) return true;
    return gate(event.position, viewId: event.viewId);
  }

  void _notifyPull() => widget.onPullChanged?.call(_tracker.pullDy);

  void _onPointerDown(PointerDownEvent event) {
    if (!_allowPointer(event)) return;
    _activePointers++;
    if (_activePointers >= 2) {
      _tracker.clearSlop();
    }
  }

  void _onPointerUpOrCancel() {
    if (_activePointers <= 0) return;
    final willBeEmpty = _activePointers == 1;
    _activePointers--;
    _tracker.clearSlop();
    if (!willBeEmpty) return;
    final dismiss = _tracker.finish(blocked: !widget.enabled);
    if (dismiss) {
      widget.onDismiss();
      return;
    }
    if (mounted) {
      setState(() {});
      _notifyPull();
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_allowPointer(event)) return;
    final changed = _tracker.applyDelta(
      dy: event.delta.dy,
      enabled: widget.enabled,
      activePointers: _activePointers,
    );
    if (!changed) return;
    setState(() {});
    _notifyPull();
  }

  @override
  void didUpdateWidget(covariant PullDownDismissible oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _tracker.pullDy > 0) {
      _tracker.reset();
      _notifyPull();
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.applyVisualEffects
        ? Transform.translate(
            offset: Offset(0, _tracker.pullDy),
            child: Opacity(
              opacity: PullDownDismissTracker.opacityFor(_tracker.pullDy),
              child: widget.child,
            ),
          )
        : widget.child;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      onPointerUp: (_) => _onPointerUpOrCancel(),
      onPointerCancel: (_) => _onPointerUpOrCancel(),
      onPointerMove: _onPointerMove,
      child: child,
    );
  }
}
