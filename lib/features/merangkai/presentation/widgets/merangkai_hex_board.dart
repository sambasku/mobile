import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/haptics/game_sfx.dart';
import '../../domain/hex_grid.dart';
import '../../domain/merangkai_constants.dart';
import '../../domain/merangkai_path_flash.dart';

typedef MerangkaiPathChanged = void Function(List<HexCoord> path);
typedef MerangkaiPathCompleted = void Function(List<HexCoord> path);

class MerangkaiHexBoard extends StatefulWidget {
  const MerangkaiHexBoard({
    super.key,
    required this.letters,
    required this.selectedPath,
    required this.onPathChanged,
    required this.onPathCompleted,
    this.flashPath = const [],
    this.pathFlashKind,
    this.checkingPath = const [],
    this.checking = false,
    this.pinToBottom = false,
    this.enabled = true,
  });

  final List<String> letters;
  final List<HexCoord> selectedPath;
  final List<HexCoord> flashPath;
  final MerangkaiPathFlashKind? pathFlashKind;
  final List<HexCoord> checkingPath;
  final bool checking;
  /// Portrait: anchor bawah (zona jempol), bukan center vertikal.
  final bool pinToBottom;
  final MerangkaiPathChanged onPathChanged;
  final MerangkaiPathCompleted onPathCompleted;
  final bool enabled;

  @override
  State<MerangkaiHexBoard> createState() => _MerangkaiHexBoardState();
}

