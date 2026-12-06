import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_storage_mode_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Future<void> _openSheet(
  WidgetTester tester,
  void Function(BejelujorStorageMode?) onResult, {
  bool loggedIn = false,
}) async {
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
                  await showBejelujorStorageModeSheet(
                    context,
                    loggedIn: loggedIn,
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
  await tester.pumpAndSettle();
  await tester.tap(find.text('Buka'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('memilih Mode Lokal mengembalikan local', (tester) async {
    var called = false;
    BejelujorStorageMode? result;
    await _openSheet(tester, (mode) {
      called = true;
      result = mode;
    });

    await tester.tap(find.text('Mode Lokal'));
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(result, BejelujorStorageMode.local);
  });

  testWidgets('Mode Cloud untuk tamu tidak bisa dipilih', (tester) async {
    var called = false;
    await _openSheet(tester, (_) => called = true);

    await tester.tap(find.text('Mode Cloud'));
    await tester.pumpAndSettle();

    expect(called, isFalse);
    expect(find.text('Simpan silsilah di mana?'), findsOneWidget);
  });

  testWidgets('Mode Cloud untuk akun login mengembalikan online', (tester) async {
    BejelujorStorageMode? result;
    await _openSheet(tester, (mode) => result = mode, loggedIn: true);

    await tester.tap(find.text('Mode Cloud'));
    await tester.pumpAndSettle();

    expect(result, BejelujorStorageMode.online);
  });
}
