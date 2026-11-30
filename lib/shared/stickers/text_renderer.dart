import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

/// Nama font. Harus sama dengan `family` di `pubspec.yaml`.
const kTextFontFamily = 'Anton';

/// Sisi stiker keluaran (persegi), selaras dengan kompresi WebP 512 di sheet.
const kTextCanvasSize = 512.0;

const _kPadding = 24.0;
const _kMaxFontSize = 120.0;
const _kMinFontSize = 18.0;
const _kFontStep = 4.0;
const _kStrokeRatio = 0.12;

/// Warna bawaan: teks putih, border hitam.
const kTextDefaultTextColor = ui.Color(0xFFFFFFFF);
const kTextDefaultBorderColor = ui.Color(0xFF000000);

/// Skala ukuran huruf 0..1 (0 = terkecil, 1 = terbesar). Slider di editor
/// memakai skala ini; ukuran pikselnya lewat [textFontSizeForScale].
const kTextDefaultFontScale = 0.55;

/// Ukuran huruf (px di kanvas 512) untuk [scale] 0..1.
double textFontSizeForScale(double scale) =>
    _kMinFontSize + (_kMaxFontSize - _kMinFontSize) * scale.clamp(0.0, 1.0);

/// Rata horizontal satu baris teks. Default: [center].
enum TextLineAlign {
  left(TextAlign.left),
  center(TextAlign.center),
  right(TextAlign.right);

  const TextLineAlign(this.textAlign);

  final TextAlign textAlign;
}

/// Satu baris teks beserta gayanya. Baris atas dan bawah masing-masing
/// punya [TextLine] sendiri, jadi teks, rata, ukuran, posisi vertikal,
/// dan warna independen.
@immutable
class TextLine {
  const TextLine({
    this.text = '',
    this.align = TextLineAlign.center,
    this.fontScale = kTextDefaultFontScale,
    this.verticalScale = 0,
    this.textColor = kTextDefaultTextColor,
    this.borderColor = kTextDefaultBorderColor,
  });

  final String text;
  final TextLineAlign align;

  /// 0..1, lihat [textFontSizeForScale].
  final double fontScale;

  /// 0..1. 0 nempel tepi luar zona baris. 1 sejauh mungkin ke garis tengah,
  /// masih di setengah kanvas baris itu.
  final double verticalScale;
  final ui.Color textColor;
  final ui.Color borderColor;

  TextLine copyWith({
    String? text,
    TextLineAlign? align,
    double? fontScale,
    double? verticalScale,
    ui.Color? textColor,
    ui.Color? borderColor,
  }) => TextLine(
    text: text ?? this.text,
    align: align ?? this.align,
    fontScale: fontScale ?? this.fontScale,
    verticalScale: verticalScale ?? this.verticalScale,
    textColor: textColor ?? this.textColor,
    borderColor: borderColor ?? this.borderColor,
  );

  @override
  bool operator ==(Object other) =>
      other is TextLine &&
      other.text == text &&
      other.align == align &&
      other.fontScale == fontScale &&
      other.verticalScale == verticalScale &&
      other.textColor == textColor &&
      other.borderColor == borderColor;

  @override
  int get hashCode => Object.hash(
    text,
    align,
    fontScale,
    verticalScale,
    textColor,
    borderColor,
  );
}

/// Preset cepat untuk teks dan border. Label tampil lewat l10n di UI.
/// Warna lain dipilih bebas lewat color picker.
enum TextColorPreset {
  white(ui.Color(0xFFFFFFFF)),
  black(ui.Color(0xFF000000)),
  yellow(ui.Color(0xFFFFD60A)),
  red(ui.Color(0xFFE53935)),
  blue(ui.Color(0xFF1E88E5));

  const TextColorPreset(this.value);

  final ui.Color value;
}

/// Ukuran font terbesar yang muat di [maxWidth] x [maxHeight].
/// Turun bertahap; mentok di [_kMinFontSize] walau tetap tidak muat.
double fitTextFontSize({
  required String text,
  required double maxWidth,
  required double maxHeight,
}) {
  var size = _kMaxFontSize;
  while (size > _kMinFontSize) {
    final painter = _textPainter(
      text,
      size,
      maxWidth,
      color: const ui.Color(0xFFFFFFFF),
    );
    if (painter.width <= maxWidth && painter.height <= maxHeight) return size;
    size -= _kFontStep;
  }
  return _kMinFontSize;
}

