import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/services/app_icon_badge.dart';
import 'package:sambasku_mobile/core/services/local_notifications.dart';
import 'package:sambasku_mobile/core/services/notification_service.dart';

const _badgeChannel = MethodChannel('app_badge_plus');

typedef _Shown = ({
  int id,
  String title,
  String body,
  Map<String, String?> payload,
  String? imageUrl,
});

class _FakeLocalNotifications extends Fake implements LocalNotifications {
  bool allowed = true;
  final shown = <_Shown>[];

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
    required Map<String, String?> payload,
    String? imageUrl,
  }) async => shown.add((
    id: id,
    title: title,
    body: body,
    payload: payload,
    imageUrl: imageUrl,
  ));
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late _FakeLocalNotifications local;
  late List<int> badges;
  late int stale;

  setUp(() {
    final original = NotificationService.localNotifications;
    local = _FakeLocalNotifications();
    NotificationService.localNotifications = local;
    addTearDown(() => NotificationService.localNotifications = original);
    badges = [];
    messenger.setMockMethodCallHandler(_badgeChannel, (call) async {
      badges.add((call.arguments as Map)['count'] as int);
      return null;
    });
    stale = 0;
    NotificationService.onNotificationsMayHaveChanged = () => stale++;
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_badgeChannel, null);
    NotificationService.onNotificationsMayHaveChanged = null;
    NotificationService.onNotificationOpened = null;
  });

  test('pesan foreground tampil dengan argumen dari FCM', () async {
    const message = RemoteMessage(
      notification: RemoteNotification(title: 'Judul', body: 'Isi'),
      data: {
        'type': 'word',
        'image_url': 'https://example.test/a.webp',
        'unread_count': '3',
      },
    );
    await NotificationService.showForegroundNotification(message);
    await pumpEventQueue();

    final shown = local.shown.single;
    expect(shown.id, message.hashCode.abs() % 100000);
    expect(shown.title, 'Judul');
    expect(shown.body, 'Isi');
    expect(shown.payload, message.data);
    expect(shown.imageUrl, 'https://example.test/a.webp');
    expect(badges, [3]);
    expect(stale, 1);
  });

  test('badge_sync tidak menampilkan banner', () async {
    await NotificationService.showForegroundNotification(
      const RemoteMessage(
        notification: RemoteNotification(title: 'x'),
        data: {'type': 'badge_sync', 'unread_count': '150'},
      ),
    );
    await pumpEventQueue();

    expect(local.shown, isEmpty);
    expect(badges, [kAppIconBadgeMax]);
    expect(stale, 1);
  });

  test('izin ditolak: tanpa banner, inbox tetap disegarkan', () async {
    local.allowed = false;
    await NotificationService.showForegroundNotification(
      const RemoteMessage(notification: RemoteNotification(title: 'x')),
    );
    expect(local.shown, isEmpty);
    expect(stale, 1);
  });

  test('tap banner meneruskan payload ke onNotificationOpened', () {
    final opened = <Map<String, String?>>[];
    NotificationService.onNotificationOpened = opened.add;

    NotificationService.onLocalNotificationTap({'type': 'word'});
    NotificationService.onLocalNotificationTap(const {});

    expect(opened, [
      {'type': 'word'},
    ]);
    expect(stale, 2);
  });
}
