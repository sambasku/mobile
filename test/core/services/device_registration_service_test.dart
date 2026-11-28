import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/network/auth_token_storage.dart';
import 'package:sambasku_mobile/core/services/device_id_service.dart';
import 'package:sambasku_mobile/core/services/device_registration_service.dart';
import 'package:sambasku_mobile/features/device/domain/repositories/device_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDeviceRepository implements DeviceRepository {
  final List<({String udid, String fcmToken, String platform})> registered = [];
  final List<String> revoked = [];

  @override
  Future<void> registerDevice({
    required String udid,
    required String fcmToken,
    String platform = 'android',
  }) async {
    registered.add((udid: udid, fcmToken: fcmToken, platform: platform));
  }

  @override
  Future<void> revokeDevice({required String udid}) async {
    revoked.add(udid);
  }
}

class _FakeTokenStorage extends AuthTokenStorage {
  _FakeTokenStorage({required this.authed});

  final bool authed;

  @override
  Future<bool> getIsAuth() async => authed;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Android register mengirim platform android dan subscribe topic umum + android', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakeDeviceRepository();
    final subscribed = <String>[];

    final service = DeviceRegistrationService(
      repository: repo,
      tokenStorage: _FakeTokenStorage(authed: true),
      deviceIdService: DeviceIdService(prefs: prefs),
      initialFcmToken: '',
      platformOverride: 'android',
      getFcmToken: () async => 'fcm-android-123456',
      subscribeToTopic: (topic) async => subscribed.add(topic),
    );

    await service.refreshFcmTokenAndRegister();

    expect(repo.registered, hasLength(1));
    expect(repo.registered.single.platform, 'android');
    expect(repo.registered.single.fcmToken, 'fcm-android-123456');
    expect(subscribed, [kCampaignTopicAll, kCampaignTopicAndroid]);
  });

  test('iOS register menunggu APNs token, mengirim platform ios, dan subscribe topic ios', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakeDeviceRepository();
    final subscribed = <String>[];
    var apnsCalls = 0;

    final service = DeviceRegistrationService(
      repository: repo,
      tokenStorage: _FakeTokenStorage(authed: true),
      deviceIdService: DeviceIdService(prefs: prefs),
      initialFcmToken: '',
      platformOverride: 'ios',
      apnsRetryDelay: Duration.zero,
      getApnsToken: () async {
        apnsCalls++;
        return apnsCalls >= 2 ? 'apns-token-ready' : null;
      },
      getFcmToken: () async => 'fcm-ios-123456',
      subscribeToTopic: (topic) async => subscribed.add(topic),
    );

    await service.refreshFcmTokenAndRegister();

    expect(apnsCalls, 2);
    expect(repo.registered, hasLength(1));
    expect(repo.registered.single.platform, 'ios');
    expect(repo.registered.single.fcmToken, 'fcm-ios-123456');
    expect(subscribed, [kCampaignTopicAll, kCampaignTopicIos]);
  });

  test('iOS register skip aman bila APNs token tetap null (simulator)', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakeDeviceRepository();
    var fcmCalls = 0;

    final service = DeviceRegistrationService(
      repository: repo,
      tokenStorage: _FakeTokenStorage(authed: true),
      deviceIdService: DeviceIdService(prefs: prefs),
      initialFcmToken: '',
      platformOverride: 'ios',
      apnsRetryDelay: Duration.zero,
      getApnsToken: () async => null,
      getFcmToken: () async {
        fcmCalls++;
        return 'should-not-run';
      },
    );

    await service.refreshFcmTokenAndRegister();

    expect(fcmCalls, 0);
    expect(repo.registered, isEmpty);
  });

  test('revokeBestEffort unsubscribe topic umum + platform lalu revoke device', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = _FakeDeviceRepository();
    final unsubscribed = <String>[];

    final service = DeviceRegistrationService(
      repository: repo,
      tokenStorage: _FakeTokenStorage(authed: true),
      deviceIdService: DeviceIdService(prefs: prefs),
      initialFcmToken: '',
      platformOverride: 'ios',
      unsubscribeFromTopic: (topic) async => unsubscribed.add(topic),
    );

    await service.revokeBestEffort();

    expect(unsubscribed, [kCampaignTopicAll, kCampaignTopicIos]);
    expect(repo.revoked, hasLength(1));
  });
}
