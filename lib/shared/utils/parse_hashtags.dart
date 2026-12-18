/// Parser hashtag `#tag` - kontrak sama API (`parse-hashtags.ts`).
///
/// Tag valid: `[a-z]+` setelah strip `#` + lower-case; max 50; max 30 unik/teks.
/// Digit/`_`/simbol di token → bukan hashtag. `#` di dalam URL diabaikan.
library;

const int hashtagMaxLen = 50;
const int hashtagMaxPerPost = 30;

final RegExp _hashtagStart = RegExp(r'(^|[^a-zA-Z0-9_])#');
final RegExp _letter = RegExp(r'[a-zA-Z]');
final RegExp _alnumUnderscore = RegExp(r'[a-zA-Z0-9_]');
final RegExp _space = RegExp(r'\s');
final RegExp _httpScheme = RegExp(r'https?:\/\/', caseSensitive: false);
final RegExp _tagNormalized = RegExp(r'^[a-z]+$');

/// Satu kemunculan `#tag` di teks (untuk highlight / tap).
class HashtagSpan {
  const HashtagSpan({
    required this.start,
    required this.end,
    required this.tag,
  });

  /// Index karakter `#`.
  final int start;

  /// Exclusive setelah huruf terakhir tag.
  final int end;

  /// Tag ternormalisasi (tanpa `#`, lower a-z).
  final String tag;
}

bool _isHashInsideUrl(String text, int hashIndex) {
  var start = hashIndex - 1;
  while (start >= 0 && !_space.hasMatch(text[start])) {
    start--;
  }
  start++;
  final beforeHash = text.substring(start, hashIndex);
  return _httpScheme.hasMatch(beforeHash);
}

String? _readTagAt(String text, int from) {
  var i = from;
  while (i < text.length && _letter.hasMatch(text[i])) {
    i++;
  }
  final raw = text.substring(from, i);
  if (raw.isEmpty) return null;
  if (i < text.length && _alnumUnderscore.hasMatch(text[i])) return null;
  final normalized = raw.toLowerCase();
  if (!_tagNormalized.hasMatch(normalized)) return null;
  if (normalized.length > hashtagMaxLen) return null;
  return normalized;
}

/// Semua span `#tag` valid (termasuk duplikat posisi), urut start.
List<HashtagSpan> parseHashtagSpans(String text) {
  final out = <HashtagSpan>[];
  for (final match in _hashtagStart.allMatches(text)) {
    final prefix = match.group(1) ?? '';
    final hashIndex = match.start + prefix.length;
    if (_isHashInsideUrl(text, hashIndex)) continue;

    final tag = _readTagAt(text, hashIndex + 1);
    if (tag == null) continue;
    out.add(
      HashtagSpan(
        start: hashIndex,
        end: hashIndex + 1 + tag.length,
        tag: tag,
      ),
    );
  }
  return out;
}

/// Kandidat unik (urutan kemunculan pertama), cap [hashtagMaxPerPost].
List<String> parseHashtagCandidates(String text) {
  final out = <String>[];
  final seen = <String>{};
  for (final span in parseHashtagSpans(text)) {
    if (!seen.add(span.tag)) continue;
    out.add(span.tag);
    if (out.length >= hashtagMaxPerPost) break;
  }
  return out;
}
