abstract interface class DeviceRepository {
  Future<void> registerDevice({
    required String udid,
    required String fcmToken,
    String platform = 'android',
  });

  Future<void> revokeDevice({required String udid});
}
