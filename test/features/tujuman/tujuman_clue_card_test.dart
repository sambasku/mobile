import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_clue_card.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('tampil label Terjemahan dan teks clue', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('id'));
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
            body: TujumanClueCard(
              clueKind: 'translation',
              clue: 'tempat menyimpan uang',
              moreClues: const [],
              onOpen: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text(l10n.tujumanClueKindTranslation), findsOneWidget);
    expect(find.text('tempat menyimpan uang'), findsOneWidget);
  });

  testWidgets('tap sheet menampilkan makna lain', (tester) async {
    var opened = 0;
    final l10n = await AppLocalizations.delegate.load(const Locale('id'));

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
            body: TujumanClueCard(
              clueKind: 'translation',
              clue: 'tempat menyimpan tulisan',
              moreClues: const [
                TujumanExtraClue(
                  kind: 'definition',
                  text: 'benda untuk baca',
                ),
              ],
              onOpen: () => opened++,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text(l10n.tujumanClueKindTranslation).first);
    await tester.pumpAndSettle();

    expect(opened, 1);
    expect(find.text(l10n.tujumanClueMoreTitle), findsOneWidget);
    expect(find.text('benda untuk baca'), findsOneWidget);
    expect(find.text(l10n.tujumanClueKindDefinition), findsOneWidget);
  });
}