import '../../../core/constants/env.dart';
import '../../../core/models/external_link.dart';
import 'petakate_models.dart';

String petakateTileEmoji(PetakateTileState state) => switch (state) {
      PetakateTileState.correct => '🟩',
      PetakateTileState.present => '🟨',
      PetakateTileState.absent => '⬜',
    };

String buildPetakateShareText({
  required PetakateMode mode,
  required List<PetakateGuess> guesses,
  String? date,
}) {
  final header = mode == PetakateMode.practice
      ? 'Petakate Latihan'
      : 'Petakate ${date ?? ''}'.trim();
  final rows = guesses
      .map((g) => g.tiles.map(petakateTileEmoji).join())
      .join('\n');
  final base = Env.webAppUrl ?? 'https://sambasku.com';
  final link = withSambaskuUtm(Uri.parse(base)).toString();
  final parts = <String>[header];
  if (rows.isNotEmpty) parts.add(rows);
  parts.add(link);
  return parts.join('\n');
}