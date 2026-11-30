import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/petakate/domain/petakate_models.dart';
import 'package:sambasku_mobile/features/petakate/presentation/widgets/petakate_board.dart';
import 'package:sambasku_mobile/features/petakate/presentation/widgets/petakate_tile_row.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  Future<void> pumpBoard(
    WidgetTester tester, {
    required TextEditingController controller,
    required FocusNode focus,
    List<PetakateGuess> guesses = const [],
    bool finished = false,
    int letterCount = 4,
  }) {
    return tester.pumpWidget(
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
            body: PetakateBoard(
              letterCount: letterCount,
              guesses: guesses,
              controller: controller,
              focusNode: focus,
              semanticsLabel: 'Tebak',
              finished: finished,
              onSubmit: () {},
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('tampil 6 baris dari awal', (tester) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(() {
      controller.dispose();
      focus.dispose();
    });

    await pumpBoard(tester, controller: controller, focus: focus);

    expect(find.byType(PetakateTileRow), findsNWidgets(kPetakateMaxGuesses));
  });

  testWidgets('draft mirror teks controller', (tester) async {
    final controller = TextEditingController(text: 'AB');
    final focus = FocusNode();
    addTearDown(() {
      controller.dispose();
      focus.dispose();
    });

    await pumpBoard(tester, controller: controller, focus: focus);
    await tester.pump();

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('history tampil huruf tebakan', (tester) async {
    final controller = TextEditingController();
    final focus = FocusNode();
    addTearDown(() {
      controller.dispose();
      focus.dispose();
    });

    await pumpBoard(
      tester,
      controller: controller,
      focus: focus,
      guesses: const [
        PetakateGuess(
          guess: 'BUKU',
          tiles: [
            PetakateTileState.correct,
            PetakateTileState.present,
            PetakateTileState.absent,
            PetakateTileState.absent,
          ],
        ),
      ],
    );

    expect(find.text('B'), findsOneWidget);
    expect(find.text('U'), findsNWidgets(2));
    expect(find.text('K'), findsOneWidget);
    expect(find.byType(PetakateTileRow), findsNWidgets(kPetakateMaxGuesses));
  });
}
