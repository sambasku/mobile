import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/dictionary/data/lemma_merge_remote.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_summary.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/widgets/lemma_merge_submit_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

final _l10n = lookupAppLocalizations(const Locale('id'));

const _items = [
  WordSummary(
    id: 'w1',
    lemma: 'asin',
    languageCode: 'smb',
    wordType: 'word',
    status: 'published',
    isVerified: true,
  ),
  WordSummary(
    id: 'w2',
    lemma: 'Asin',
    languageCode: 'smb',
    wordType: 'word',
    status: 'published',
    isVerified: false,
  ),
];

/// Membuka sheet lewat tombol "Buka", lalu mengembalikan hasil sheet ke [onResult].
Future<void> _pumpHarness(
  WidgetTester tester, {
  required Future<LemmaMergeResult> Function(LemmaMergeSheetResult selection) onSubmit,
  required void Function(LemmaMergeResult? result) onResult,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        builder: (context, child) =>
            FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
        home: FScaffold(
          childPad: true,
          child: Center(
            child: Builder(
              builder: (context) => FButton(
                onPress: () async {
                  final result = await showLemmaMergeSubmitSheet(
                    context,
                    items: _items,
                    requireReason: false,
                    onSubmit: onSubmit,
                  );
                  onResult(result);
                },
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('Buka'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sukses: sheet tertutup dan hasil dikembalikan', (tester) async {
    var calls = 0;
    LemmaMergeResult? result;

    await _pumpHarness(
      tester,
      onSubmit: (_) async {
        calls++;
        return const LemmaMergeResult(message: 'Gabung berhasil', applied: true);
      },
      onResult: (r) => result = r,
    );

    await tester.tap(find.text(_l10n.lemmaMergeSubmit));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(result?.message, 'Gabung berhasil');
    expect(find.text(_l10n.lemmaMergeSheetTitle), findsNothing);
  });

  testWidgets(
    'saat request berjalan: spinner, label Mengirim..., tombol nonaktif, tap luar tidak menutup',
    (tester) async {
      final completer = Completer<LemmaMergeResult>();
      LemmaMergeResult? result;

      await _pumpHarness(
        tester,
        onSubmit: (_) => completer.future,
        onResult: (r) => result = r,
      );

      await tester.tap(find.text(_l10n.lemmaMergeSubmit));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(FCircularProgress), findsOneWidget);
      expect(find.text(_l10n.lemmaMergeSubmitting), findsOneWidget);
      expect(
        tester
            .widget<FButton>(find.widgetWithText(FButton, _l10n.lemmaMergeSubmitting))
            .onPress,
        isNull,
      );
      expect(
        tester
            .widget<FButton>(find.widgetWithText(FButton, _l10n.lemmaMergeCancel))
            .onPress,
        isNull,
      );

      // Tap di barrier (area di atas sheet) tidak boleh menutup sheet.
      await tester.tapAt(const Offset(10, 10));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(_l10n.lemmaMergeSheetTitle), findsOneWidget);

      completer.complete(const LemmaMergeResult(message: 'ok', applied: false));
      await tester.pumpAndSettle();

      expect(result?.message, 'ok');
      expect(find.text(_l10n.lemmaMergeSheetTitle), findsNothing);
    },
  );

  testWidgets('gagal: error sheet tampil dan sheet tetap terbuka dengan tombol aktif', (
    tester,
  ) async {
    var calls = 0;

    await _pumpHarness(
      tester,
      onSubmit: (_) async {
        calls++;
        throw Exception('jaringan');
      },
      onResult: (_) {},
    );

    await tester.tap(find.text(_l10n.lemmaMergeSubmit));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(find.text(_l10n.lemmaDatasetUpdateFailed), findsOneWidget);

    // Tutup error sheet, sheet utama masih ada dan tombol kirim aktif lagi.
    await tester.tap(find.text(_l10n.errorSheetOk));
    await tester.pumpAndSettle();

    expect(find.text(_l10n.lemmaMergeSheetTitle), findsOneWidget);
    expect(
      tester
          .widget<FButton>(find.widgetWithText(FButton, _l10n.lemmaMergeSubmit))
          .onPress,
      isNotNull,
    );
  });
}
