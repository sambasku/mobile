import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/widgets/thread_message.dart';

void main() {
  group('trimThreadUrlMatch', () {
    test('potong tanda baca trailing', () {
      expect(
        trimThreadUrlMatch('https://sambasku.com/path.'),
        'https://sambasku.com/path',
      );
      expect(
        trimThreadUrlMatch('https://sambasku.com/)'),
        'https://sambasku.com/',
      );
    });
  });

  group('parseThreadUrlToken', () {
    test('https valid', () {
      expect(
        parseThreadUrlToken('https://sambasku.com/a'),
        Uri.parse('https://sambasku.com/a'),
      );
    });

    test('http dinaikkan ke https', () {
      expect(
        parseThreadUrlToken('http://example.com/x'),
        Uri.parse('https://example.com/x'),
      );
    });

    test('bukan URL / skema lain → null', () {
      expect(parseThreadUrlToken('example.com'), isNull);
      expect(parseThreadUrlToken('ftp://x.com'), isNull);
      expect(parseThreadUrlToken(''), isNull);
    });
  });

  group('threadUrlPattern', () {
    test('hanya cocok token berkema', () {
      const body = 'lihat https://sambasku.com dan example.com ya';
      final matches = threadUrlPattern.allMatches(body).toList();
      expect(matches, hasLength(1));
      expect(matches.first.group(0), 'https://sambasku.com');
    });
  });
}
