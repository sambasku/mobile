import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pedigree_view/pedigree_view.dart';

/// PDF Bejelujor: buku keturunan (A4) + bagan kipas (A3 landscape).
///
/// Font: Noto Sans (OFL) - Unicode Latin untuk teks Indonesia.
class BejelujorPdf {
  BejelujorPdf._();

  static const watermark = 'Dibuat dengan SambasKu Bejelujur - sambasku.com';

  static const _regularAsset = 'assets/fonts/NotoSans-Regular.ttf';
  static const _boldAsset = 'assets/fonts/NotoSans-Bold.ttf';

  static pw.Font? _regular;
  static pw.Font? _bold;

  /// Muat Noto sekali per proses (cache).
  static Future<pw.ThemeData> theme() async {
    _regular ??= pw.Font.ttf(await rootBundle.load(_regularAsset));
    _bold ??= pw.Font.ttf(await rootBundle.load(_boldAsset));
    return pw.ThemeData.withFont(base: _regular!, bold: _bold!);
  }

  /// Markdown Modified Register → PDF multi-halaman A4.
  static Future<Uint8List> descendantBook({
    required String markdown,
    required String title,
  }) async {
    final doc = pw.Document(theme: await theme());
    final blocks = _parseMarkdown(markdown);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(48, 48, 48, 56),
        footer: (_) => pw.Text(
          watermark,
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
        ),
        build: (_) => [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 16),
          for (final b in blocks) ...[
            if (b.isHeading)
              pw.Padding(
                padding: const pw.EdgeInsets.only(top: 12, bottom: 6),
                child: pw.Text(
                  b.text,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              )
            else
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(b.text, style: const pw.TextStyle(fontSize: 11)),
              ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// Fan chart vektor A3 landscape.
  static Future<Uint8List> fanChart({
    required PedigreeFanLayout layout,
    required PedigreeGraphData graph,
    required String title,
  }) async {
    final doc = pw.Document(theme: await theme());
    final bounds = layout.canvasBounds;
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a3.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (_) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Expanded(
                child: pw.FittedBox(
                  child: pw.SizedBox(
                    width: bounds.width,
                    height: bounds.height,
                    child: pw.Stack(
                      children: [
                        pw.CustomPaint(
                          size: PdfPoint(bounds.width, bounds.height),
                          painter: (canvas, size) =>
                              _paintFanGuides(canvas, layout),
                        ),
                        for (final e in layout.centers.entries)
                          pw.Positioned(
                            left: e.value.dx - 36,
                            top: e.value.dy - 8,
                            child: pw.SizedBox(
                              width: 72,
                              child: pw.Column(
                                children: [
                                  pw.Container(
                                    width: e.key == layout.focalPersonId
                                        ? 12
                                        : 8,
                                    height: e.key == layout.focalPersonId
                                        ? 12
                                        : 8,
                                    decoration: const pw.BoxDecoration(
                                      color: PdfColors.blue800,
                                      shape: pw.BoxShape.circle,
                                    ),
                                  ),
                                  pw.SizedBox(height: 2),
                                  pw.Text(
                                    graph.nodeById(e.key)?.primaryLabel ??
                                        e.key,
                                    textAlign: pw.TextAlign.center,
                                    maxLines: 2,
                                    style: const pw.TextStyle(fontSize: 7),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                watermark,
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey600,
                ),
              ),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  static void _paintFanGuides(PdfGraphics canvas, PedigreeFanLayout layout) {
    final origin = layout.origin;
    canvas
      ..setStrokeColor(PdfColors.grey400)
      ..setLineWidth(0.6);
    for (final r in layout.radiiByGeneration) {
      const steps = 36;
      for (var i = 0; i < steps; i++) {
        final a0 = -math.pi + i * math.pi / steps;
        final a1 = -math.pi + (i + 1) * math.pi / steps;
        canvas.drawLine(
          origin.dx + math.cos(a0) * r,
          origin.dy + math.sin(a0) * r,
          origin.dx + math.cos(a1) * r,
          origin.dy + math.sin(a1) * r,
        );
      }
      canvas.strokePath();
    }

    canvas
      ..setStrokeColor(PdfColors.blueGrey)
      ..setLineWidth(0.45);
    for (final entry in layout.ahnentafel.entries) {
      final c = layout.centers[entry.value];
      if (c == null) continue;
      canvas.drawLine(origin.dx, origin.dy, c.dx, c.dy);
    }
    canvas.strokePath();
  }

  static List<({bool isHeading, String text})> _parseMarkdown(String md) {
    final out = <({bool isHeading, String text})>[];
    for (final raw in md.split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) continue;
      if (line.startsWith('# ')) {
        out.add((isHeading: true, text: line.substring(2).trim()));
      } else if (line.startsWith('## ')) {
        out.add((isHeading: true, text: line.substring(3).trim()));
      } else if (line.startsWith('- ')) {
        out.add((isHeading: false, text: '- ${line.substring(2).trim()}'));
      } else {
        out.add((isHeading: false, text: line.trim()));
      }
    }
    return out;
  }
}
