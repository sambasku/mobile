import 'package:flutter/widgets.dart';

import '../layout/pedigree_layout_engine.dart';
import '../layout/pedigree_layout_metrics.dart';
import 'pedigree_rounded_lines.dart';

final _roundedCache = Expando<List<Path>>('pedigreeRoundedPaths');

List<Path> _roundedFor(List<PedigreeSegment> segments) =>
    _roundedCache[segments] ??= pedigreeRoundedPaths(segments);

/// Opacity garis relasi yang tidak sedang dipilih.
const double kPedigreeRelationLineAlpha = 0.55;

/// Opacity garis silsilah orang yang dipilih. Lebih terang dari garis lain.
const double kPedigreeActiveLineAlpha = 1;

class PedigreeEdgesPainter extends CustomPainter {
  PedigreeEdgesPainter({
    required this.segments,
    required this.lineColor,
    required this.dissolvedColor,
    required this.spouseColor,
    this.strokeWidth = kPedigreeEdgeStrokeWidth,
  });

  final List<PedigreeSegment> segments;
  final Color lineColor;

  /// Warna garis pasangan yang sudah bercerai.
  final Color dissolvedColor;

  /// Warna garis pasangan yang masih menikah.
  final Color spouseColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;
    final clip = canvas.getLocalClipBounds().inflate(strokeWidth + 4);
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dissolvedPaint = Paint()
      ..color = dissolvedColor.withValues(alpha: kPedigreeRelationLineAlpha)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final spousePaint = Paint()
      ..color = spouseColor.withValues(alpha: kPedigreeRelationLineAlpha)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paths = _roundedFor(segments);
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (!_segmentIntersects(seg.a, seg.b, clip)) continue;
      final Paint linePaint;
      if (seg.dissolved) {
        linePaint = dissolvedPaint;
      } else if (seg.spouseIds.isNotEmpty) {
        linePaint = spousePaint;
      } else {
        linePaint = paint;
      }
      canvas.drawPath(paths[i], linePaint);
    }
  }

  static bool _segmentIntersects(Offset a, Offset b, Rect clip) {
    final minX = a.dx < b.dx ? a.dx : b.dx;
    final maxX = a.dx > b.dx ? a.dx : b.dx;
    if (maxX < clip.left || minX > clip.right) return false;
    final minY = a.dy < b.dy ? a.dy : b.dy;
    final maxY = a.dy > b.dy ? a.dy : b.dy;
    return maxY >= clip.top && minY <= clip.bottom;
  }

  @override
  bool shouldRepaint(covariant PedigreeEdgesPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.dissolvedColor != dissolvedColor ||
        oldDelegate.spouseColor != spouseColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Garis silsilah orang yang dipilih. Diam, lebih terang dari garis lain.
class PedigreeActiveEdgeFlow extends StatelessWidget {
  const PedigreeActiveEdgeFlow({
    super.key,
    required this.segments,
    required this.ancestorIds,
    required this.descendantIds,
    required this.color,
    required this.dissolvedColor,
    required this.spouseColor,
  });

  final Color color;

  /// Warna garis pasangan yang sudah bercerai.
  final Color dissolvedColor;

  /// Warna garis pasangan yang masih menikah.
  final Color spouseColor;

  final List<PedigreeSegment> segments;

  /// Orang yang dipilih plus semua leluhurnya.
  final Set<String> ancestorIds;

  /// Orang yang dipilih plus semua keturunannya.
  final Set<String> descendantIds;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PedigreeFlowPainter(
        runs: _buildActiveRuns(),
        color: color,
        dissolvedColor: dissolvedColor,
        spouseColor: spouseColor,
      ),
      child: const SizedBox.expand(),
    );
  }

  List<_FlowRun> _buildActiveRuns() {
    final active = [
      for (final seg in segments)
        if (seg.flowsOnLineage(
          ancestorsIncludingSelf: ancestorIds,
          descendantsIncludingSelf: descendantIds,
        ))
          seg,
    ];
    final paths = pedigreeRoundedPaths(active);
    return [
      for (var i = 0; i < active.length; i++)
        _FlowRun.fromSegment(active[i], paths[i]),
    ];
  }
}

class _FlowRun {
  _FlowRun({
    required this.path,
    required this.bounds,
    required this.dissolved,
    required this.spouse,
  });

  factory _FlowRun.fromSegment(PedigreeSegment seg, Path path) {
    return _FlowRun(
      path: path,
      bounds: Rect.fromPoints(seg.a, seg.b),
      dissolved: seg.dissolved,
      spouse: seg.spouseIds.isNotEmpty,
    );
  }

  final Path path;
  final Rect bounds;
  final bool dissolved;
  final bool spouse;
}

class _PedigreeFlowPainter extends CustomPainter {
  _PedigreeFlowPainter({
    required this.runs,
    required this.color,
    required this.dissolvedColor,
    required this.spouseColor,
  });

  final List<_FlowRun> runs;
  final Color color;
  final Color dissolvedColor;
  final Color spouseColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (runs.isEmpty) return;
    final clip = canvas.getLocalClipBounds().inflate(8);
    for (final run in runs) {
      if (!run.bounds.overlaps(clip)) continue;
      final stroke = Paint()
        ..color = _tone(run).withValues(alpha: kPedigreeActiveLineAlpha)
        ..strokeWidth = kPedigreeActiveEdgeStrokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(run.path, stroke);
    }
  }

  Color _tone(_FlowRun run) {
    if (run.dissolved) return dissolvedColor;
    if (run.spouse) return spouseColor;
    return color;
  }

  @override
  bool shouldRepaint(covariant _PedigreeFlowPainter oldDelegate) {
    return oldDelegate.runs != runs ||
        oldDelegate.color != color ||
        oldDelegate.dissolvedColor != dissolvedColor ||
        oldDelegate.spouseColor != spouseColor;
  }
}
