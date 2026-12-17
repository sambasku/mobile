import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_share_grid.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_tile_row.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  Future<void> pumpGrid(
    WidgetTester tester, {
    required List<TujumanGuess> guesses,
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
            body: TujumanShareGrid(
              letterCount: letterCount,
              guesses: guesses,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('baris = jumlah tebakan, tanpa baris kosong', (tester) async {
    await pumpGrid(
      tester,
      guesses: const [
        TujumanGuess(
          guess: 'BUKU',
          tiles: [
            TujumanTileState.correct,
            TujumanTileState.absent,
            TujumanTileState.present,
            TujumanTileState.absent,
          ],
        ),
        TujumanGuess(
          guess: 'KATA',
          tiles: [
            TujumanTileState.present,
            TujumanTileState.correct,
            TujumanTileState.absent,
            TujumanTileState.correct,
          ],
        ),
      ],
    );

    expect(find.byType(TujumanTileRow), findsNWidgets(2));
    // BUKU + KATA → huruf yang pasti muncul.
    expect(find.text('B'), findsOneWidget);
    expect(find.text('T'), findsOneWidget);
    expect(find.text('U'), findsNWidgets(2)); // B-U-K-U
  });

  testWidgets('#488: ukuran gambar = grid saja, tanpa padding luar', (tester) async {
    await pumpGrid(
      tester,
      guesses: const [
        TujumanGuess(
          guess: 'BUKU',
          tiles: [
            TujumanTileState.correct,
            TujumanTileState.absent,
            TujumanTileState.present,
            TujumanTileState.absent,
          ],
        ),
      ],
    );
    final grid = tester.getSize(find.byType(TujumanShareGrid));
    final row = tester.getSize(find.byType(TujumanTileRow));
    expect(grid.height, row.height);
  });

  testWidgets('kosong tebakan = tanpa baris', (tester) async {
    await pumpGrid(tester, guesses: const []);
    expect(find.byType(TujumanTileRow), findsNothing);
  });
}