class _MerangkaiHexBoardState extends State<MerangkaiHexBoard>
    with TickerProviderStateMixin {
  List<String> _prevLetters = [];
  final Map<int, AnimationController> _refillAnims = {};
  Offset? _dragLocal;
  late final AnimationController _checkPulse;

  /// Satu kali jalan per hasil: goyang saat salah, riak hex saat benar.
  late final AnimationController _resultFx;
  List<HexCoord> _burstPath = const [];
  bool _shaking = false;

  @override
  void initState() {
    super.initState();
    _prevLetters = List<String>.from(widget.letters);
    _checkPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _resultFx = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _checkPulse.dispose();
    _resultFx.dispose();
    for (final c in _refillAnims.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(MerangkaiHexBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.letters, widget.letters)) {
      _scheduleRefillAnims();
    }
    _syncCheckPulse(oldWidget.checking);
    if (widget.flashPath.isNotEmpty &&
        !listEquals(oldWidget.flashPath, widget.flashPath)) {
      _playResultFx();
    }
  }

  void _playResultFx() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _shaking = widget.pathFlashKind == MerangkaiPathFlashKind.error;
    _burstPath = _shaking ? const [] : widget.flashPath;
    _resultFx.forward(from: 0);
  }

  void _syncCheckPulse(bool wasChecking) {
    if (!widget.checking) {
      if (wasChecking) {
        _checkPulse.stop();
        _checkPulse.value = 0;
      }
      return;
    }
    if (MediaQuery.disableAnimationsOf(context) || _checkPulse.isAnimating) {
      return;
    }
    _checkPulse.repeat(reverse: true);
  }

  void _scheduleRefillAnims() {
    if (_prevLetters.length != widget.letters.length) {
      _prevLetters = List<String>.from(widget.letters);
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      for (var i = 0; i < widget.letters.length; i++) {
        if (widget.letters[i] != _prevLetters[i]) {
          _prevLetters[i] = widget.letters[i];
        }
      }
      return;
    }
    for (var i = 0; i < widget.letters.length; i++) {
      if (widget.letters[i] == _prevLetters[i]) continue;
      _refillAnims[i]?.dispose();
      final c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
      );
      _refillAnims[i] = c;
      c.addListener(() {
        if (mounted) setState(() {});
      });
      c.forward().whenComplete(() {
        if (!mounted) return;
        if (i < _prevLetters.length) {
          _prevLetters[i] = widget.letters[i];
        }
        _refillAnims.remove(i)?.dispose();
        setState(() {});
      });
    }
  }

  void _updatePath(Offset local, double size, {bool feedback = true}) {
    final prevLen = widget.selectedPath.length;
    final hit = hitTestHex(local, size);
    if (hit == null) return;
    final path = [...widget.selectedPath];
    if (path.isEmpty) {
      path.add(hit);
    } else {
      final last = path.last;
      if (last.r == hit.r && last.c == hit.c) return;
      final backIndex = path.indexWhere((c) => c.r == hit.r && c.c == hit.c);
      if (backIndex >= 0) {
        path.removeRange(backIndex + 1, path.length);
      } else if (path.length >= merangkaiMaxWordLen) {
        return;
      } else if (isAdjacent(last, hit) &&
          !path.any((p) => p.r == hit.r && p.c == hit.c)) {
        path.add(hit);
      } else {
        return;
      }
    }
    if (feedback) {
      if (path.length > prevLen) {
        unawaited(GameSfx.step(path.length));
        if (path.length == 1) {
          AppHaptics.selection();
        } else {
          AppHaptics.light();
        }
      } else if (path.length < prevLen) {
        AppHaptics.selection();
      }
    }
    if (!listEquals(path, widget.selectedPath)) {
      widget.onPathChanged(path);
    }
  }

  void _onPanStart(DragStartDetails d, double size) {
    _dragLocal = d.localPosition;
    _updatePath(d.localPosition, size);
    setState(() {});
  }

  void _onPanUpdate(DragUpdateDetails d, double size) {
    _dragLocal = d.localPosition;
    _updatePath(d.localPosition, size);
    setState(() {});
  }

  void _onPanEnd(double size) {
    _dragLocal = null;
    if (widget.selectedPath.isNotEmpty) {
      widget.onPathCompleted(widget.selectedPath);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final isChecking = widget.checking && widget.checkingPath.isNotEmpty;
    final chain = isChecking
        ? widget.checkingPath
        : widget.selectedPath.isNotEmpty
        ? widget.selectedPath
        : widget.flashPath;
    final dragging = !isChecking && widget.selectedPath.isNotEmpty;
    final errorFlash =
        !isChecking &&
        !dragging &&
        widget.pathFlashKind == MerangkaiPathFlashKind.error &&
        widget.flashPath.isNotEmpty;
    final successFlash =
        !isChecking &&
        !dragging &&
        widget.pathFlashKind == MerangkaiPathFlashKind.success &&
        widget.flashPath.isNotEmpty;

    Color pathLine = errorFlash
        ? colors.destructive.withValues(alpha: 0.9)
        : successFlash
        ? colors.primary.withValues(alpha: 0.85)
        : isChecking
        ? colors.primary.withValues(alpha: 0.75)
        : const Color(0xFFF59E0B).withValues(alpha: 0.38);
    Color pathLineGlow = errorFlash
        ? colors.destructive.withValues(alpha: 0.28)
        : successFlash
        ? colors.primary.withValues(alpha: 0.22)
        : isChecking
        ? colors.primary.withValues(alpha: 0.2)
        : const Color(0xFFF59E0B).withValues(alpha: 0.14);
    Color chainFill = errorFlash
        ? colors.destructive.withValues(alpha: 0.32)
        : successFlash
        ? colors.primary.withValues(alpha: 0.35)
        : isChecking
        ? colors.primary.withValues(alpha: 0.28)
        : colors.primary.withValues(alpha: 0.35);
    final flashStroke = errorFlash ? colors.destructive : colors.primary;

    Widget paintBoard(double pulse) {
      var line = pathLine;
      var glow = pathLineGlow;
      var fill = chainFill;
      if (isChecking && pulse > 0) {
        final scale = 0.55 + 0.45 * pulse;
        line = line.withValues(alpha: (line.a * scale).clamp(0.0, 1.0));
        glow = glow.withValues(alpha: (glow.a * scale).clamp(0.0, 1.0));
        fill = fill.withValues(alpha: (fill.a * (0.7 + 0.3 * pulse)).clamp(0.0, 1.0));
      }

      return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        var size = maxW / (math.sqrt(3) * (merangkaiCols + 0.5));
        if (!widget.pinToBottom) {
          size = math.min(size, maxH / (merangkaiRows * 1.6));
        } else {
          final heightLimited = maxH / (merangkaiRows * 1.6);
          if (size * 1.5 * (merangkaiRows - 1) + size * 2 > maxH) {
            size = heightLimited;
          }
        }
        final boardW = math.sqrt(3) * size * (merangkaiCols + 0.5);
        final boardH = size * 1.5 * (merangkaiRows - 1) + size * 2;
        final board = SizedBox(
          width: boardW,
          height: boardH,
          child: GestureDetector(
            onPanStart: widget.enabled ? (d) => _onPanStart(d, size) : null,
            onPanUpdate: widget.enabled ? (d) => _onPanUpdate(d, size) : null,
            onPanEnd: widget.enabled ? (_) => _onPanEnd(size) : null,
            child: CustomPaint(
              foregroundPainter: _BurstPainter(
                cells: _burstPath,
                animation: _resultFx,
                size: size,
                color: colors.primary,
              ),
              painter: _HexPainter(
                letters: widget.letters,
                prevLetters: _prevLetters,
                refillProgress: {
                  for (final e in _refillAnims.entries) e.key: e.value.value,
                },
                chain: chain,
                flash: dragging ? const [] : widget.flashPath,
                dragTail: dragging ? _dragLocal : null,
                size: size,
                fill: colors.secondary,
                stroke: colors.border,
                chainFill: fill,
                pathLine: line,
                pathLineGlow: glow,
                flashStroke: flashStroke,
                textColor: colors.foreground,
              ),
            ),
          ),
        );
        return widget.pinToBottom
            ? Align(alignment: Alignment.bottomCenter, child: board)
            : Center(child: board);
      },
    );
    }

    final board = isChecking
        ? AnimatedBuilder(
            animation: _checkPulse,
            builder: (context, _) => paintBoard(_checkPulse.value),
          )
        : paintBoard(0);
    return AnimatedBuilder(
      animation: _resultFx,
      builder: (context, child) {
        final t = _resultFx.value;
        final dx = _shaking && _resultFx.isAnimating
            ? math.sin(t * math.pi * 6) * 8 * (1 - t)
            : 0.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: board,
    );
  }
}

