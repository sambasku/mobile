import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/services/local_notifications.dart';
import 'package:sambasku_mobile/core/services/notification_service.dart';

const _permissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

class _FakeLocalNotifications extends Fake implements LocalNotifications {
  _FakeLocalNotifications(this.allowed);

  final bool allowed;

  @override
  Future<bool> isAllowed() async => allowed;
}

void main() {
  test('sudah diizinkan: shortcut tidak perlu aksi', () {
    expect(
      notificationAllowAction(osAllowed: true, permanentlyDenied: false),
      NotificationAllowAction.alreadyAllowed,
    );
    expect(
      notificationAllowAction(osAllowed: true, permanentlyDenied: true),
      NotificationAllowAction.alreadyAllowed,
    );
  });

  test('belum ditolak permanen: minta dialog sistem', () {
    expect(
      notificationAllowAction(osAllowed: false, permanentlyDenied: false),
      NotificationAllowAction.request,
    );
  });

  test('ditolak permanen: buka pengaturan', () {
    expect(
      notificationAllowAction(osAllowed: false, permanentlyDenied: true),
      NotificationAllowAction.openSettings,
    );
  });

  group('setelah izin diminta', () {
    final messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

    Future<NotificationAllowAction> after({
      required TargetPlatform platform,
      required bool allowed,
      int status = 0, // PermissionStatus.denied
      bool rationale = false,
    }) async {
      final original = NotificationService.localNotifications;
      NotificationService.localNotifications = _FakeLocalNotifications(allowed);
      debugDefaultTargetPlatformOverride = platform;
      messenger.setMockMethodCallHandler(
        _permissionChannel,
        (call) async =>
            call.method == 'checkPermissionStatus' ? status : rationale,
      );
      addTearDown(() {
        NotificationService.localNotifications = original;
        debugDefaultTargetPlatformOverride = null;
        messenger.setMockMethodCallHandler(_permissionChannel, null);
      });
      return NotificationService.actionAfterRequest();
    }

    test('Android ditolak sekali: masih bisa minta lagi', () async {
      expect(
        await after(
          platform: TargetPlatform.android,
          allowed: false,
          rationale: true,
        ),
        NotificationAllowAction.request,
      );
    });

    test('Android ditolak permanen atau 12 ke bawah: Pengaturan', () async {
      expect(
        await after(platform: TargetPlatform.android, allowed: false),
        NotificationAllowAction.openSettings,
      );
    });

    test('Android diizinkan', () async {
      expect(
        await after(platform: TargetPlatform.android, allowed: true),
        NotificationAllowAction.alreadyAllowed,
      );
    });

    test('iOS ditolak: Pengaturan dari status OS', () async {
      expect(
        await after(platform: TargetPlatform.iOS, allowed: false, status: 4),
        NotificationAllowAction.openSettings,
      );
    });
  });
}
