import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/tujuman_models.dart';
import 'tujuman_tile_row.dart';

/// Grid Wordle 6×N: history berwarna, draft di baris aktif, sisa kosong.
class TujumanBoard extends StatefulWidget {
  const TujumanBoard({
    super.key,
    required this.letterCount,
    required this.guesses,
    required this.controller,
    required this.semanticsLabel,
    this.finished = false,
    this.shakeToken = 0,
  });

  final int letterCount;
  final List<TujumanGuess> guesses;
  final TextEditingController controller;
  final String semanticsLabel;
  final bool finished;

  /// Naik tiap tebakan ditolak: baris aktif bergoyang sekali.
  final int shakeToken;

  @override
  State<TujumanBoard> createState() => _TujumanBoardState();
}

class _TujumanBoardState extends State<TujumanBoard> {
  /// Baris yang baru dinilai. Riwayat saat halaman dibuka tidak dianimasikan.
  int _revealIndex = -1;
  int _shakeIndex = -1;

  @override
  void didUpdateWidget(TujumanBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final count = widget.guesses.length;
    if (count == oldWidget.guesses.length + 1) {
      _revealIndex = count - 1;
    } else if (count != oldWidget.guesses.length) {
      _revealIndex = -1;
    }
    if (widget.shakeToken != oldWidget.shakeToken) _shakeIndex = count;
  }

  @override
  Widget build(BuildContext context) {
    final letterCount = widget.letterCount;
    final guesses = widget.guesses;
    final draftIndex =
        !widget.finished && guesses.length < kTujumanMaxGuesses ? guesses.length : -1;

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
            ? (constraints.maxHeight - gap * (kTujumanMaxGuesses - 1)) /
                kTujumanMaxGuesses
            : double.infinity;
        // Ambil yang paling ketat; cap 52 supaya tidak membengkak di tablet.
        var tile = fromW < fromH ? fromW : fromH;
        if (tile > 52) tile = 52;
        if (tile < 1) tile = 1;

        return Semantics(
          label: widget.semanticsLabel,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < kTujumanMaxGuesses; i++) ...[
                if (i > 0) Gap(gap),
                _buildRow(
                  index: i,
                  draftIndex: draftIndex,
                  tileSize: tile,
                  spacing: gap,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow({
    required int index,
    required int draftIndex,
    required double tileSize,
    required double spacing,
  }) {
    final letterCount = widget.letterCount;
    if (index < widget.guesses.length) {
      final g = widget.guesses[index];
      return TujumanTileRow(
        kind: TujumanRowKind.evaluated,
        letterCount: letterCount,
        letters: g.guess,
        tiles: g.tiles,
        reveal: index == _revealIndex,
        tileSize: tileSize,
        spacing: spacing,
      );
    }
    if (index == draftIndex) {
      return ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          return TujumanTileRow(
            kind: TujumanRowKind.draft,
            letterCount: letterCount,
            letters: widget.controller.text,
            shakeToken: index == _shakeIndex ? widget.shakeToken : 0,
            tileSize: tileSize,
            spacing: spacing,
          );
        },
      );
    }
    return TujumanTileRow(
      kind: TujumanRowKind.empty,
      letterCount: letterCount,
      tileSize: tileSize,
      spacing: spacing,
    );
  }
}