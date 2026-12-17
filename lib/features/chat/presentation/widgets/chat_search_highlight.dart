import 'package:material_ui/material_ui.dart';

/// Bangun [TextSpan] dengan substring [query] di-highlight (case-insensitive).
/// Hanya mode teks biasa - bukan URL/mention.
TextSpan buildChatSearchHighlightSpan({
  required String text,
  required String query,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final q = query.trim();
  if (q.isEmpty || text.isEmpty) {
    return TextSpan(text: text, style: baseStyle);
  }

  final lowerText = text.toLowerCase();
  final lowerQ = q.toLowerCase();
  final spans = <TextSpan>[];
  var start = 0;

  while (true) {
    final idx = lowerText.indexOf(lowerQ, start);
    if (idx < 0) {
      if (start < text.length) {
        spans.add(TextSpan(text: text.substring(start), style: baseStyle));
      }
      break;
    }
    if (idx > start) {
      spans.add(TextSpan(text: text.substring(start, idx), style: baseStyle));
    }
    spans.add(
      TextSpan(
        text: text.substring(idx, idx + q.length),
        style: highlightStyle,
      ),
    );
    start = idx + q.length;
  }

  if (spans.isEmpty) {
    return TextSpan(text: text, style: baseStyle);
  }
  return TextSpan(children: spans, style: baseStyle);
}
