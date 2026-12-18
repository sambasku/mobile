import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/utils/parse_hashtags.dart';

void main() {
  group('parseHashtagCandidates', () {
    test('extract lower a-z tags in order, unique', () {
      expect(parseHashtagCandidates('Halo #Gawai dan #gawai #Sambas'), [
        'gawai',
        'sambas',
      ]);
    });

    test('rejects digit underscore and C# / URL fragments', () {
      expect(
        parseHashtagCandidates(
          'x #sambas2026 y C# z https://a.com/#frag #ok',
        ),
        ['ok'],
      );
    });

    test('caps at 30 and max length 50', () {
      final explicit = List.generate(35, (i) {
        final name =
            'tag${String.fromCharCode(97 + (i % 26))}${'x' * (i ~/ 26)}';
        return '#$name';
      }).join(' ');
      expect(parseHashtagCandidates(explicit), hasLength(30));
      expect(parseHashtagCandidates('#${'a' * 51}'), isEmpty);
      expect(parseHashtagCandidates('#${'a' * 50}'), ['a' * 50]);
    });
  });

  group('parseHashtagSpans', () {
    test('positions include hash mark', () {
      const text = 'hi #Gawai!';
      final spans = parseHashtagSpans(text);
      expect(spans, hasLength(1));
      expect(spans.first.tag, 'gawai');
      expect(spans.first.start, 3);
      expect(text.substring(spans.first.start, spans.first.end), '#Gawai');
    });
  });
}
