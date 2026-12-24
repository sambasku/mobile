/// Nilai wire `q_match` pada GET /api/v1/words/search (mobile#579).
enum LemmaSearchMatchMode {
  contains('contains'),
  tokensAny('tokens_any');

  const LemmaSearchMatchMode(this.wireValue);

  final String wireValue;

  static LemmaSearchMatchMode fromWire(String? raw) =>
      raw == 'tokens_any' ? LemmaSearchMatchMode.tokensAny : LemmaSearchMatchMode.contains;
}

/// Urutan tampilan drawer; tambah mode #572 di sini.
const kLemmaSearchMatchModes = <LemmaSearchMatchMode>[
  LemmaSearchMatchMode.contains,
  LemmaSearchMatchMode.tokensAny,
];