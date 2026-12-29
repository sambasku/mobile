import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/app_fonts.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/beta_badge.dart';
import 'package:sambasku_mobile/core/widgets/brand_logo.dart';
import 'package:sambasku_mobile/flavors.dart';

Future<int> _darkNear(
  ui.Image image,
  ByteData bytes, {
  required double svgX,
  required double svgY,
  required double canvas,
}) async {
  final x = (svgX / 1254 * canvas).round().clamp(0, image.width - 1);
  final y = (svgY / 1254 * canvas).round().clamp(0, image.height - 1);
  var dark = 0;
  for (var dy = -12; dy <= 12; dy++) {
    for (var dx = -12; dx <= 12; dx++) {
      final px = (x + dx).clamp(0, image.width - 1);
      final py = (y + dy).clamp(0, image.height - 1);
      final i = (py * image.width + px) * 4;
      final r = bytes.getUint8(i);
      final g = bytes.getUint8(i + 1);
      final b = bytes.getUint8(i + 2);
      if (r < 40 && g < 40 && b < 40) dark++;
    }
  }
  return dark;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader(AppFonts.dmSansFamily)
      ..addFont(rootBundle.load('assets/fonts/DMSans/DMSans-Black.ttf'));
    await loader.load();
  });

  testWidgets('BrandMark login memakai SVG v2', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: BrandMark(size: 248))),
      ),
    );
    await tester.pump();
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(ClipRRect), findsOneWidget);
  });

  testWidgets('BrandMark login/onboard/about punya padding dalam', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: BrandMark(size: kBrandMarkHeroSize)),
        ),
      ),
    );
    await tester.pump();
    final slot = tester.getSize(find.byType(BrandMark));
    expect(slot.width, kBrandMarkHeroSize);
    expect(slot.height, kBrandMarkHeroSize);
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(svg.width, kBrandMarkHeroInnerSize);
    expect(svg.height, kBrandMarkHeroInnerSize);
    expect(kBrandMarkHeroInnerSize, lessThan(kBrandMarkHeroSize));
    // Lebar logo alpha lama di slot 248 ~110. Kotak emas v2 jangan lebih besar.
    expect(kBrandMarkHeroInnerSize, 112);
  });

  testWidgets('BrandMark di ListView tetap ClipRRect persegi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(children: const [BrandMark(size: kBrandMarkHeroSize)]),
        ),
      ),
    );
    await tester.pump();
    final clip = tester.getSize(find.byType(ClipRRect));
    expect(clip.width, kBrandMarkHeroInnerSize);
    expect(clip.height, kBrandMarkHeroInnerSize);
    final svg = tester.getSize(find.byType(SvgPicture));
    expect(svg.width, kBrandMarkHeroInnerSize);
    expect(svg.height, kBrandMarkHeroInnerSize);
  });

  testWidgets('BrandMark splash tanpa ClipRRect', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: BrandMark(size: kBrandMarkSplashSize, splash: true),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(ClipRRect), findsNothing);
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(svg.width, kBrandMarkSplashSize);
    expect(kBrandMarkSplashSize, lessThan(kBrandMarkHeroSize));
  });

  testWidgets('BrandMark frameBuilder dipanggil sinkron', (tester) async {
    var called = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BrandMark(
            size: 248,
            frameBuilder: (context, child, frame, sync) {
              called++;
              expect(frame, 0);
              expect(sync, isTrue);
              return child;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(called, greaterThan(0));
  });

  test('SVG BrandMark menjaga mata terbuka dan stroke mata tertutup', () async {
    final info = await vg.loadPicture(
      const SvgAssetLoader(kBrandMarkSvgAsset),
      null,
    );
    const canvas = 512.0;
    final recorder = ui.PictureRecorder();
    final canvas2d = ui.Canvas(recorder);
    canvas2d.scale(canvas / info.size.width, canvas / info.size.height);
    canvas2d.drawPicture(info.picture);
    final image = await recorder.endRecording().toImage(
      canvas.toInt(),
      canvas.toInt(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(bytes, isNotNull);

    expect(
      await _darkNear(image, bytes!, svgX: 381, svgY: 592, canvas: canvas),
      greaterThan(0),
    );
    expect(
      await _darkNear(image, bytes, svgX: 623, svgY: 514, canvas: canvas),
      greaterThan(0),
    );
    expect(
      await _darkNear(image, bytes, svgX: 767, svgY: 517, canvas: canvas),
      greaterThan(0),
    );
  });

  test('logo adaptive foreground muat di zona aman 66/108', () async {
    final data = await rootBundle.load(kBrandMarkAdaptiveForegroundAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    final image = frame.image;
    expect(image.width, 1024);
    expect(image.height, 1024);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(bytes, isNotNull);
    const cx = 1023 / 2;
    const cy = 1023 / 2;
    const safeR = 1024 * 33 / 108;
    var maxD = 0.0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final i = (y * image.width + x) * 4;
        final r = bytes!.getUint8(i);
        final g = bytes.getUint8(i + 1);
        final b = bytes.getUint8(i + 2);
        final gold =
            (r - 245).abs() <= 18 &&
            (g - 196).abs() <= 18 &&
            (b - 53).abs() <= 18;
        if (gold) continue;
        final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
        if (d > maxD) maxD = d;
      }
    }
    expect(maxD, lessThanOrEqualTo(safeR));
    // Jangan kekecilan: maskot mengisi hampir seluruh zona aman.
    expect(maxD, greaterThan(safeR * 0.97));
  });

  test('logo android12 muat di lingkaran aman 768', () async {
    final data = await rootBundle.load(kBrandMarkAndroid12Asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    final image = frame.image;
    expect(image.width, 1152);
    expect(image.height, 1152);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(bytes, isNotNull);
    const cx = 1151 / 2;
    const cy = 1151 / 2;
    const safeR = 768 / 2;
    var maxD = 0.0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final i = (y * image.width + x) * 4;
        final r = bytes!.getUint8(i);
        final g = bytes.getUint8(i + 1);
        final b = bytes.getUint8(i + 2);
        final gold =
            (r - 245).abs() <= 18 &&
            (g - 196).abs() <= 18 &&
            (b - 53).abs() <= 18;
        if (gold) continue;
        final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy));
        if (d > maxD) maxD = d;
      }
    }
    expect(maxD, lessThanOrEqualTo(safeR));
  });

  test('logo.png menjaga stroke mata tertutup', () async {
    final data = await rootBundle.load(kBrandMarkAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(bytes, isNotNull);

    expect(
      await _darkNear(
        image,
        bytes!,
        svgX: 623,
        svgY: 514,
        canvas: image.width.toDouble(),
      ),
      greaterThan(0),
    );
    expect(
      await _darkNear(
        image,
        bytes,
        svgX: 767,
        svgY: 517,
        canvas: image.width.toDouble(),
      ),
      greaterThan(0),
    );
  });

  testWidgets('BrandLogo memuat logo.png', (tester) async {
    var framed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BrandLogo(
            size: 64,
            frameBuilder: (context, child, frame, sync) {
              framed++;
              return child;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
    expect(framed, greaterThan(0));
  });

  testWidgets('BrandLogo tanpa size tetap render', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BrandLogo())),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('BrandLogo error tanpa frameBuilder tampil fallback', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _ThrowingAssetBundle(),
          child: const Scaffold(body: BrandLogo()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
  });

  testWidgets('BrandLogo error dengan frameBuilder dan size', (tester) async {
    var framed = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _ThrowingAssetBundle(),
          child: Scaffold(
            body: BrandLogo(
              size: 80,
              frameBuilder: (context, child, frame, sync) {
                framed++;
                return child;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);
    expect(framed, greaterThan(0));
  });

  testWidgets('BrandWordmark terang tanpa badge', (tester) async {
    F.appFlavor = Flavor.staging;
    await tester.pumpWidget(
      _wordmarkApp(
        brightness: Brightness.light,
        child: BrandWordmark(showBetaBadge: false),
      ),
    );
    await tester.pump();
    expect(find.byType(SvgPicture), findsNothing);
    expect(find.text('SambasKu'), findsOneWidget);
    final light = tester.widget<Text>(find.text('SambasKu'));
    expect(light.style!.fontFamily, AppFonts.dmSansFamily);
    expect(light.style!.fontWeight, FontWeight.w900);
    expect(light.style!.fontSize, 26);
    expect(
      light.style!.color,
      foruiPalettes['zinc']!.light.touch.colors.foreground,
    );
    expect(find.byType(BetaBadge), findsNothing);
  });

  testWidgets('BrandWordmark gelap staging tampil badge', (tester) async {
    F.appFlavor = Flavor.staging;
    await tester.pumpWidget(
      _wordmarkApp(brightness: Brightness.dark, child: BrandWordmark()),
    );
    await tester.pump();
    final dark = tester.widget<Text>(find.text('SambasKu'));
    expect(dark.style!.fontWeight, FontWeight.w900);
    expect(dark.style!.fontSize, 26);
    expect(
      dark.style!.color,
      foruiPalettes['zinc']!.dark.touch.colors.foreground,
    );
    expect(find.byType(BetaBadge), findsOneWidget);
  });

  testWidgets('BrandWordmark mengecil di ruang sempit, tidak overflow', (
    tester,
  ) async {
    F.appFlavor = Flavor.staging;
    await tester.pumpWidget(
      _wordmarkApp(
        brightness: Brightness.light,
        child: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(width: 150, child: BrandWordmark()),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(BetaBadge), findsOneWidget);
    expect(
      tester.getRect(find.byType(BetaBadge)).right,
      lessThanOrEqualTo(150),
    );
  });

  testWidgets('badge BETA di atas huruf u, tidak menabrak K', (tester) async {
    F.appFlavor = Flavor.staging;
    // 26 = AppBar, 18 = sidebar landscape.
    for (final (height, scale) in [
      (26.0, 0.9),
      (26.0, 1.0),
      (26.0, 1.3),
      (18.0, 0.9),
      (18.0, 1.0),
      (18.0, 1.3),
    ]) {
      await tester.pumpWidget(
        _wordmarkApp(
          brightness: Brightness.light,
          child: Center(
            child: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: BrandWordmark(height: height),
            ),
          ),
        ),
      );
      await tester.pump();
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('SambasKu'),
          matching: find.byType(RichText),
        ),
      );
      final u = text
          .getBoxesForSelection(
            const TextSelection(baseOffset: 7, extentOffset: 8),
          )
          .single
          .toRect()
          .shift(text.localToGlobal(Offset.zero));
      final badge = tester.getRect(find.byType(BetaBadge));
      expect(badge.left, inInclusiveRange(u.left, u.center.dx));
      // Puncak u: baseline 0.762em dikurangi x-height ~0.5em.
      final uTop = text.localToGlobal(Offset.zero).dy + 0.26 * height * scale;
      expect(badge.bottom, lessThan(uTop));
    }
  });

  testWidgets('BrandWordmark production tanpa badge', (tester) async {
    F.appFlavor = Flavor.production;
    await tester.pumpWidget(
      _wordmarkApp(
        brightness: Brightness.light,
        child: BrandWordmark(height: 18),
      ),
    );
    await tester.pump();
    final wordmark = tester.widget<Text>(find.text('SambasKu'));
    expect(wordmark.style!.fontSize, 18);
    expect(wordmark.style!.fontWeight, FontWeight.w900);
    expect(find.byType(BetaBadge), findsNothing);
  });
}

Widget _wordmarkApp({required Brightness brightness, required Widget child}) {
  final palette = brightness == Brightness.dark
      ? foruiPalettes['zinc']!.dark.touch
      : foruiPalettes['zinc']!.light.touch;
  return MaterialApp(
    theme: palette.toApproximateMaterialTheme(),
    home: FTheme(
      data: palette,
      child: Scaffold(body: child),
    ),
  );
}

class _ThrowingAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    throw FlutterError('aset hilang: $key');
  }
}
