import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/stickers/text_renderer.dart';

Future<File> _writeSquareBase(Directory dir) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    const ui.Rect.fromLTWH(0, 0, 100, 100),
    ui.Paint()..color = const ui.Color(0xFF336699),
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(100, 100);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('${dir.path}/base.png');
  await file.writeAsBytes(data!.buffer.asUint8List());
  return file;
}

/// Render lalu kembalikan RGBA 512x512.
Future<Uint8List> _renderRgba(
  File base,
  Directory dir,
  String name, {
  TextLine top = const TextLine(),
  TextLine bottom = const TextLine(),
}) async {
  final out = await renderTextImage(
    baseFile: base,
    top: top,
    bottom: bottom,
    outFile: File('${dir.path}/$name.png'),
  );
  final codec = await ui.instantiateImageCodec(await out.readAsBytes());
  final frame = await codec.getNextFrame();
  expect(frame.image.width, 512);
  expect(frame.image.height, 512);
  final rgba = (await frame.image.toByteData(
    format: ui.ImageByteFormat.rawRgba,
  ))!.buffer.asUint8List();
  frame.image.dispose();
  codec.dispose();
  return rgba;
}

/// Jumlah piksel yang lolos [match] pada baris y di [yMin, yMax), plus titik
/// berat horizontal dan vertikalnya.
({int n, double cx, double cy}) _scan(
  Uint8List rgba,
  bool Function(int r, int g, int b) match, {
  int yMin = 0,
  int yMax = 512,
}) {
  var n = 0, sumX = 0, sumY = 0;
  for (var y = yMin; y < yMax; y++) {
    for (var x = 0; x < 512; x++) {
      final i = (y * 512 + x) * 4;
      if (match(rgba[i], rgba[i + 1], rgba[i + 2])) {
        n++;
        sumX += x;
        sumY += y;
      }
    }
  }
  return (n: n, cx: n == 0 ? 0 : sumX / n, cy: n == 0 ? 0 : sumY / n);
}

bool _isMagenta(int r, int g, int b) => r > 200 && g < 80 && b > 200;
bool _isCyan(int r, int g, int b) => r < 80 && g > 200 && b > 200;

const _magenta = ui.Color(0xFFFF00FF);
const _cyan = ui.Color(0xFF00FFFF);

