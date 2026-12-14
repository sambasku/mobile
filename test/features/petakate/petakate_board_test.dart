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
              semanticsLabel: 'Tebak',
              finished: finished,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('tidak memuat TextField', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpBoard(tester, controller: controller);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('tampil 6 baris dari awal', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await pumpBoard(tester, controller: controller);

    expect(find.byType(PetakateTileRow), findsNWidgets(kPetakateMaxGuesses));
  });

  testWidgets('draft mirror teks controller', (tester) async {
    final controller = TextEditingController(text: 'AB');
    addTearDown(controller.dispose);

    await pumpBoard(tester, controller: controller);
    await tester.pump();

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('history tampil huruf tebakan', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await pumpBoard(
      tester,
      controller: controller,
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

  testWidgets('tile mengecil saat tinggi terbatas', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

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
            body: SizedBox(
              width: 400,
              height: 180,
              child: PetakateBoard(
                letterCount: 5,
                guesses: const [],
                controller: controller,
                semanticsLabel: 'Tebak',
              ),
            ),
          ),
        ),
      ),
    );

    final rowSize = tester.getSize(find.byType(PetakateTileRow).first);
    // gap 6 → tinggi tile ≤ (180 - 5*6) / 6 = 25
    expect(rowSize.height, lessThanOrEqualTo(25.1));
    expect(rowSize.height, lessThan(52));
  });

  testWidgets('tile mengecil saat lebar ketat (N besar)', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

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
            body: SizedBox(
              width: 200,
              height: 600,
              child: PetakateBoard(
                letterCount: 8,
                guesses: const [],
                controller: controller,
                semanticsLabel: 'Tebak',
              ),
            ),
          ),
        ),
      ),
    );

    final rowSize = tester.getSize(find.byType(PetakateTileRow).first);
    // gap 4 (N≥7) → lebar tile ≤ (200 - 7*4) / 8 = 21.5
    expect(rowSize.height, lessThanOrEqualTo(21.6));
    expect(rowSize.width, lessThanOrEqualTo(200));
  });
}