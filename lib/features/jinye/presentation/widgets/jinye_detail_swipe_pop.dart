import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/smooth_audio_progress_bar.dart';

/// Ambang swipe kanan = pop di detail Jinye.
class JinyeDetailSwipePopTracker {
  static const slop = 18.0;
  static const distanceThreshold = 52.0;
  static const velocityThreshold = 200.0;

  double dx = 0;
  double dy = 0;
  bool _lockedVertical = false;
  bool _lockedHorizontal = false;

  void reset() {
    dx = 0;
    dy = 0;
    _lockedVertical = false;
    _lockedHorizontal = false;
  }

  void applyDelta({required double dx, required double dy}) {
    if (dx == 0 && dy == 0) return;
    this.dx += dx;
    this.dy += dy;
    if (_lockedVertical || _lockedHorizontal) return;
    if (this.dx.abs() < slop && this.dy.abs() < slop) return;
    if (this.dy.abs() > this.dx.abs()) {
      _lockedVertical = true;
    } else {
      _lockedHorizontal = true;
    }
  }

  bool shouldPop({required double velocityDx, required bool blocked}) {
    if (blocked || _lockedVertical || !_lockedHorizontal) return false;
    if (dx <= 0) return false;
    if (dx >= distanceThreshold) return true;
    return velocityDx >= velocityThreshold;
  }
}

/// Swipe kanan di seluruh halaman detail Jinye = [onPop].
///
/// [Listener] supaya ListView / seek audio tetap dapat gesture.
/// Route di bawah sheet atau preview tidak di-pop.
class JinyeDetailSwipePop extends StatefulWidget {
  const JinyeDetailSwipePop({
    super.key,
    required this.child,
    required this.onPop,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback onPop;
  final bool enabled;

  @override
  State<JinyeDetailSwipePop> createState() => _JinyeDetailSwipePopState();
}

class _JinyeDetailSwipePopState extends State<JinyeDetailSwipePop> {
  final JinyeDetailSwipePopTracker _tracker = JinyeDetailSwipePopTracker();
  VelocityTracker? _velocity;
  int _activePointers = 0;
  bool _startedOnSeekBar = false;
  bool _horizontalConsumed = false;
  double? _horizontalPixelsAtStart;

  @override
  void didUpdateWidget(covariant JinyeDetailSwipePop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _resetGesture();
  }

  void _resetGesture() {
    _tracker.reset();
    _velocity = null;
    _startedOnSeekBar = false;
    _horizontalConsumed = false;
    _horizontalPixelsAtStart = null;
  }

  bool _routeIsCurrent() {
    final route = ModalRoute.of(context);
    return route == null || route.isCurrent;
  }

  bool _pointerHitsSeekBar(Offset global) {
    var hit = false;
    void visit(Element element) {
      if (hit) return;
      if (element.widget is SmoothAudioProgressBar) {
        final render = element.renderObject;
        if (render is RenderBox && render.hasSize) {
          final local = render.globalToLocal(global);
          if ((Offset.zero & render.size).contains(local)) {
            hit = true;
            return;
          }
        }
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return hit;
  }

  bool _horizontalScrollableCanRetreat(Offset global) {
    var can = false;
    void visit(Element element) {
      if (can) return;
      if (element is StatefulElement && element.state is ScrollableState) {
        final scrollable = element.state as ScrollableState;
        final position = scrollable.position;
        if (position.axis == Axis.horizontal && position.pixels > 0.5) {
          final render = scrollable.context.findRenderObject();
          if (render is RenderBox && render.hasSize) {
            final local = render.globalToLocal(global);
            if ((Offset.zero & render.size).contains(local)) {
              can = true;
              return;
            }
          }
        }
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return can;
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.horizontal) return false;
    _horizontalPixelsAtStart ??= notification.metrics.pixels;
    if ((notification.metrics.pixels - _horizontalPixelsAtStart!).abs() > 0.5) {
      _horizontalConsumed = true;
    }
    return false;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (!widget.enabled) return;
    _activePointers++;
    if (_activePointers >= 2) {
      _resetGesture();
      return;
    }
    _resetGesture();
    _velocity = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.position);
    _startedOnSeekBar = _pointerHitsSeekBar(event.position);
    _horizontalConsumed = _horizontalScrollableCanRetreat(event.position);
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!widget.enabled || _activePointers != 1) return;
    _velocity?.addPosition(event.timeStamp, event.position);
    _tracker.applyDelta(dx: event.delta.dx, dy: event.delta.dy);
  }

  void _onPointerUpOrCancel(PointerEvent event, {required bool cancelled}) {
    if (_activePointers <= 0) return;
    final last = _activePointers == 1;
    _activePointers--;
    if (!last) return;
    _velocity?.addPosition(event.timeStamp, event.position);
    final velocityDx = _velocity?.getVelocity().pixelsPerSecond.dx ?? 0;
    final blocked =
        cancelled ||
        !widget.enabled ||
        !_routeIsCurrent() ||
        _startedOnSeekBar ||
        _horizontalConsumed;
    final pop = _tracker.shouldPop(velocityDx: velocityDx, blocked: blocked);
    _resetGesture();
    if (pop) widget.onPop();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: (e) => _onPointerUpOrCancel(e, cancelled: false),
        onPointerCancel: (e) => _onPointerUpOrCancel(e, cancelled: true),
        child: widget.child,
      ),
    );
  }
}
