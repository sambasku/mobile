import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_rename_tree_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

/// Buka sheet dari tombol "Buka", lalu simpan hasilnya ke [result].
Future<void> _openSheet(
  WidgetTester tester,
  String initial,
  void Function(String?) onResult,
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
                onResult(
                  await showBejelujorRenameTreeSheet(
                    context,
                    initialTitle: initial,
                  ),
                );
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

void main() {
  testWidgets('Simpan mengembalikan judul yang sudah dipangkas', (
    tester,
  ) async {
    String? result;
    var called = false;
    await _openSheet(tester, 'Keluarga A', (value) {
      called = true;
      result = value;
    });

    await tester.enterText(find.byType(EditableText), '  Keluarga B  ');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(called, isTrue);
    expect(result, 'Keluarga B');
  });

  testWidgets('judul kosong: Simpan tidak bisa ditekan', (tester) async {
    var called = false;
    await _openSheet(tester, 'Keluarga A', (_) => called = true);

    await tester.enterText(find.byType(EditableText), '   ');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(called, isFalse);
    expect(find.text('Ganti nama silsilah'), findsOneWidget);
  });

  testWidgets('judul lebih dari 120 huruf: pesan muncul dan Simpan nonaktif', (
    tester,
  ) async {
    var called = false;
    await _openSheet(tester, 'Keluarga A', (_) => called = true);

    await tester.enterText(find.byType(EditableText), 'x' * 121);
    await tester.pump();

    expect(find.text('Nama maksimal 120 huruf ya.'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(called, isFalse);
  });
}
