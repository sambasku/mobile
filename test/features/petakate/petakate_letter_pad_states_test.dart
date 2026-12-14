import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/petakate/domain/petakate_models.dart';
import 'package:sambasku_mobile/features/petakate/presentation/petakate_letter_pad_states.dart';
import 'package:sambasku_letter_pad/sambasku_letter_pad.dart';

void main() {
  test('merges guesses with correct beating present and absent', () {
    final states = petakateLetterPadKeyStates([
      const PetakateGuess(
        guess: 'ABAC',
        tiles: [
          PetakateTileState.absent,
          PetakateTileState.present,
          PetakateTileState.correct,
          PetakateTileState.absent,
        ],
      ),
      const PetakateGuess(
        guess: 'BZZZ',
        tiles: [
          PetakateTileState.absent,
          PetakateTileState.absent,
          PetakateTileState.absent,
          PetakateTileState.absent,
        ],
      ),
    ]);

    expect(states['A'], LetterPadKeyState.correct);
    expect(states['B'], LetterPadKeyState.present);
    expect(states['C'], LetterPadKeyState.absent);
    expect(states['Z'], LetterPadKeyState.absent);
  });
}
