/// Satu pilihan dari GET /api/v1/lemma-definitions/lookup → suggestions[].
class KbbiSuggestion {
  const KbbiSuggestion({
    required this.id,
    required this.lemma,
    required this.homonymIndex,
    required this.senseIndex,
    required this.definition,
    this.wordClassCode,
    this.wordClassLabel,
  });

  final String id;
  final String lemma;
  final int homonymIndex;
  final int senseIndex;
  final String definition;
  final String? wordClassCode;
  final String? wordClassLabel;
}