/// Render [baseFile] (persegi) + teks [top] dan [bottom] ke PNG 512x512 di
/// [outFile]. Baris dengan teks kosong dilewati. Berjalan di luar layar,
/// tanpa RepaintBoundary.
Future<File> renderTextImage({
  required File baseFile,
  required TextLine top,
  required TextLine bottom,
  required File outFile,
}) async {
  final codec = await ui.instantiateImageCodec(await baseFile.readAsBytes());
  final frame = await codec.getNextFrame();
  final image = frame.image;

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawImageRect(
    image,
    ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    const ui.Rect.fromLTWH(0, 0, kTextCanvasSize, kTextCanvasSize),
    ui.Paint()..filterQuality = ui.FilterQuality.high,
  );
  paintTextLines(canvas, top: top, bottom: bottom);

  final picture = recorder.endRecording();
  final output = await picture.toImage(
    kTextCanvasSize.toInt(),
    kTextCanvasSize.toInt(),
  );
  final data = await output.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  output.dispose();
  picture.dispose();

  if (data == null) {
    throw StateError('Gagal mengubah teks menjadi PNG');
  }
  await outFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
  return outFile;
}

/// Gambar baris atas dan bawah di kanvas ruang 512x512 ([kTextCanvasSize]).
/// Dipakai render akhir DAN preview editor (canvas di-scale), jadi tampilan
/// preview dan hasil simpan selalu sama.
void paintTextLines(
  ui.Canvas canvas, {
  required TextLine top,
  required TextLine bottom,
}) {
  _drawTextLine(canvas, top, atTop: true);
  _drawTextLine(canvas, bottom, atTop: false);
}

TextPainter _textPainter(
  String text,
  double fontSize,
  double maxWidth, {
  TextAlign align = TextAlign.center,
  ui.Paint? foreground,
  ui.Color? color,
}) {
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: kTextFontFamily,
        fontSize: fontSize,
        height: 1.0,
        foreground: foreground,
        color: foreground == null ? color : null,
      ),
    ),
    textAlign: align,
    textDirection: TextDirection.ltr,
    // minWidth = maxWidth: lebar paragraf dikunci penuh, kalau tidak TextPainter
    // memakai lebar isi teks dan textAlign (kiri/tengah/kanan) tidak berefek.
  )..layout(minWidth: maxWidth, maxWidth: maxWidth);
}

void _drawTextLine(ui.Canvas canvas, TextLine line, {required bool atTop}) {
  final text = line.text.trim().toUpperCase();
  if (text.isEmpty) return;

  const maxWidth = kTextCanvasSize - _kPadding * 2;
  const zoneHeight = kTextCanvasSize / 2 - _kPadding;
  const maxHeight = zoneHeight;
  // Ukuran pilihan user, tapi tidak melebihi yang muat di zona teks.
  final fit = fitTextFontSize(
    text: text,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
  );
  final size = textFontSizeForScale(line.fontScale)
      .clamp(_kMinFontSize, fit)
      .toDouble();

  // Outline dulu, lalu isi di atasnya: teks berwarna dengan garis tepi berwarna.
  final stroke = _textPainter(
    text,
    size,
    maxWidth,
    align: line.align.textAlign,
    foreground: ui.Paint()
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = size * _kStrokeRatio
      ..strokeJoin = ui.StrokeJoin.round
      ..color = line.borderColor,
  );
  final fill = _textPainter(
    text,
    size,
    maxWidth,
    align: line.align.textAlign,
    color: line.textColor,
  );

  final travel = (zoneHeight - fill.height).clamp(0.0, zoneHeight);
  final inset = travel * line.verticalScale.clamp(0.0, 1.0);
  final dy = atTop
      ? _kPadding + inset
      : kTextCanvasSize - _kPadding - fill.height - inset;
  final offset = ui.Offset(_kPadding, dy);
  stroke.paint(canvas, offset);
  fill.paint(canvas, offset);
}