void main() {
  // flutter_test memakai font Ahem (blok) secara default. Muat Anton supaya
  // pengukuran dan hasil render memakai font yang sama dengan aplikasi.
  setUpAll(() async {
    final bytes = File('assets/fonts/Anton-Regular.ttf').readAsBytesSync();
    await ui.loadFontFromList(bytes, fontFamily: kTextFontFamily);
  });

  group('fitTextFontSize', () {
    test('teks pendek memakai ukuran maksimal yang muat', () {
      final size = fitTextFontSize(text: 'OK', maxWidth: 488, maxHeight: 244);
      expect(size, greaterThan(40));
      expect(size, lessThanOrEqualTo(120));
    });

    test('teks panjang menghasilkan ukuran lebih kecil', () {
      final short = fitTextFontSize(text: 'HAI', maxWidth: 488, maxHeight: 244);
      final long = fitTextFontSize(
        text: 'KAMU SUDAH MAKAN SIANG BELUM HARI INI',
        maxWidth: 488,
        maxHeight: 244,
      );
      expect(long, lessThan(short));
    });

    test('tidak pernah turun di bawah ukuran minimum', () {
      final size = fitTextFontSize(
        text: 'SANGAT SANGAT PANJANG ' * 40,
        maxWidth: 488,
        maxHeight: 244,
      );
      expect(size, 18);
    });
  });

  group('renderTextImage', () {
    testWidgets('menghasilkan PNG 512x512 dengan dan tanpa teks', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final dir = Directory.systemTemp.createTempSync('text_render_test');
        addTearDown(() => dir.deleteSync(recursive: true));
        final base = await _writeSquareBase(dir);

        // _renderRgba sudah memastikan ukuran 512x512.
        await _renderRgba(
          base,
          dir,
          'with_text',
          top: const TextLine(text: 'atas'),
          bottom: const TextLine(text: 'bawah'),
        );
        await _renderRgba(base, dir, 'empty', top: const TextLine(text: '  '));
      });
    });

    testWidgets('warna teks dan border pilihan user ikut dirender', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final dir = Directory.systemTemp.createTempSync('text_color_test');
        addTearDown(() => dir.deleteSync(recursive: true));
        // Base 0x336699 (b=153) tidak lolos ambang biru di bawah.
        final base = await _writeSquareBase(dir);
        final rgba = await _renderRgba(
          base,
          dir,
          'color',
          top: TextLine(
            text: 'MEME',
            textColor: TextColorPreset.red.value,
            borderColor: TextColorPreset.blue.value,
          ),
        );
        expect(
          _scan(rgba, (r, g, b) => r > 200 && g < 80 && b < 80).n,
          greaterThan(0),
        );
        expect(
          _scan(rgba, (r, g, b) => b > 200 && r < 80 && g < 160).n,
          greaterThan(0),
        );
      });
    });
  });

  group('TextLine', () {
    test('default: rata tengah, putih berborder hitam', () {
      const line = TextLine();
      expect(line.align, TextLineAlign.center);
      expect(line.textColor, kTextDefaultTextColor);
      expect(line.borderColor, kTextDefaultBorderColor);
      expect(line.fontScale, kTextDefaultFontScale);
      expect(line.verticalScale, 0);
    });

    test('copyWith dan kesetaraan nilai', () {
      const a = TextLine(text: 'HAI');
      expect(a.copyWith(align: TextLineAlign.left).align, TextLineAlign.left);
      expect(a.copyWith(), a);
      expect(a.copyWith(text: 'LAIN'), isNot(a));
    });

    test('textFontSizeForScale memetakan 0..1 ke 18..120', () {
      expect(textFontSizeForScale(0), 18);
      expect(textFontSizeForScale(1), 120);
      expect(textFontSizeForScale(-1), 18);
      expect(textFontSizeForScale(2), 120);
    });
  });

  group('atas dan bawah independen', () {
    testWidgets('warna dan ukuran tiap baris tidak saling pengaruh', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final dir = Directory.systemTemp.createTempSync('text_indep_test');
        addTearDown(() => dir.deleteSync(recursive: true));
        final base = await _writeSquareBase(dir);

        final rgba = await _renderRgba(
          base,
          dir,
          'indep',
          top: const TextLine(
            text: 'HAI',
            fontScale: 0.1,
            textColor: _magenta,
            borderColor: _magenta,
          ),
          bottom: const TextLine(
            text: 'HAI',
            fontScale: 0.9,
            textColor: _cyan,
            borderColor: _cyan,
          ),
        );

        final topMagenta = _scan(rgba, _isMagenta, yMax: 256);
        final topCyan = _scan(rgba, _isCyan, yMax: 256);
        final bottomMagenta = _scan(rgba, _isMagenta, yMin: 256);
        final bottomCyan = _scan(rgba, _isCyan, yMin: 256);

        // Warna tiap baris hanya muncul di zonanya.
        expect(topMagenta.n, greaterThan(0));
        expect(topCyan.n, 0);
        expect(bottomCyan.n, greaterThan(0));
        expect(bottomMagenta.n, 0);
        // Ukuran independen: bawah (0.9) jauh lebih besar dari atas (0.1).
        expect(bottomCyan.n, greaterThan(topMagenta.n * 4));
      });
    });

    testWidgets('rata horizontal tiap baris independen', (tester) async {
      await tester.runAsync(() async {
        final dir = Directory.systemTemp.createTempSync('text_align_test');
        addTearDown(() => dir.deleteSync(recursive: true));
        final base = await _writeSquareBase(dir);

        TextLine line(TextLineAlign a, ui.Color c) => TextLine(
          text: 'HAI',
          fontScale: 0.3,
          align: a,
          textColor: c,
          borderColor: c,
        );

        // Atas rata kiri (magenta), bawah rata kanan (cyan).
        final mixed = await _renderRgba(
          base,
          dir,
          'align_mixed',
          top: line(TextLineAlign.left, _magenta),
          bottom: line(TextLineAlign.right, _cyan),
        );
        expect(_scan(mixed, _isMagenta, yMax: 256).cx, lessThan(170));
        expect(_scan(mixed, _isCyan, yMin: 256).cx, greaterThan(340));

        // Default (center): titik berat di tengah kanvas.
        final centered = await _renderRgba(
          base,
          dir,
          'align_center',
          top: line(TextLineAlign.center, _magenta),
        );
        expect(_scan(centered, _isMagenta).cx, closeTo(256, 12));
      });
    });

    testWidgets('posisi vertikal menggeser baris ke arah tengah', (
      tester,
    ) async {
      await tester.runAsync(() async {
        final dir = Directory.systemTemp.createTempSync('text_vpos_test');
        addTearDown(() => dir.deleteSync(recursive: true));
        final base = await _writeSquareBase(dir);

        TextLine line(double v, ui.Color c) => TextLine(
          text: 'HAI',
          fontScale: 0.3,
          verticalScale: v,
          textColor: c,
          borderColor: c,
        );

        final pinned = await _renderRgba(
          base,
          dir,
          'vpos_0',
          top: line(0, _magenta),
          bottom: line(0, _cyan),
        );
        final inward = await _renderRgba(
          base,
          dir,
          'vpos_1',
          top: line(1, _magenta),
          bottom: line(1, _cyan),
        );

        final topPinned = _scan(pinned, _isMagenta, yMax: 256).cy;
        final topInward = _scan(inward, _isMagenta, yMax: 256).cy;
        final bottomPinned = _scan(pinned, _isCyan, yMin: 256).cy;
        final bottomInward = _scan(inward, _isCyan, yMin: 256).cy;

        // 0 nempel tepi. 1 turun (atas) atau naik (bawah), masih di zonanya.
        expect(topPinned, lessThan(80));
        expect(topInward, greaterThan(topPinned + 40));
        expect(topInward, lessThan(256));
        expect(bottomPinned, greaterThan(430));
        expect(bottomInward, lessThan(bottomPinned - 40));
        expect(bottomInward, greaterThan(256));
      });
    });
  });
}
