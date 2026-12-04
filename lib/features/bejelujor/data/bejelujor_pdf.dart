import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pedigree_view/pedigree_view.dart';

/// Data siap cetak untuk PDF profil orang (sudah dilokalkan di UI).
class BejelujorPersonProfilePdfInput {
  const BejelujorPersonProfilePdfInput({
    required this.documentTitle,
    required this.personName,
    required this.identityRows,
    required this.parents,
    required this.spouses,
    required this.children,
    required this.events,
    required this.contacts,
    required this.appellations,
    required this.galleryBytes,
    required this.sectionIdentity,
    required this.sectionParents,
    required this.sectionSpouses,
    required this.sectionChildren,
    required this.sectionEvents,
    required this.sectionContacts,
    required this.sectionAppellations,
    required this.sectionGallery,
    required this.emptySection,
  });

  final String documentTitle;
  final String personName;
  final List<({String label, String value})> identityRows;
  final List<String> parents;
  final List<String> spouses;
  final List<String> children;
  final List<({String label, String value})> events;
  final List<({String label, String value})> contacts;
  final List<String> appellations;
  final List<Uint8List> galleryBytes;
  final String sectionIdentity;
  final String sectionParents;
  final String sectionSpouses;
  final String sectionChildren;
  final String sectionEvents;
  final String sectionContacts;
  final String sectionAppellations;
  final String sectionGallery;
  final String emptySection;
}

/// PDF Bejelujor: buku keturunan, bagan leluhur, data personal.
///
/// Font: Noto Sans (OFL). Brand navy + emas untuk chrome dokumen.
class BejelujorPdf {
  BejelujorPdf._();

  static const brandName = 'SambasKu';
  static const brandUrl = 'https://sambasku.com';
  static const brandTagline =
      'Rumah Digital untuk Bahasa dan Budaya Sambas';
  static const watermark = 'Dibuat dengan SambasKu Bejelujor - sambasku.com';

  static const _logoAsset = 'assets/images/logo_sambasku.png';
  static const _regularAsset = 'assets/fonts/NotoSans-Regular.ttf';
  static const _boldAsset = 'assets/fonts/NotoSans-Bold.ttf';

  static final _navy = PdfColor.fromInt(0xFF00205B);
  static final _gold = PdfColor.fromInt(0xFFC9A227);
  static final _ink = PdfColor.fromInt(0xFF1A1A1A);
  static final _muted = PdfColor.fromInt(0xFF5C5C5C);
  static final _rule = PdfColor.fromInt(0xFFD6D0C4);

  static pw.Font? _regular;
  static pw.Font? _bold;
  static pw.MemoryImage? _logo;
  static String? _appVersion;

  static Future<pw.ThemeData> theme() async {
    _regular ??= pw.Font.ttf(await rootBundle.load(_regularAsset));
    _bold ??= pw.Font.ttf(await rootBundle.load(_boldAsset));
    return pw.ThemeData.withFont(base: _regular!, bold: _bold!);
  }

  static Future<pw.MemoryImage> _brandLogo() async {
    _logo ??= pw.MemoryImage(
      (await rootBundle.load(_logoAsset)).buffer.asUint8List(),
    );
    return _logo!;
  }

  /// Versi app untuk footer - pola sama splash `(v{version})`.
  static Future<String> _resolveAppVersion() async {
    if (_appVersion != null) return _appVersion!;
    try {
      final info = await PackageInfo.fromPlatform();
      _appVersion = info.version;
    } catch (_) {
      _appVersion = '';
    }
    return _appVersion!;
  }

  /// Tagline footer = pola splash: `… Sambas (v1.2.3)`.
  static String _splashStyleTagline(String version) {
    if (version.isEmpty) return brandTagline;
    return '$brandTagline (v$version)';
  }

  static pw.Widget _ornamentRule() {
    return pw.Column(
      children: [
        pw.Container(height: 1.2, color: _navy),
        pw.SizedBox(height: 2),
        pw.Container(height: 0.6, color: _gold),
      ],
    );
  }

  /// Ornament pojok kanan atas, opacity rendah (tanpa bingkai halaman).
  static void _paintCornerOrnament(PdfGraphics canvas, PdfPoint size) {
    const inset = 18.0;
    const arm = 52.0;
    final r = size.x - inset;
    final t = size.y - inset;

    final navySoft = PdfColor(_navy.red, _navy.green, _navy.blue, 0.14);
    final goldSoft = PdfColor(_gold.red, _gold.green, _gold.blue, 0.22);

    canvas
      ..setStrokeColor(navySoft)
      ..setLineWidth(1.6)
      ..moveTo(r - arm, t)
      ..lineTo(r, t)
      ..lineTo(r, t - arm)
      ..strokePath();

    canvas
      ..setStrokeColor(goldSoft)
      ..setLineWidth(0.85)
      ..moveTo(r - arm + 8, t - 5)
      ..lineTo(r - 5, t - 5)
      ..lineTo(r - 5, t - arm + 8)
      ..strokePath();

    // aksen titik emas di sudut
    canvas
      ..setFillColor(goldSoft)
      ..drawEllipse(r - 5, t - 5, 1.6, 1.6)
      ..fillPath();
  }

