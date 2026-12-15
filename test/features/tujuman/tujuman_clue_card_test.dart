import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/petakate/presentation/widgets/petakate_clue_card.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('tampil label Petunjuk dan teks clue', (tester) async {
    await tester.pumpWidget(
      FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: Scaffold(
            body: PetakateClueCard(
              label: 'Petunjuk',
              sheetTitle: 'Petunjuk',
              clue: 'tempat menyimpan uang',
              onOpen: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Petunjuk'), findsOneWidget);
    expect(find.text('tempat menyimpan uang'), findsOneWidget);
  });

  testWidgets('tap kartu membuka sheet dengan clue penuh', (tester) async {
    var opened = 0;
    const longClue =
        'frasa panjang yang biasanya terpotong di subtitle tile supaya '
        'pemain tidak bisa baca penuh tanpa membuka sheet';

    await tester.pumpWidget(
      FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: Scaffold(
            body: PetakateClueCard(
              label: 'Petunjuk',
              sheetTitle: 'Petunjuk',
              clue: longClue,
              onOpen: () => opened++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Petunjuk').first);
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(find.text(longClue), findsWidgets);
  });
}