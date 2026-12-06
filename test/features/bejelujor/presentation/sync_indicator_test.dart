import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_status.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_logout_pending_sheet.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_sync_indicator.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Future<void> _pumpHost(WidgetTester tester, Widget home) async {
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
      home: home,
    ),
  );
  // Bukan pumpAndSettle: spinner FCircularProgress animasinya tidak pernah selesai.
  await tester.pump();
}

void main() {
  testWidgets('indikator kosong saat outbox bersih dan tidak sync', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      const Scaffold(
        body: BejelujorSyncIndicator(
          status: BejelujorSyncStatus(pending: 0, syncing: false),
        ),
      ),
    );

    expect(find.text('Menyinkronkan'), findsNothing);
    expect(find.textContaining('belum terkirim'), findsNothing);
  });

  testWidgets('indikator menampilkan Menyinkronkan saat sedang sync', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      const Scaffold(
        body: BejelujorSyncIndicator(
          status: BejelujorSyncStatus(pending: 0, syncing: true),
        ),
      ),
    );

    expect(find.text('Menyinkronkan'), findsOneWidget);
  });

  testWidgets('indikator menghitung perubahan yang belum terkirim', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      const Scaffold(
        body: BejelujorSyncIndicator(
          status: BejelujorSyncStatus(pending: 3, syncing: false),
        ),
      ),
    );

    expect(find.text('3 perubahan belum terkirim'), findsOneWidget);
  });

  testWidgets('ketuk chip pending memanggil onSyncNow', (tester) async {
    var tapped = false;
    await _pumpHost(
      tester,
      Scaffold(
        body: BejelujorSyncIndicator(
          status: const BejelujorSyncStatus(pending: 2, syncing: false),
          onSyncNow: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('2 perubahan belum terkirim'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('chip sedang sync tidak memanggil onSyncNow', (tester) async {
    var tapped = false;
    await _pumpHost(
      tester,
      Scaffold(
        body: BejelujorSyncIndicator(
          status: const BejelujorSyncStatus(pending: 2, syncing: true),
          onSyncNow: () => tapped = true,
        ),
      ),
    );

    await tester.tap(find.text('Menyinkronkan'));
    await tester.pump();

    expect(tapped, isFalse);
  });

  group('konfirmasi logout dengan perubahan tertunda', () {
    Future<void> openSheet(
      WidgetTester tester,
      void Function(bool?) onResult,
    ) async {
      await _pumpHost(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FButton(
                onPress: () async {
                  onResult(
                    await confirmBejelujorLogoutPending(context, pending: 3),
                  );
                },
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();
    }

    testWidgets('Tetap logout mengembalikan true', (tester) async {
      bool? result;
      await openSheet(tester, (value) => result = value);

      expect(
        find.textContaining('3 perubahan silsilah belum terkirim'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tetap logout'));
      await tester.pumpAndSettle();

      expect(result, isTrue);
    });

    testWidgets('Batal mengembalikan false', (tester) async {
      bool? result;
      await openSheet(tester, (value) => result = value);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(result, isFalse);
    });
  });
}
