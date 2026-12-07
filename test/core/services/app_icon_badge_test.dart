import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/services/app_icon_badge.dart';

void main() {
  group('clampAppIconBadgeCount', () {
    test('clamps to 0–99', () {
      expect(clampAppIconBadgeCount(-1), 0);
      expect(clampAppIconBadgeCount(0), 0);
      expect(clampAppIconBadgeCount(42), 42);
      expect(clampAppIconBadgeCount(99), 99);
      expect(clampAppIconBadgeCount(150), 99);
    });
  });

  group('unreadCountFromFcmData', () {
    test('parses unread_count string', () {
      expect(
        unreadCountFromFcmData({'unread_count': '7'}),
        7,
      );
    });

    test('badge_sync payload', () {
      expect(
        unreadCountFromFcmData({
          'type': 'badge_sync',
          'unread_count': '12',
        }),
        12,
      );
    });

    test('missing or invalid returns null', () {
      expect(unreadCountFromFcmData({}), isNull);
      expect(unreadCountFromFcmData({'unread_count': ''}), isNull);
      expect(unreadCountFromFcmData({'unread_count': 'x'}), isNull);
    });
  });
}