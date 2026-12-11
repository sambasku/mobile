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
          home: const Scaffold(
            body: PetakateClueCard(
              label: 'Petunjuk',
              clue: 'tempat menyimpan uang',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Petunjuk'), findsOneWidget);
    expect(find.text('tempat menyimpan uang'), findsOneWidget);
  });
}
