import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/petakate_models.dart';
import 'petakate_tile_row.dart';

/// Grid Wordle 6×N: history berwarna, draft di baris aktif, sisa kosong.
class PetakateBoard extends StatelessWidget {
  const PetakateBoard({
    super.key,
    required this.letterCount,
    required this.guesses,
    required this.controller,
    required this.semanticsLabel,
    this.finished = false,
    this.shake = false,
  });

  final int letterCount;
  final List<PetakateGuess> guesses;
  final TextEditingController controller;
  final String semanticsLabel;
  final bool finished;
  final bool shake;

  @override
  Widget build(BuildContext context) {
    final draftIndex =
        !finished && guesses.length < kPetakateMaxGuesses ? guesses.length : -1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = letterCount >= 7 ? 4.0 : 6.0;
        final usableW = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 24;
        // Dari lebar: N tile + (N-1) gap harus muat.
        final fromW = (usableW - gap * (letterCount - 1)) / letterCount;
        // Dari tinggi (bila bounded): 6 baris + 5 gap harus muat.
        final fromH = constraints.maxHeight.isFinite
            ? (constraints.maxHeight - gap * (kPetakateMaxGuesses - 1)) /
                kPetakateMaxGuesses
            : double.infinity;
        // Ambil yang paling ketat; cap 52 supaya tidak membengkak di tablet.
        var tile = fromW < fromH ? fromW : fromH;
        if (tile > 52) tile = 52;
        if (tile < 1) tile = 1;

        return Semantics(
          label: semanticsLabel,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final draft = controller.text;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < kPetakateMaxGuesses; i++) ...[
                    if (i > 0) Gap(gap),
                    _buildRow(
                      index: i,
                      draftIndex: draftIndex,
                      draft: draft,
                      tileSize: tile,
                      spacing: gap,
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRow({
    required int index,
    required int draftIndex,
    required String draft,
    required double tileSize,
    required double spacing,
  }) {
    if (index < guesses.length) {
      final g = guesses[index];
      return PetakateTileRow(
        kind: PetakateRowKind.evaluated,
        letterCount: letterCount,
        letters: g.guess,
        tiles: g.tiles,
        tileSize: tileSize,
        spacing: spacing,
      );
    }
    if (index == draftIndex) {
      return PetakateTileRow(
        kind: PetakateRowKind.draft,
        letterCount: letterCount,
        letters: draft,
        shake: shake,
        tileSize: tileSize,
        spacing: spacing,
      );
    }
    return PetakateTileRow(
      kind: PetakateRowKind.empty,
      letterCount: letterCount,
      tileSize: tileSize,
      spacing: spacing,
    );
  }
}