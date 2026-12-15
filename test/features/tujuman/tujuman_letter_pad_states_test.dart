import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/tujuman_letter_pad_states.dart';
import 'package:sambasku_letter_pad/sambasku_letter_pad.dart';

void main() {
  test('merges guesses with correct beating present and absent', () {
    final states = tujumanLetterPadKeyStates([
      const TujumanGuess(
        guess: 'ABAC',
        tiles: [
          TujumanTileState.absent,
          TujumanTileState.present,
          TujumanTileState.correct,
          TujumanTileState.absent,
        ],
      ),
      const TujumanGuess(
        guess: 'BZZZ',
        tiles: [
          TujumanTileState.absent,
          TujumanTileState.absent,
          TujumanTileState.absent,
          TujumanTileState.absent,
        ],
      ),
    ]);

    expect(states['A'], LetterPadKeyState.correct);
    expect(states['B'], LetterPadKeyState.present);
    expect(states['C'], LetterPadKeyState.absent);
    expect(states['Z'], LetterPadKeyState.absent);
  });
}
