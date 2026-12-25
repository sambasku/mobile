import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart' show FLucideIcons;
import 'package:material_ui/material_ui.dart';

import 'bootstrap.dart';
import 'sample_api.dart';
import 'stories.dart';

const _only = String.fromEnvironment('STORY');
const _theme = String.fromEnvironment('THEME');
const _outDir = 'build/storybook';

// iPhone 15/16: 393 x 852 pt, 3x = PNG 1179 x 2556.
const _pixelRatio = 3.0;
const _size = Size(393, 852);
const _topInset = 59.0;
const _bottomInset = 34.0;

/// Ekspor semua layar ke PNG tanpa simulator. Cara pakai ada di README.md.
void main() {
  setUpAll(() async {
    await _loadFonts();
    initStorybook();
  });

  final chosen = [
    for (final s in stories)
      if (_only.isEmpty || _only == s.id) s,
  ];
  if (chosen.isEmpty) {
    throw ArgumentError('STORY=$_only tidak ada di stories.dart');
  }

  for (final story in chosen) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      if (_theme.isNotEmpty && _theme != mode.name) continue;
      testWidgets('${story.id} ${mode.name}', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        try {
          await _export(tester, story, mode);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }
  }
}

Future<void> _export(WidgetTester tester, Story story, ThemeMode mode) async {
  // Plugin native tidak ada di sini, jadi dijawab kosong. Tampilan native
  // (peta) sengaja tidak pernah selesai dibuat, sehingga kosong di PNG.
  tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(
      SystemChannels.platform_views,
      (_) => Completer<Object?>().future,
    )
    ..setMockMethodCallHandler(
      const MethodChannel('app_badge_plus'),
      (_) async => null,
    )
    ..setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.just_audio.methods'),
      (_) async => <String, Object?>{},
    );
  tester.view
    ..physicalSize = _size * _pixelRatio
    ..devicePixelRatio = _pixelRatio
    ..padding = const FakeViewPadding(
      top: _topInset * _pixelRatio,
      bottom: _bottomInset * _pixelRatio,
    );
  addTearDown(tester.view.reset);

  final api = SampleApiAdapter();
  final app = await buildStory(story, theme: mode, api: api);
  final boundary = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned.fill(child: app),
            _StatusBar(dark: mode == ThemeMode.dark),
          ],
        ),
      ),
    ),
  );
  await _settle(tester);
  if (story.query case final query?) {
    await tester.enterText(find.byType(EditableText).first, query);
    await _settle(tester);
  }

  final image = boundary.currentContext!.findRenderObject()!
      as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final shot = await image.toImage(pixelRatio: _pixelRatio);
    final png = await shot.toByteData(format: ui.ImageByteFormat.png);
    shot.dispose();
    final file = File('$_outDir/${story.id}-${mode.name}.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(png!.buffer.asUint8List());
  });
  if (api.missing.isNotEmpty) {
    debugPrint('${story.id}: belum ada data contoh untuk ${api.missing}');
  }

  // Buang layar, lalu habiskan timer aplikasi (cache, polling).
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(minutes: 5));
}

/// pumpAndSettle tidak pernah selesai kalau ada animasi berulang. runAsync
/// memberi waktu nyata untuk decode gambar dan SVG.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 250));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  await tester.pump();
}

Future<void> _loadFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Tombol "Masuk dengan Apple" memakai font sistem iOS yang tidak ada di sini.
  await (FontLoader('.SF Pro Text')
        ..addFont(rootBundle.load('assets/fonts/Inter/Inter-SemiBold.ttf')))
      .load();
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final family in (manifest as List).cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = dark ? Colors.white : Colors.black;
    return Positioned(
      top: 0,
      left: 36,
      right: 32,
      height: _topInset,
      child: Row(
        children: [
          Text(
            '9:41',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const Spacer(),
          for (final icon in [
            FLucideIcons.signalHigh,
            FLucideIcons.wifi,
            FLucideIcons.batteryFull,
          ])
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Icon(icon, size: 19, color: color),
            ),
        ],
      ),
    );
  }
}
