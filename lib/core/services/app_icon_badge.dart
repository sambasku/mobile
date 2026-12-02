import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/foundation.dart';

/// Angka maksimum di icon launcher (iOS / OEM Android).
const int kAppIconBadgeMax = 99;

int clampAppIconBadgeCount(int count) =>
    count.clamp(0, kAppIconBadgeMax);

/// Sinkronkan badge icon launcher dengan jumlah unread inbox.
Future<void> syncAppIconBadge(int count) async {
  if (kIsWeb) return;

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