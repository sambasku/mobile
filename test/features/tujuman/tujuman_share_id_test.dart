import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_share_id.dart';

void main() {
  group('tujumanShareEventId (#512)', () {
    test('strip satu prefix tujuman:', () {
      expect(
        tujumanShareEventId('tujuman:01ABC000000000000000000001'),
        '01ABC000000000000000000001',
      );
    });

    test('ULID polos no-op', () {
      expect(
        tujumanShareEventId('01ABC000000000000000000001'),
        '01ABC000000000000000000001',
      );
    });

    test('trim whitespace', () {
      expect(
        tujumanShareEventId('  tujuman:01ABC000000000000000000001  '),
        '01ABC000000000000000000001',
      );
    });

    test('daily/practice tetap utuh', () {
      expect(tujumanShareEventId('daily'), 'daily');
      expect(tujumanShareEventId('practice'), 'practice');
    });

    test('double-prefix strip sekali', () {
      expect(
        tujumanShareEventId('tujuman:tujuman:01ABC'),
        'tujuman:01ABC',
      );
    });
  });
}
