import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../domain/hex_grid.dart';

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
    this.enabled = true,
  });

  final List<String> letters;
  final List<HexCoord> selectedPath;
  final List<HexCoord> flashPath;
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

  @override
  void initState() {
    super.initState();
    _prevLetters = List<String>.from(widget.letters);
  }

  @override
  void dispose() {
    for (final c in _refillAnims.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(MerangkaiHexBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.letters == widget.letters) return;
    _scheduleRefillAnims();
  }

  void _scheduleRefillAnims() {
    if (MediaQuery.disableAnimationsOf(context) ||
        _prevLetters.length != widget.letters.length) {
      _prevLetters = List<String>.from(widget.letters);
      return;
    }
    for (var i = 0; i < widget.letters.length; i++) {
      if (widget.letters[i] == _prevLetters[i]) continue;
      _refillAnims[i]?.dispose();
      final c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 250),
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

  void _updatePath(Offset local, double size) {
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
      } else if (isAdjacent(last, hit) &&
          !path.any((p) => p.r == hit.r && p.c == hit.c)) {
        path.add(hit);
        HapticFeedback.selectionClick();
      } else {
        return;
      }
    }
    widget.onPathChanged(path);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final size = math.min(
          maxW / (math.sqrt(3) * (merangkaiCols + 0.5)),
          maxH / (merangkaiRows * 1.6),
        );
        final boardW = math.sqrt(3) * size * (merangkaiCols + 0.5);
        final boardH = size * 1.5 * (merangkaiRows - 1) + size * 2;
        return Center(
          child: SizedBox(
            width: boardW,
            height: boardH,
            child: GestureDetector(
              onPanStart: widget.enabled
                  ? (d) => _updatePath(d.localPosition, size)
                  : null,
              onPanUpdate: widget.enabled
                  ? (d) => _updatePath(d.localPosition, size)
                  : null,
              onPanEnd: widget.enabled
                  ? (_) {
                      if (widget.selectedPath.isNotEmpty) {
                        widget.onPathCompleted(widget.selectedPath);
                      }
                    }
                  : null,
              child: CustomPaint(
                painter: _HexPainter(
                  letters: widget.letters,
                  prevLetters: _prevLetters,
                  refillProgress: {
                    for (final e in _refillAnims.entries) e.key: e.value.value,
                  },
                  selected: widget.selectedPath,
                  flash: widget.flashPath,
                  size: size,
                  fill: colors.secondary,
                  stroke: colors.border,
                  selectedFill: colors.primary.withValues(alpha: 0.35),
                  flashStroke: colors.primary,
                  textColor: colors.foreground,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HexPainter extends CustomPainter {
  _HexPainter({
    required this.letters,
    required this.prevLetters,
    required this.refillProgress,
    required this.selected,
    required this.flash,
    required this.size,
    required this.fill,
    required this.stroke,
    required this.selectedFill,
    required this.flashStroke,
    required this.textColor,
  });

  final List<String> letters;
  final List<String> prevLetters;
  final Map<int, double> refillProgress;
  final List<HexCoord> selected;
  final List<HexCoord> flash;
  final double size;
  final Color fill;
  final Color stroke;
  final Color selectedFill;
  final Color flashStroke;
  final Color textColor;

  Path _hexPath(Offset center) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 180 * (60 * i - 30);
      final x = center.dx + size * math.cos(angle);
      final y = center.dy + size * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  void _drawLetter(
    Canvas canvas,
    TextPainter tp,
    Offset center,
    String letter, {
    double opacity = 1,
  }) {
    if (letter.isEmpty || opacity <= 0) return;
    tp.text = TextSpan(
      text: letter,
      style: TextStyle(
        color: textColor.withValues(alpha: opacity),
        fontWeight: FontWeight.w700,
        fontSize: size * 0.55,
      ),
    );
    tp.layout();
    tp.paint(
      canvas,
      center - Offset(tp.width / 2, tp.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size sizeBox) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var r = 0; r < merangkaiRows; r++) {
      for (var c = 0; c < merangkaiCols; c++) {
        final center = hexCenter(r, c, size);
        final idx = cellIndex(r, c);
        final letter = idx < letters.length ? letters[idx] : '';
        final isSelected = selected.any((h) => h.r == r && h.c == c);
        final isFlash = flash.any((h) => h.r == r && h.c == c);
        final hex = _hexPath(center);
        canvas.drawPath(
          hex,
          Paint()
            ..color = isSelected ? selectedFill : fill
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(
          hex,
          Paint()
            ..color = isFlash ? flashStroke : stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = isFlash ? 2.5 : 1,
        );
        final t = refillProgress[idx] ?? 1.0;
        if (t < 1.0 && idx < prevLetters.length) {
          _drawLetter(canvas, tp, center, prevLetters[idx]);
          _drawLetter(canvas, tp, center, letter, opacity: t);
        } else {
          _drawLetter(canvas, tp, center, letter);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HexPainter oldDelegate) {
    return oldDelegate.letters != letters ||
        oldDelegate.prevLetters != prevLetters ||
        oldDelegate.refillProgress != refillProgress ||
        oldDelegate.selected != selected ||
        oldDelegate.flash != flash ||
        oldDelegate.size != size;
  }
}