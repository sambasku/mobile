import '../../../shared/utils/parse_hashtags.dart';

/// Ubah `#tag` valid di markdown jadi tautan relatif `/hashtags/:tag`
/// supaya [AppMarkdownView] bisa navigasi lewat `onTapLink`.
String linkifyBekesahHashtags(String markdown) {
  final spans = parseHashtagSpans(markdown);
  if (spans.isEmpty) return markdown;
  final buf = StringBuffer();
  var last = 0;
  for (final span in spans) {
    if (span.start < last) continue;
    buf.write(markdown.substring(last, span.start));
    final display = markdown.substring(span.start, span.end);
    buf.write('[$display](/hashtags/${span.tag})');
    last = span.end;
  }
  if (last < markdown.length) {
    buf.write(markdown.substring(last));
  }
  return buf.toString();
}

/// Path `/hashtags/:tag` dari URI tautan markdown (relatif atau absolut).
String? bekesahHashtagTagFromUri(Uri uri) {
  final segs = uri.pathSegments;
  if (segs.length >= 2 && segs[segs.length - 2] == 'hashtags') {
    final tag = segs.last.trim().toLowerCase();
    if (tag.isNotEmpty) return tag;
  }
  if (segs.length == 1 && uri.host == 'hashtags') {
    final tag = segs.first.trim().toLowerCase();
    if (tag.isNotEmpty) return tag;
  }
  return null;
}
