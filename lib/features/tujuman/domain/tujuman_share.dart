import '../../../core/constants/env.dart';
import '../../../core/models/external_link.dart';
import 'tujuman_models.dart';

const kTujumanShareCaptionMax = 140;
const kJinyeBodyMax = 500;

String tujumanTileEmoji(TujumanTileState state) => switch (state) {
      TujumanTileState.correct => '🟩',
      TujumanTileState.present => '🟨',
      TujumanTileState.absent => '⬜',
    };

String buildTujumanShareText({
  required TujumanMode mode,
  required List<TujumanGuess> guesses,
  String? date,
  String? caption,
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
  var body = parts.join('\n');
  final trimmedCaption = caption?.trim() ?? '';
  if (trimmedCaption.isNotEmpty) {
    body = '$trimmedCaption\n$body';
  }
  return body;
}

String composeTujumanJinyeBody({
  required String template,
  String? caption,
}) {
  final trimmedCaption = caption?.trim() ?? '';
  if (trimmedCaption.isEmpty) return template;
  return '$template\n\n$trimmedCaption';
}