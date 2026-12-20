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
    String displayName = 'Arsa',
    String copy = 'Menyelesaikan Tujuman harian dalam 1 tebakan',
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
              displayName: displayName,
              copy: copy,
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
    expect(find.text('B'), findsOneWidget);
    expect(find.text('T'), findsOneWidget);
    expect(find.text('U'), findsNWidgets(2));
  });

  testWidgets('#524: kartu 1:1 + header + footer brand', (tester) async {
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
      displayName: 'Arsa Irfandi',
      copy: 'Menyelesaikan Tujuman harian dalam 1 tebakan',
    );
    final size = tester.getSize(find.byType(TujumanShareGrid));
    expect(size.width, TujumanShareGrid.logicalSize);
    expect(size.height, TujumanShareGrid.logicalSize);
    expect(find.text('Arsa Irfandi'), findsOneWidget);
    expect(
      find.text('Menyelesaikan Tujuman harian dalam 1 tebakan'),
      findsOneWidget,
    );
    expect(find.text('Tujuman'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('kosong tebakan = tanpa baris tile', (tester) async {
    await pumpGrid(tester, guesses: const []);
    expect(find.byType(TujumanTileRow), findsNothing);
  });

  test('tileSizeFor 8x6 muat di area kartu', () {
    // Area grid kasar: lebar 484, tinggi ~280 setelah header/copy/footer.
    final size = TujumanShareGrid.tileSizeFor(
      letterCount: 8,
      rows: 6,
      maxWidth: 484,
      maxHeight: 280,
    );
    expect(size, greaterThanOrEqualTo(TujumanShareGrid.tileMin));
    expect(size, lessThanOrEqualTo(TujumanShareGrid.tileMax));
    // 8*size + 7*4 <= 484; 6*size + 5*4 <= 280
    expect(8 * size + 7 * 4, lessThanOrEqualTo(484));
    expect(6 * size + 5 * 4, lessThanOrEqualTo(280));
  });
}
