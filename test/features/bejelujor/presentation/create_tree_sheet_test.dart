import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_create_tree_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Future<void> _openSheet(
  WidgetTester tester,
  void Function(BejelujorNewTreeDraft?) onResult,
) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
      locale: const Locale('id'),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      builder: (context, routed) =>
          FTheme(data: foruiPalettes['zinc']!.light.touch, child: routed!),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FButton(
              onPress: () async {
                onResult(await showBejelujorCreateTreeSheet(context));
              },
              child: const Text('Buka'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('Buka'));
  // Bukan pumpAndSettle: kursor teks berkedip terus saat field fokus.
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _tapCreate(WidgetTester tester) async {
  await tester.tap(find.text('Buat'));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('nama kosong: Buat tidak bisa ditekan', (tester) async {
    var called = false;
    await _openSheet(tester, (_) => called = true);

    await tester.enterText(find.byType(EditableText).at(1), '   ');
    await tester.pump();
    await tester.tap(find.text('Laki-laki'));
    await tester.pump();
    await _tapCreate(tester);

    expect(called, isFalse);
    expect(find.text('Silsilah baru'), findsOneWidget);
  });

  testWidgets('nama lebih dari 200 huruf: pesan muncul dan Buat nonaktif', (
    tester,
  ) async {
    var called = false;
    await _openSheet(tester, (_) => called = true);

    await tester.enterText(find.byType(EditableText).at(1), 'x' * 201);
    await tester.pump();
    await tester.tap(find.text('Perempuan'));
    await tester.pump();

    expect(find.text('Nama maksimal 200 huruf ya.'), findsOneWidget);
    await _tapCreate(tester);
    expect(called, isFalse);
  });

  testWidgets('jenis kelamin belum dipilih: Buat tidak bisa ditekan', (
    tester,
  ) async {
    var called = false;
    await _openSheet(tester, (_) => called = true);

    await tester.enterText(find.byType(EditableText).at(1), 'Ayu');
    await tester.pump();
    await _tapCreate(tester);

    expect(called, isFalse);
    expect(find.text('Silsilah baru'), findsOneWidget);
  });

  testWidgets('nama valid dan Laki-laki: Buat mengembalikan draf', (
    tester,
  ) async {
    BejelujorNewTreeDraft? result;
    var called = false;
    await _openSheet(tester, (value) {
      called = true;
      result = value;
    });

    await tester.enterText(find.byType(EditableText).at(0), '  Keluarga A  ');
    await tester.enterText(find.byType(EditableText).at(1), '  Ayu  ');
    await tester.pump();
    await tester.tap(find.text('Laki-laki'));
    await tester.pump();
    await _tapCreate(tester);

    expect(called, isTrue);
    expect(result?.title, 'Keluarga A');
    expect(result?.firstPersonName, 'Ayu');
    expect(result?.firstPersonSex, BejelujorSex.male);
  });
}
