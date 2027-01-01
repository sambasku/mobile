import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_promote_ask_answer_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('sheet promote mengirim teks yang diedit', (tester) async {
    String? result;
    final theme = foruiPalettes['zinc']!.light.touch;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        builder: (context, child) => FTheme(
          data: theme,
          child: FToaster(child: child!),
        ),
        home: Builder(
          builder: (context) {
            return FButton(
              onPress: () async {
                result = await showJinyePromoteAskAnswerSheet(
                  context,
                  currentBody: 'pohon',
                );
              },
              child: const Text('Buka'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi jawaban'), findsOneWidget);

    await tester.enterText(find.byType(FTextField), '');
    await tester.pump();
    await tester.enterText(find.byType(FTextField), 'pohon tinggi');
    await tester.pump();
    await tester.tap(find.text('Jadikan terverifikasi'));
    await tester.pumpAndSettle();

    expect(result, 'pohon tinggi');
  });

  testWidgets('batal sheet promote tidak kirim teks', (tester) async {
    String? result = 'sentinel';
    final theme = foruiPalettes['zinc']!.light.touch;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        builder: (context, child) => FTheme(
          data: theme,
          child: FToaster(child: child!),
        ),
        home: Builder(
          builder: (context) {
            return FButton(
              onPress: () async {
                result = await showJinyePromoteAskAnswerSheet(
                  context,
                  currentBody: 'pohon',
                );
              },
              child: const Text('Buka'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });
}
