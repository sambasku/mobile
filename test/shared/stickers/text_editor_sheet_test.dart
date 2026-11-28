import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/stickers/text_color_picker.dart';
import 'package:sambasku_mobile/shared/stickers/text_editor_sheet.dart';
import 'package:sambasku_mobile/shared/stickers/text_renderer.dart';

import '../../helpers/l10n_delegates.dart';

// PNG 1x1 valid, cukup untuk Image.file di preview.
const _kPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

/// Pump app + tombol "open" yang membuka editor; hasil sheet ditulis ke
/// [onResult].
Future<void> _pumpOpener(
  WidgetTester tester, {
  required File base,
  required void Function(TextLines?) onResult,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: appTestSupportedLocales,
      locale: appTestLocale,
      // FTheme lewat builder (seperti app.dart): sheet di-push ke
      // Navigator, di atas `home`.
      builder: (context, child) =>
          FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => onResult(
              await showTextEditorSheet(
                context,
                baseFile: base,
                initial: (top: const TextLine(), bottom: const TextLine()),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

File _tempBase() {
  final dir = Directory.systemTemp.createTempSync('text_editor_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  return File('${dir.path}/base.png')
    ..writeAsBytesSync(base64Decode(_kPngBase64));
}

void main() {
  testWidgets('editor tidak overflow di layar kecil saat keyboard terbuka', (
    tester,
  ) async {
    // 360x640 logical, keyboard 300 logical.
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    addTearDown(tester.view.reset);

    await _pumpOpener(tester, base: _tempBase(), onResult: (_) {});

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Tambahkan teks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('atas dan bawah punya gaya sendiri-sendiri', (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();

    TextLines? result;
    await _pumpOpener(tester, base: _tempBase(), onResult: (r) => result = r);
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Tab Atas (default): isi teks, rata kanan, warna bebas, ukuran lebih kecil.
    await tester.enterText(find.byType(EditableText).first, ' hai ');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Rata kanan'));
    await tester.pump();

    // Tombol "Warna lain" pertama = baris warna teks.
    await tester.tap(find.bySemanticsLabel('Warna lain').first);
    await tester.pump();
    expect(find.byType(TextColorPicker), findsOneWidget);
    // Tap tengah area saturasi/kecerahan: s=0.5, v=0.5, bukan preset mana pun.
    await tester.tap(find.bySemanticsLabel('Saturasi dan kecerahan'));
    await tester.pump();

    // Geser slider ukuran ke kiri dari posisi thumb default.
    final sizeSlider = tester.getRect(find.bySemanticsLabel('Ukuran huruf'));
    await tester.dragFrom(
      Offset(
        sizeSlider.left + sizeSlider.width * kTextDefaultFontScale,
        sizeSlider.center.dy,
      ),
      const Offset(-150, 0),
    );
    await tester.pump();

    // Geser posisi vertikal ke kanan dari thumb di 0. Hanya baris atas.
    final vSlider = tester.getRect(find.bySemanticsLabel('Posisi vertikal'));
    await tester.dragFrom(
      Offset(vSlider.left + 8, vSlider.center.dy),
      const Offset(120, 0),
    );
    await tester.pump();

    // Pindah ke tab Bawah: gaya masih default; ubah hanya rata kiri.
    await tester.tap(find.text('Bawah'));
    await tester.pump();
    expect(find.byType(TextColorPicker), findsNothing);
    await tester.tap(find.bySemanticsLabel('Rata kiri'));
    await tester.pump();

    await tester.tap(find.text('Pakai teks'));
    await tester.pumpAndSettle();

    final r = result!;
    expect(r.top.text, 'hai');
    expect(r.top.align, TextLineAlign.right);
    expect(
      TextColorPreset.values.any((c) => c.value == r.top.textColor),
      isFalse,
    );
    expect(r.top.fontScale, lessThan(kTextDefaultFontScale));
    expect(r.top.verticalScale, greaterThan(0));
    expect(r.top.borderColor, TextColorPreset.black.value);

    // Bawah tidak ikut berubah kecuali rata kiri.
    expect(r.bottom.verticalScale, 0);
    expect(r.bottom, const TextLine().copyWith(align: TextLineAlign.left));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