  static pw.PageTheme _pageTheme({
    required PdfPageFormat pageFormat,
    required pw.EdgeInsets margin,
  }) {
    return pw.PageTheme(
      pageFormat: pageFormat,
      margin: margin,
      buildBackground: (_) => pw.FullPage(
        ignoreMargins: true,
        child: pw.CustomPaint(
          size: PdfPoint(pageFormat.width, pageFormat.height),
          painter: (canvas, size) => _paintCornerOrnament(canvas, size),
        ),
      ),
    );
  }

  static pw.Widget _headerBar(pw.MemoryImage logo, {String? title}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.SizedBox(
              width: 40,
              height: 40,
              child: pw.Image(logo, fit: pw.BoxFit.contain),
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    brandName,
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  pw.Text(
                    brandUrl,
                    style: pw.TextStyle(fontSize: 9, color: _muted),
                  ),
                ],
              ),
            ),
            pw.Text(
              'Bejelujor',
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: _gold,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        _ornamentRule(),
        if (title != null && title.isNotEmpty) ...[
          pw.SizedBox(height: 10),
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
        ],
      ],
    );
  }

  static pw.Widget _footerBar(pw.Context context, {required String appVersion}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        _ornamentRule(),
        pw.SizedBox(height: 8),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    brandName,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  pw.SizedBox(height: 1),
                  pw.Text(
                    _splashStyleTagline(appVersion),
                    style: pw.TextStyle(fontSize: 8, color: _muted),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    watermark,
                    style: pw.TextStyle(fontSize: 7, color: _muted),
                  ),
                ],
              ),
            ),
            pw.Text(
              '${context.pageNumber} / ${context.pagesCount}',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static pw.Widget _sectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(width: 3, height: 12, color: _gold),
          pw.SizedBox(width: 8),
          pw.Text(
            title.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
              letterSpacing: 0.6,
            ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(child: pw.Container(height: 0.6, color: _rule)),
        ],
      ),
    );
  }

  static pw.Widget _kvRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontSize: 10, color: _muted),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(fontSize: 10, color: _ink),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _bulletList(List<String> items, String empty) {
    if (items.isEmpty) {
      return pw.Text(
        empty,
        style: pw.TextStyle(fontSize: 10, color: _muted),
      );
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final item in items)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  margin: const pw.EdgeInsets.only(top: 4, right: 8),
                  width: 4,
                  height: 4,
                  decoration: pw.BoxDecoration(
                    color: _gold,
                    shape: pw.BoxShape.circle,
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(
                    item,
                    style: pw.TextStyle(fontSize: 10, color: _ink),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static pw.Widget _personCard({
    required String name,
    required List<({String label, String value})> identityRows,
  }) {
    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _rule, width: 1),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF7F4EC),
              borderRadius: const pw.BorderRadius.only(
                topLeft: pw.Radius.circular(5),
                topRight: pw.Radius.circular(5),
              ),
            ),
            child: pw.Text(
              name,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
          ),
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: pw.Column(
              children: [
                for (final row in identityRows) _kvRow(row.label, row.value),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Markdown Modified Register → PDF multi-halaman A4.
  static Future<Uint8List> descendantBook({
    required String markdown,
    required String title,
  }) async {
    final logo = await _brandLogo();
    final appVersion = await _resolveAppVersion();
    final doc = pw.Document(theme: await theme());
    final blocks = _parseMarkdown(markdown);
    doc.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 42),
        ),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: _headerBar(logo, title: title),
        ),
        footer: (context) => _footerBar(context, appVersion: appVersion),
        build: (_) => [
          for (final b in blocks) ...[
            if (b.isHeading)
              _sectionTitle(b.text)
            else
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                  b.text,
                  style: pw.TextStyle(fontSize: 11, color: _ink),
                ),
              ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// Profil orang: identitas, orang tua, pasangan, anak, peristiwa, kontak, galeri.
  static Future<Uint8List> personProfile(
    BejelujorPersonProfilePdfInput input,
  ) async {
    final logo = await _brandLogo();
    final appVersion = await _resolveAppVersion();
    final doc = pw.Document(theme: await theme());
    doc.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(40, 36, 40, 42),
        ),
        header: (_) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 8),
          child: _headerBar(logo, title: input.documentTitle),
        ),
        footer: (context) => _footerBar(context, appVersion: appVersion),
        build: (_) => [
          _personCard(
            name: input.personName,
            identityRows: input.identityRows,
          ),
          _sectionTitle(input.sectionParents),
          _bulletList(input.parents, input.emptySection),
          _sectionTitle(input.sectionSpouses),
          _bulletList(input.spouses, input.emptySection),
          _sectionTitle(input.sectionChildren),
          _bulletList(input.children, input.emptySection),
          _sectionTitle(input.sectionEvents),
          if (input.events.isEmpty)
            _bulletList(const [], input.emptySection)
          else
            pw.Column(
              children: [
                for (final e in input.events) _kvRow(e.label, e.value),
              ],
            ),
          _sectionTitle(input.sectionContacts),
          if (input.contacts.isEmpty)
            _bulletList(const [], input.emptySection)
          else
            pw.Column(
              children: [
                for (final c in input.contacts) _kvRow(c.label, c.value),
              ],
            ),
          _sectionTitle(input.sectionAppellations),
          _bulletList(input.appellations, input.emptySection),
          if (input.galleryBytes.isNotEmpty) ...[
            _sectionTitle(input.sectionGallery),
            pw.Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final bytes in input.galleryBytes.take(8))
                  pw.Container(
                    width: 110,
                    height: 110,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: _rule),
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    padding: const pw.EdgeInsets.all(3),
                    child: pw.Image(
                      pw.MemoryImage(bytes),
                      fit: pw.BoxFit.cover,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// Bagan leluhur vektor A3 landscape.
  static Future<Uint8List> fanChart({
    required PedigreeFanLayout layout,
    required PedigreeGraphData graph,
    required String title,
  }) async {
    final logo = await _brandLogo();
    final appVersion = await _resolveAppVersion();
    final doc = pw.Document(theme: await theme());
    final bounds = layout.canvasBounds;
    final format = PdfPageFormat.a3.landscape;
    doc.addPage(
      pw.Page(
        pageTheme: _pageTheme(
          pageFormat: format,
          margin: const pw.EdgeInsets.fromLTRB(28, 24, 28, 26),
        ),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _headerBar(logo, title: title),
              pw.SizedBox(height: 10),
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
                              _paintFanSectors(canvas, layout),
                        ),
                        for (final e in layout.centers.entries)
                          pw.Positioned(
                            left: e.value.dx - 36,
                            top: e.value.dy - 10,
                            child: pw.SizedBox(
                              width: 72,
                              child: pw.Text(
                                graph.nodeById(e.key)?.primaryLabel ?? e.key,
                                textAlign: pw.TextAlign.center,
                                maxLines: 2,
                                style: pw.TextStyle(
                                  fontSize:
                                      e.key == layout.focalPersonId ? 9 : 7,
                                  fontWeight: e.key == layout.focalPersonId
                                      ? pw.FontWeight.bold
                                      : pw.FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              pw.SizedBox(height: 8),
              _footerBar(context, appVersion: appVersion),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  static PdfColor _pdfColor(int argb) {
    final a = ((argb >> 24) & 0xff) / 255.0;
    final r = ((argb >> 16) & 0xff) / 255.0;
    final g = ((argb >> 8) & 0xff) / 255.0;
    final b = (argb & 0xff) / 255.0;
    return PdfColor(r, g, b, a);
  }

  static int _lineageArgb(int n, {required bool occupied}) {
    if (!occupied) return 0xFFF5F5F5;
    if (n <= 1) return 0xFFFFFFFF;
    var tip = n;
    while (tip > 7) {
      tip ~/= 2;
    }
    return switch (tip) {
      2 || 4 => 0xFFB8D4E8,
      5 => 0xFFC8E6C9,
      3 || 6 => 0xFFF8BBD0,
      7 => 0xFFFFF9C4,
      _ => 0xFFF5F5F5,
    };
  }

  static void _paintFanSectors(
    PdfGraphics canvas,
    PedigreeFanLayout layout,
  ) {
    final origin = layout.origin;
    final radii = layout.radiiByGeneration;
    if (radii.isEmpty) return;

    void paintSector(
      double inner,
      double outer,
      double start,
      double sweep, {
      required PdfColor fill,
    }) {
      const steps = 14;
      canvas
        ..setFillColor(fill)
        ..setStrokeColor(_pdfColor(0xFF424242))
        ..setLineWidth(0.7);
      final ox = origin.dx;
      final oy = origin.dy;
      for (var i = 0; i <= steps; i++) {
        final a = start + sweep * (i / steps);
        final x = ox + math.cos(a) * outer;
        final y = oy + math.sin(a) * outer;
        if (i == 0) {
          canvas.moveTo(x, y);
        } else {
          canvas.lineTo(x, y);
        }
      }
      for (var i = steps; i >= 0; i--) {
        final a = start + sweep * (i / steps);
        canvas.lineTo(
          ox + math.cos(a) * inner,
          oy + math.sin(a) * inner,
        );
      }
      canvas
        ..closePath()
        ..fillAndStrokePath();
    }

    final focusR = radii.first;
    paintSector(0, focusR, -math.pi, math.pi, fill: _pdfColor(0xFFFFFFFF));

    final rings = radii.length;
    for (var gen = 1; gen < rings; gen++) {
      final count = 1 << gen;
      final inner = radii[gen - 1];
      final outer = radii[gen];
      for (var i = 0; i < count; i++) {
        final n = count + i;
        final start = -math.pi + i * math.pi / count;
        final sweep = math.pi / count;
        final occupied = layout.ahnentafel.containsKey(n);
        paintSector(
          inner,
          outer,
          start,
          sweep,
          fill: _pdfColor(_lineageArgb(n, occupied: occupied)),
        );
      }
    }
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
