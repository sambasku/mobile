import 'package:sambasku_letter_pad/sambasku_letter_pad.dart';

import '../domain/tujuman_models.dart';

int _rank(LetterPadKeyState state) => switch (state) {
      LetterPadKeyState.correct => 3,
      LetterPadKeyState.present => 2,
      LetterPadKeyState.absent => 1,
      LetterPadKeyState.idle => 0,
    };

LetterPadKeyState _fromTile(TujumanTileState tile) => switch (tile) {
      TujumanTileState.correct => LetterPadKeyState.correct,
      TujumanTileState.present => LetterPadKeyState.present,
      TujumanTileState.absent => LetterPadKeyState.absent,
    };

/// Merge evaluated guesses into best-known pad key colors (correct wins).
Map<String, LetterPadKeyState> tujumanLetterPadKeyStates(
  List<TujumanGuess> guesses,
) {
  final out = <String, LetterPadKeyState>{};
  for (final g in guesses) {
    final word = g.guess.toUpperCase();
    for (var i = 0; i < word.length; i++) {
      final ch = word[i];
      if (ch.compareTo('A') < 0 || ch.compareTo('Z') > 0) continue;
      final tile = i < g.tiles.length ? g.tiles[i] : TujumanTileState.absent;
      final next = _fromTile(tile);
      final prev = out[ch] ?? LetterPadKeyState.idle;
      if (_rank(next) > _rank(prev)) {
        out[ch] = next;
      }
    }
  }
  return out;
}
