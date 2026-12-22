import 'package:app_badge_plus/app_badge_plus.dart';
import 'package:flutter/foundation.dart';

/// Angka maksimum di icon launcher (iOS / OEM Android).
const int kAppIconBadgeMax = 99;

int clampAppIconBadgeCount(int count) =>
    count.clamp(0, kAppIconBadgeMax);

/// Parse [unread_count] dari data FCM (alert atau `badge_sync`).
int? unreadCountFromFcmData(Map<String, dynamic> data) {
  final raw = data['unread_count'];
  if (raw == null) return null;
  return int.tryParse(raw.toString());
}

/// Sinkronkan badge icon launcher dengan jumlah unread inbox. 0 = hapus.
/// Dipanggil juga dari isolate background FCM.
Future<void> syncAppIconBadge(int count) async {
  if (kIsWeb) return;
  try {
    await AppBadgePlus.updateBadge(clampAppIconBadgeCount(count));
  } catch (e, st) {
    debugPrint('syncAppIconBadge failed: $e\n$st');
  }
}
