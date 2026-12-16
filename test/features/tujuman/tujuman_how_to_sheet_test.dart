import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_how_to_sheet.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_tile_row.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('sheet cara bermain menampilkan arti tiga warna', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: Builder(
            builder: (context) => Scaffold(
              body: FButton(
                onPress: () => showTujumanHowToSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(Scaffold).last),
    );
    expect(find.text(l10n.tujumanHowToTitle), findsOneWidget);
    expect(find.text(l10n.tujumanHowToColorCorrect), findsOneWidget);
    expect(find.text(l10n.tujumanHowToColorPresent), findsOneWidget);
    expect(find.text(l10n.tujumanHowToColorAbsent), findsOneWidget);
    // 1 baris contoh + 3 baris legenda.
    expect(find.byType(TujumanTileRow), findsNWidgets(4));

    await tester.ensureVisible(find.text(l10n.tujumanHowToClose));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.tujumanHowToClose));
    await tester.pumpAndSettle();
    expect(find.text(l10n.tujumanHowToTitle), findsNothing);
  });
}
