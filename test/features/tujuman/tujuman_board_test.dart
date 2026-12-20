import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_board.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_tile_row.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  Future<void> pumpBoard(
    WidgetTester tester, {
    required TextEditingController controller,
    List<TujumanGuess> guesses = const [],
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
            body: TujumanBoard(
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

    expect(find.byType(TujumanTileRow), findsNWidgets(kTujumanMaxGuesses));
  });

  testWidgets('draft mirror teks controller', (tester) async {
    final controller = TextEditingController(text: 'AB');
    addTearDown(controller.dispose);

    await pumpBoard(tester, controller: controller);
    await tester.pump();

    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('rapid controller burst tidak crash dan mirror draft', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await pumpBoard(tester, controller: controller, letterCount: 5);
    await tester.pump();

    const burst = 'QWERT';
    for (var i = 0; i < burst.length; i++) {
      final next = burst.substring(0, i + 1);
      controller.value = controller.value.copyWith(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
        composing: TextRange.empty,
      );
      await tester.pump(const Duration(milliseconds: 8));
    }

    expect(controller.text, burst);
    for (final ch in burst.split('')) {
      expect(find.text(ch), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('history tampil huruf tebakan', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await pumpBoard(
      tester,
      controller: controller,
      guesses: const [
        TujumanGuess(
          guess: 'BUKU',
          tiles: [
            TujumanTileState.correct,
            TujumanTileState.present,
            TujumanTileState.absent,
            TujumanTileState.absent,
          ],
        ),
      ],
    );

    expect(find.text('B'), findsOneWidget);
    expect(find.text('U'), findsNWidgets(2));
    expect(find.text('K'), findsOneWidget);
    expect(find.byType(TujumanTileRow), findsNWidgets(kTujumanMaxGuesses));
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
              child: TujumanBoard(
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

    final rowSize = tester.getSize(find.byType(TujumanTileRow).first);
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
              child: TujumanBoard(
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

    final rowSize = tester.getSize(find.byType(TujumanTileRow).first);
    // gap 4 (N≥7) → lebar tile ≤ (200 - 7*4) / 8 = 21.5
    expect(rowSize.height, lessThanOrEqualTo(21.6));
    expect(rowSize.width, lessThanOrEqualTo(200));
  });
}