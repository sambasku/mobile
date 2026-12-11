import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Angka maksimum di icon launcher (iOS / OEM Android).
const int kAppIconBadgeMax = 99;

/// Harus sama dengan [NotificationService] channel key.
const _badgeEngineChannelKey = 'sambasku_notifications';

bool _appIconBadgeEngineReady = false;

int clampAppIconBadgeCount(int count) =>
    count.clamp(0, kAppIconBadgeMax);

/// Parse [unread_count] dari data FCM (alert atau `badge_sync`).
int? unreadCountFromFcmData(Map<String, dynamic> data) {
  final raw = data['unread_count'];
  if (raw == null) return null;
  return int.tryParse(raw.toString());
}

/// Init minimal Awesome (isolate background / sebelum set counter).
Future<void> ensureAppIconBadgeEngineReady() async {
  if (kIsWeb || _appIconBadgeEngineReady) return;
  await AwesomeNotifications().initialize(null, [
    NotificationChannel(
      channelKey: _badgeEngineChannelKey,
      channelName: 'SambasKu',
      channelDescription: 'Notifikasi dari SambasKu',
      defaultColor: const Color(0xFF0F766E),
      ledColor: Colors.white,
      importance: NotificationImportance.High,
      channelShowBadge: true,
      playSound: true,
    ),
  ], debug: kDebugMode);
  _appIconBadgeEngineReady = true;
}

/// Sinkronkan badge icon launcher dengan jumlah unread inbox.
Future<void> syncAppIconBadge(int count) async {
  if (kIsWeb) return;

  await ensureAppIconBadgeEngineReady();
  final clamped = clampAppIconBadgeCount(count);
  try {
    if (clamped <= 0) {
      await AwesomeNotifications().resetGlobalBadge();
    } else {
      await AwesomeNotifications().setGlobalBadgeCounter(clamped);
    }
  } catch (e, st) {
    debugPrint('syncAppIconBadge failed: $e\n$st');
  }
}

/// Hanya untuk test: reset flag init antar test.
@visibleForTesting
void resetAppIconBadgeEngineForTest() {
  _appIconBadgeEngineReady = false;
}