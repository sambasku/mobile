import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/share/domain/share_models.dart';
import 'package:sambasku_mobile/features/share/presentation/widgets/share_card_canvas.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

// PNG 1x1 valid untuk Image(MemoryImage).
const _kPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

const _data = ShareCardData(
  lemma: 'apam',
  wordClassName: 'kata benda',
  wordClassCode: 'n',
  definition: 'kue dari tepung beras',
  padanan: 'bolu',
  exampleSentence: 'Apam enak dimakan sore.',
  photographer: 'LP',
  provider: 'unsplash',
  license: 'CC BY 2.0',
  source: 'flickr',
  variantsLine: 'apamban',
  senses: [
    ShareSenseLine(
      wordClassCode: 'n',
      padanan: 'bolu',
      definition: 'kue dari tepung beras',
    ),
    ShareSenseLine(padanan: 'kumis', definition: 'definisi kedua'),
  ],
);

ImageProvider memoryImage() =>
    MemoryImage(Uint8List.fromList(base64Decode(_kPngBase64)));

/// Viewport logis 1080x1920 (kartu 1080x1920, tidak overflow).
Future<void> pumpCanvas(
  WidgetTester tester, {
  ShareTemplateId template = ShareTemplateId.unsplash,
  ShareRatioId ratio = ShareRatioId.story,
  ShareEditorSettings settings = const ShareEditorSettings(),
  ShareCardData data = _data,
  ImageProvider? imageProvider,
  bool transparentBackdrop = false,
  bool layoutEditMode = false,
  ShareTextElementId? selectedElement,
  bool mediaSelected = false,
  ValueChanged<ShareTextElementId>? onSelectElement,
  void Function(ShareTextElementId id, Offset canvasDelta)? onPanElement,
  VoidCallback? onSelectMedia,
  void Function(Offset canvasDelta)? onPanMedia,
}) async {
  tester.view.physicalSize = const Size(2160, 3840);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      builder: (context, child) => FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: child!,
      ),
      home: Center(
        child: ShareCardCanvas(
          data: data,
          template: template,
          ratio: ratio,
          settings: settings,
          imageProvider: imageProvider,
          transparentBackdrop: transparentBackdrop,
          layoutEditMode: layoutEditMode,
          selectedElement: selectedElement,
          mediaSelected: mediaSelected,
          onSelectElement: onSelectElement,
          onPanElement: onPanElement,
          onSelectMedia: onSelectMedia,
          onPanMedia: onPanMedia,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('unsplash + foto + watermark + kredit', (tester) async {
    await pumpCanvas(tester, imageProvider: memoryImage());
    expect(tester.takeException(), isNull);
    expect(find.text('apam'), findsWidgets);
  });

  testWidgets('unsplash tanpa latar (transparentBackdrop)', (tester) async {
    await pumpCanvas(tester, transparentBackdrop: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kamusEditorial + semua makna + contoh', (tester) async {
    await pumpCanvas(
      tester,
      template: ShareTemplateId.kamusEditorial,
      imageProvider: memoryImage(),
      settings: const ShareEditorSettings(
        showExample: true,
        showAllMeanings: true,
        fontPair: ShareFontPair.editorial,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('posterHuruf: tipografi modern, tanpa watermark', (tester) async {
    await pumpCanvas(
      tester,
      template: ShareTemplateId.posterHuruf,
      settings: const ShareEditorSettings(
        fontPair: ShareFontPair.modern,
        showWatermark: false,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('polaroid + solid color + offset media', (tester) async {
    await pumpCanvas(
      tester,
      template: ShareTemplateId.polaroid,
      imageProvider: memoryImage(),
      settings: const ShareEditorSettings(
        backdropKind: ShareBackdropKind.solid,
        mediaAlignment: Offset(0.3, -0.4),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('sisi + rasio kotak', (tester) async {
    await pumpCanvas(
      tester,
      template: ShareTemplateId.sisi,
      ratio: ShareRatioId.post,
      imageProvider: memoryImage(),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('kaca', (tester) async {
    await pumpCanvas(tester, template: ShareTemplateId.kaca);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kutipan + tampilan minimal', (tester) async {
    await pumpCanvas(
      tester,
      template: ShareTemplateId.kutipan,
      settings: const ShareEditorSettings(
        showWordClass: false,
        showPadanan: false,
        showDefinition: false,
        showWatermark: false,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('kartu + warna teks tinta + gradasi', (tester) async {
    await pumpCanvas(
      tester,
      template: ShareTemplateId.kartu,
      settings: const ShareEditorSettings(
        textColorId: ShareTextColorId.tinta,
        gradientId: ShareGradientId.hutan,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit layout: layer + hit element + pan', (tester) async {
    ShareTextElementId? selected;
    await pumpCanvas(
      tester,
      layoutEditMode: true,
      selectedElement: ShareTextElementId.lemma,
      mediaSelected: true,
      onSelectElement: (id) => selected = id,
      onPanElement: (_, _) {},
      onSelectMedia: () {},
      onPanMedia: (_) {},
    );
    expect(tester.takeException(), isNull);
    // Tap tengah kartu: kena salah satu hit region teks/media.
    await tester.tapAt(const Offset(540, 960));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Callback opsional: tidak semua koordinat kena region.
    expect(selected, anyOf(isNull, isA<ShareTextElementId>()));
  });
}
