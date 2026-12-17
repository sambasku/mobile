import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/features/chat/presentation/widgets/chat_search_highlight.dart';

void main() {
  const base = TextStyle(color: Color(0xFF000000));
  const hit = TextStyle(color: Color(0xFF0000FF), fontWeight: FontWeight.w700);

  test('highlight substring case-insensitive', () {
    final span = buildChatSearchHighlightSpan(
      text: 'Halo Dunia Chat',
      query: 'dunia',
      baseStyle: base,
      highlightStyle: hit,
    );
    final children = span.children!.cast<TextSpan>();
    expect(children, hasLength(3));
    expect(children[0].text, 'Halo ');
    expect(children[1].text, 'Dunia');
    expect(children[1].style?.fontWeight, FontWeight.w700);
    expect(children[2].text, ' Chat');
  });

  test('no match → satu child plain', () {
    final span = buildChatSearchHighlightSpan(
      text: 'halo',
      query: 'xyz',
      baseStyle: base,
      highlightStyle: hit,
    );
    final children = span.children!.cast<TextSpan>();
    expect(children, hasLength(1));
    expect(children.single.text, 'halo');
    expect(children.single.style?.fontWeight, isNull);
  });
}
