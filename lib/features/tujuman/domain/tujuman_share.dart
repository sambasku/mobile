import '../../../core/constants/env.dart';
import '../../../core/models/external_link.dart';
import 'tujuman_models.dart';

String tujumanTileEmoji(TujumanTileState state) => switch (state) {
      TujumanTileState.correct => '🟩',
      TujumanTileState.present => '🟨',
      TujumanTileState.absent => '⬜',
    };

String buildTujumanShareText({
  required TujumanMode mode,
  required List<TujumanGuess> guesses,
  String? date,
}) {
  final header = mode == TujumanMode.practice
      ? 'Tujuman Latihan'
      : 'Tujuman ${date ?? ''}'.trim();
  final rows = guesses
      .map((g) => g.tiles.map(tujumanTileEmoji).join())
      .join('\n');
  final base = Env.webAppUrl ?? 'https://sambasku.com';
  final link = withSambaskuUtm(Uri.parse(base)).toString();
  final parts = <String>[header];
  if (rows.isNotEmpty) parts.add(rows);
  parts.add(link);
  return parts.join('\n');
}