Path _hexPathOf(Offset center, double radius) {
  final path = Path();
  for (var i = 0; i < 6; i++) {
    final angle = math.pi / 180 * (60 * i - 30);
    final x = center.dx + radius * math.cos(angle);
    final y = center.dy + radius * math.sin(angle);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  return path..close();
}

/// Riak hex yang melebar lalu hilang, berurutan mengikuti kata yang ditemukan.
class _BurstPainter extends CustomPainter {
  _BurstPainter({
    required this.cells,
    required this.animation,
    required this.size,
    required this.color,
  }) : super(repaint: animation);

  final List<HexCoord> cells;
  final Animation<double> animation;
  final double size;
  final Color color;

  @override
  void paint(Canvas canvas, Size _) {
    if (!animation.isAnimating) return;
    for (var i = 0; i < cells.length; i++) {
      final begin = 0.4 * i / cells.length;
      final t = ((animation.value - begin) / (1 - begin)).clamp(0.0, 1.0);
      if (t == 0) continue;
      canvas.drawPath(
        _hexPathOf(
          hexCenter(cells[i].r, cells[i].c, size),
          size * (1 + 0.55 * Curves.easeOut.transform(t)),
        ),
        Paint()
          ..color = color.withValues(alpha: 0.8 * (1 - t))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - t) + 0.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) =>
      old.cells != cells || old.size != size || old.color != color;
}

class _HexPainter extends CustomPainter {
  _HexPainter({
    required this.letters,
    required this.prevLetters,
    required this.refillProgress,
    required this.chain,
    required this.flash,
    this.dragTail,
    required this.size,
    required this.fill,
    required this.stroke,
    required this.chainFill,
    required this.pathLine,
    required this.pathLineGlow,
    required this.flashStroke,
    required this.textColor,
  });

  final List<String> letters;
  final List<String> prevLetters;
  final Map<int, double> refillProgress;
  final List<HexCoord> chain;
  final List<HexCoord> flash;
  final Offset? dragTail;
  final double size;
  final Color fill;
  final Color stroke;
  final Color chainFill;
  final Color pathLine;
  final Color pathLineGlow;
  final Color flashStroke;
  final Color textColor;

  Path _hexPath(Offset center) => _hexPathOf(center, size);

  void _drawLetter(
    Canvas canvas,
    TextPainter tp,
    Offset center,
    String letter, {
    double opacity = 1,
    double scale = 1,
  }) {
    if (letter.isEmpty || opacity <= 0) return;
    tp.text = TextSpan(
      text: letter,
      style: TextStyle(
        color: textColor.withValues(alpha: opacity),
        fontWeight: FontWeight.w800,
        fontSize: size * 0.64 * scale,
      ),
    );
    tp.layout();
    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height / 2),
    );
  }

  bool _onChain(HexCoord cell) =>
      chain.any((h) => h.r == cell.r && h.c == cell.c);

  void _drawChainLinks(Canvas canvas) {
    if (chain.isEmpty) return;
    final points = <Offset>[
      for (final cell in chain) hexCenter(cell.r, cell.c, size),
    ];
    if (dragTail != null && chain.isNotEmpty) {
      points.add(dragTail!);
    }
    if (points.length < 2) return;

    final link = Path();
    link.moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      link.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(
      link,
      Paint()
        ..color = pathLineGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.16
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      link,
      Paint()
        ..color = pathLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = size * 0.09
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  void paint(Canvas canvas, Size sizeBox) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var r = 0; r < merangkaiRows; r++) {
      for (var c = 0; c < merangkaiCols; c++) {
        final center = hexCenter(r, c, size);
        final onChain = _onChain(HexCoord(r, c));
        canvas.drawPath(
          _hexPath(center),
          Paint()
            ..color = onChain ? chainFill : fill
            ..style = PaintingStyle.fill,
        );
      }
    }
    _drawChainLinks(canvas);
    for (var r = 0; r < merangkaiRows; r++) {
      for (var c = 0; c < merangkaiCols; c++) {
        final center = hexCenter(r, c, size);
        final idx = cellIndex(r, c);
        final letter = idx < letters.length ? letters[idx] : '';
        final onChain = _onChain(HexCoord(r, c));
        final isFlash = flash.any((h) => h.r == r && h.c == c);
        final hex = _hexPath(center);
        canvas.drawPath(
          hex,
          Paint()
            ..color = isFlash ? flashStroke : stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = isFlash ? 2.5 : onChain ? 2 : 1,
        );
        final t = refillProgress[idx] ?? 1.0;
        if (t < 1.0 && idx < prevLetters.length) {
          // Huruf lama memudar, huruf baru jatuh dari atas.
          final eased = Curves.easeOutBack.transform(t);
          _drawLetter(canvas, tp, center, prevLetters[idx], opacity: 1 - t);
          _drawLetter(
            canvas,
            tp,
            center.translate(0, -size * 0.7 * (1 - eased)),
            letter,
            opacity: t,
          );
        } else {
          _drawLetter(canvas, tp, center, letter, scale: onChain ? 1.18 : 1);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HexPainter oldDelegate) {
    return oldDelegate.letters != letters ||
        oldDelegate.prevLetters != prevLetters ||
        oldDelegate.refillProgress != refillProgress ||
        oldDelegate.chain != chain ||
        oldDelegate.flash != flash ||
        oldDelegate.pathLine != pathLine ||
        oldDelegate.flashStroke != flashStroke ||
        oldDelegate.dragTail != dragTail ||
        oldDelegate.size != size;
  }
}