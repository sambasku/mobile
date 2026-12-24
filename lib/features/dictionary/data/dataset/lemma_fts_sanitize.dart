import '../../domain/entities/lemma_search_match_mode.dart';

/// Sanitasi query user untuk FTS5 MATCH (cegah inject `"` / operator).
String sanitizeFtsMatchQuery(
  String raw, {
  LemmaSearchMatchMode qMatch = LemmaSearchMatchMode.contains,
  int maxTokens = 8,
  int maxLen = 80,
}) {
  if (qMatch == LemmaSearchMatchMode.contains) {
    final phrase = _sanitizePhrase(raw, maxLen: maxLen);
    if (phrase.isEmpty) return '';
    return '"$phrase"';
  }
  return _sanitizePrefixTokens(raw, maxTokens: maxTokens, maxLen: maxLen);
}

String _sanitizePhrase(String raw, {required int maxLen}) {
  var input = raw.trim();
  if (input.isEmpty) return '';
  if (input.length > maxLen) input = input.substring(0, maxLen);
  input = input.replaceAll(RegExp(r'[\x00-\x1f]'), ' ');
  input = input.replaceAll(RegExp(r'''["*^:]'''), ' ');
  input = input.replaceAll(RegExp(r'\s+'), ' ').trim();
  return input;
}

String _sanitizePrefixTokens(String raw, {required int maxTokens, required int maxLen}) {
  var input = _sanitizePhrase(raw, maxLen: maxLen);
  if (input.isEmpty) return '';

  final tokens = input
      .split(' ')
      .where((t) => t.isNotEmpty)
      .take(maxTokens)
      .toList(growable: false);
  if (tokens.isEmpty) return '';

  // Prefix per token: "kong"*
  return tokens.map((t) => '"$t"*').join(' ');
}
