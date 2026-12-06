import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pedigree_view/pedigree_view.dart';

/// Warna pastel 4 kuadran leluhur (ayah-ayah, ayah-ibu, ibu-ayah, ibu-ibu).
abstract final class BejelujorFanLineageColors {
  static const paternalGrandfather = Color(0xFFB8D4E8); // biru muda
  static const paternalGrandmother = Color(0xFFC8E6C9); // hijau muda
  static const maternalGrandfather = Color(0xFFF8BBD0); // merah muda
  static const maternalGrandmother = Color(0xFFFFF9C4); // kuning muda
  static const empty = Color(0xFFF5F5F5);
  static const focal = Color(0xFFFFFFFF);
  static const border = Color(0xFF424242);

  /// Map nomor ahnentafel → warna kuadran.
  static Color forAhnentafel(int n, {required bool occupied}) {
    if (!occupied) return empty;
    if (n <= 1) return focal;
    var tip = n;
    while (tip > 7) {
      tip ~/= 2;
    }
    return switch (tip) {
      2 || 4 => paternalGrandfather,
      5 => paternalGrandmother,
      3 || 6 => maternalGrandfather,
      7 => maternalGrandmother,
      _ => empty,
    };
  }
}

/// Painter bagan leluhur: sektor cincin setengah lingkaran (bukan titik + jari).
class BejelujorFanChartPainter extends CustomPainter {
  BejelujorFanChartPainter({
    required this.layout,
    required this.graph,
    required this.labelStyle,
    required this.metaStyle,
  });

  final PedigreeFanLayout layout;
  final PedigreeGraphData graph;
  final TextStyle labelStyle;
  final TextStyle metaStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = layout.origin;
    final radii = layout.radiiByGeneration;
    if (radii.isEmpty) return;

    final borderPaint = Paint()
      ..color = BejelujorFanLineageColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    // Ring 0 = fokus: setengah lingkaran solid.
    final focusR = radii.first;
    final focusPath = Path()
      ..moveTo(origin.dx - focusR, origin.dy)
      ..arcTo(
        Rect.fromCircle(center: origin, radius: focusR),
        math.pi,
        math.pi,
        false,
      )
      ..close();
    canvas.drawPath(
      focusPath,
      Paint()
        ..color = BejelujorFanLineageColors.focal
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(focusPath, borderPaint);

    final rings = radii.length;
    for (var gen = 1; gen < rings; gen++) {
      final count = 1 << gen;
      final inner = radii[gen - 1];
      final outer = radii[gen];
      for (var i = 0; i < count; i++) {
        final n = count + i;
        final start = -math.pi + i * math.pi / count;
        final sweep = math.pi / count;
        final personId = layout.ahnentafel[n];
        final occupied = personId != null;
        final fill = BejelujorFanLineageColors.forAhnentafel(
          n,
          occupied: occupied,
        );

        final path = _annularSector(origin, inner, outer, start, sweep);
        canvas.drawPath(
          path,
          Paint()
            ..color = fill
            ..style = PaintingStyle.fill,
        );
        canvas.drawPath(path, borderPaint);

        if (personId == null) continue;
        final node = graph.nodeById(personId);
        if (node == null) continue;
        _paintRadialLabel(
          canvas,
          origin: origin,
          midAngle: start + sweep / 2,
          midRadius: (inner + outer) / 2,
          name: node.primaryLabel,
          years: _yearsLine(node),
          maxWidth: math.max(28.0, (outer - inner) * 0.85),
        );
      }
    }

    // Label fokus di pusat.
    final focal = graph.nodeById(layout.focalPersonId);
    if (focal != null) {
      final tp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: focal.primaryLabel,
              style: labelStyle.copyWith(fontWeight: FontWeight.w700),
            ),
            if (_yearsLine(focal) case final y?)
              TextSpan(text: '\n$y', style: metaStyle),
          ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        maxLines: 3,
        ellipsis: '...',
      )..layout(maxWidth: focusR * 1.6);
      tp.paint(
        canvas,
        Offset(origin.dx - tp.width / 2, origin.dy - focusR * 0.55 - tp.height / 2),
      );
    }
  }

  static String? _yearsLine(PedigreeNodeData node) {
    final born = node.birthDateLabel?.trim();
    if (born == null || born.isEmpty) return null;
    final m = RegExp(r'(\d{4})').firstMatch(born);
    return m?.group(1) ?? born;
  }

  static Path _annularSector(
    Offset origin,
    double inner,
    double outer,
    double start,
    double sweep,
  ) {
    final outerRect = Rect.fromCircle(center: origin, radius: outer);
    final innerRect = Rect.fromCircle(center: origin, radius: inner);
    final path = Path()
      ..moveTo(
        origin.dx + math.cos(start) * outer,
        origin.dy + math.sin(start) * outer,
      )
      ..arcTo(outerRect, start, sweep, false)
      ..lineTo(
        origin.dx + math.cos(start + sweep) * inner,
        origin.dy + math.sin(start + sweep) * inner,
      )
      ..arcTo(innerRect, start + sweep, -sweep, false)
      ..close();
    return path;
  }

  void _paintRadialLabel(
    Canvas canvas, {
    required Offset origin,
    required double midAngle,
    required double midRadius,
    required String name,
    required String? years,
    required double maxWidth,
  }) {
    final pos = Offset(
      origin.dx + math.cos(midAngle) * midRadius,
      origin.dy + math.sin(midAngle) * midRadius,
    );
    // Teks tegak lurus ke jari-jari; di kuadran kiri dibalik supaya terbaca.
    var rotation = midAngle + math.pi / 2;
    var flip = false;
    if (midAngle < -math.pi / 2) {
      rotation += math.pi;
      flip = true;
    }

    final tp = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(text: name, style: labelStyle),
          if (years != null) TextSpan(text: '\n$years', style: metaStyle),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 3,
      ellipsis: '...',
    )..layout(maxWidth: maxWidth);

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rotation);
    if (flip) {
      canvas.translate(0, 0);
    }
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant BejelujorFanChartPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.graph != graph ||
        oldDelegate.labelStyle != labelStyle ||
        oldDelegate.metaStyle != metaStyle;
  }
}
