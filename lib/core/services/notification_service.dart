import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_icon_badge.dart';
import 'device_registration_holder.dart';
import 'local_notifications.dart';
import 'notification_navigation.dart';

const _fcmDataBadgeSync = 'badge_sync';

/// Apa yang harus dilakukan shortcut "Izinkan notifikasi" di profil.
enum NotificationAllowAction {
  /// OS sudah mengizinkan. Shortcut disembunyikan.
  alreadyAllowed,

  /// Belum pernah ditolak permanen. Tampilkan dialog sistem.
  request,

  /// Ditolak permanen atau dibatasi. Dialog sistem tidak muncul lagi.
  openSettings,
}

/// [osAllowed] dari [LocalNotifications.isAllowed].
/// [permanentlyDenied] dari status OS (ditolak permanen atau restricted).
NotificationAllowAction notificationAllowAction({
  required bool osAllowed,
  required bool permanentlyDenied,
}) {
  if (osAllowed) return NotificationAllowAction.alreadyAllowed;
  if (permanentlyDenied) return NotificationAllowAction.openSettings;
  return NotificationAllowAction.request;
}

/// Foreground FCM → [LocalNotifications] (banner saat app dibuka).
/// Permission diminta dari onboarding slide 3 atau shortcut profil,
/// bukan di cold start.
///
/// [onNotificationsMayHaveChanged] di-set dari bootstrap (`main`) agar
/// cache Riverpod (inbox + unread) di-invalidate tanpa `core` mengimpor
/// provider fitur.
class NotificationService {
  NotificationService._();

  /// Diganti di tes. Dev tool Local Notif Test memakai instance yang sama.
  static LocalNotifications localNotifications = LocalNotifications();

  /// Dipanggil saat FCM foreground / tap / resume dari background.
  static VoidCallback? onNotificationsMayHaveChanged;

  /// Navigasi dari tap notifikasi (di-set di `main` setelah router siap).
  static void Function(Map<String, String?> payload)? onNotificationOpened;

  static bool _lifecycleAttached = false;
  static bool _initialMessageHandled = false;
  static final _lifecycleObserver = _NotificationLifecycleObserver();

  /// Init channel + listener tanpa meminta izin OS.
  static Future<void> init() async {
    await localNotifications.init(onTap: onLocalNotificationTap);

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // Foreground banner di-render konsisten via LocalNotifications (onMessage),
      // jadi matikan alert/sound bawaan APNs saat app di foreground agar tidak ganda.
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: false,
            badge: true,
            sound: false,
          );
    }

    FirebaseMessaging.onMessage.listen(showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_onRemoteMessageOpened);

    debugPrint('NotificationService initialized');
  }

  /// Cold start dari tap notifikasi (FCM atau banner lokal). Panggil setelah
  /// [runApp].
  static Future<void> handleInitialMessage() async {
    if (_initialMessageHandled) return;
    _initialMessageHandled = true;
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      _onRemoteMessageOpened(initial);
      return;
    }
    final launchPayload = await localNotifications.launchPayload();
    if (launchPayload != null) onLocalNotificationTap(launchPayload);
  }

  /// Pasang observer resume setelah [ProviderContainer] siap.
  /// Background FCM tidak punya akses ke container UI; resume menutup gap itu.
  static void attachAppLifecycle() {
    if (_lifecycleAttached) return;
    _lifecycleAttached = true;
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
  }

  /// Status shortcut profil. Web selalu [NotificationAllowAction.alreadyAllowed]
  /// supaya tile tidak muncul (FCM tidak dipakai di preview web).
  static Future<NotificationAllowAction> currentAllowAction() async {
    if (kIsWeb) return NotificationAllowAction.alreadyAllowed;
    final osAllowed = await localNotifications.isAllowed();
    if (osAllowed) return NotificationAllowAction.alreadyAllowed;
    final status = await Permission.notification.status;
    return notificationAllowAction(
      osAllowed: false,
      permanentlyDenied: status.isPermanentlyDenied || status.isRestricted,
    );
  }

  /// Dipanggil dari onboarding slide 3 dan shortcut profil. Mengembalikan
  /// langkah berikutnya setelah dialog sistem dijawab.
  static Future<NotificationAllowAction> requestPermissions() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    final action = await actionAfterRequest();
    await DeviceRegistrationHolder.instance?.refreshFcmTokenAndRegister();
    return action;
  }

  /// Di Android, [currentAllowAction] tidak bisa mengenali "ditolak permanen".
  /// Setelah izin diminta baru ketahuan: masih ditolak dan OS tidak menyarankan
  /// penjelasan berarti dialog tidak akan muncul lagi. Android 12 ke bawah
  /// selalu masuk sini karena tidak punya dialog izin notifikasi.
  @visibleForTesting
  static Future<NotificationAllowAction> actionAfterRequest() async {
    final action = await currentAllowAction();
    if (action != NotificationAllowAction.request ||
        defaultTargetPlatform != TargetPlatform.android) {
      return action;
    }
    return await Permission.notification.shouldShowRequestRationale
        ? NotificationAllowAction.request
        : NotificationAllowAction.openSettings;
  }

  static bool _handleBadgeSyncMessage(RemoteMessage message) {
    if (message.data['type'] != _fcmDataBadgeSync) return false;
    final count = unreadCountFromFcmData(message.data) ?? 0;
    unawaited(syncAppIconBadge(count));
    _notifyCachesStale();
    return true;
  }

  /// Listener [FirebaseMessaging.onMessage]. Dipanggil juga oleh dev tool
  /// Local Notif Test dengan pesan tiruan.
  static Future<void> showForegroundNotification(RemoteMessage message) async {
    if (_handleBadgeSyncMessage(message)) return;

    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] as String?;
    final body = notification?.body ?? message.data['body'] as String?;
    if (title == null && body == null) return;

    // Cek izin - bila tidak ada, skip buat hindari INSUFFICIENT_PERMISSIONS
    final isAllowed = await localNotifications.isAllowed();
    if (!isAllowed) {
      debugPrint('Foreground notification skipped (notifications not allowed)');
      _notifyCachesStale(); // Invalidasi inbox walau tidak tampil notifikasi
      return;
    }

    final imageUrl =
        message.data['image_url']?.toString() ??
        notification?.android?.imageUrl ??
        notification?.apple?.imageUrl;

    await localNotifications.show(
      id: message.hashCode.abs() % 100000,
      title: title ?? 'SambasKu',
      body: body ?? '',
      payload: message.data.map((k, v) => MapEntry(k, v.toString())),
      imageUrl: imageUrl,
    );

    final badgeUnread = unreadCountFromFcmData(message.data);
    if (badgeUnread != null) {
      unawaited(syncAppIconBadge(badgeUnread));
    }

    // Banner tampil ≠ cache inbox/unread ikut berubah - invalidate di sini.
    _notifyCachesStale();
  }

  static void _notifyCachesStale() {
    onNotificationsMayHaveChanged?.call();
  }

  static void _onRemoteMessageOpened(RemoteMessage message) {
    debugPrint('Notification opened (FCM): ${message.data}');
    if (_handleBadgeSyncMessage(message)) return;
    _notifyCachesStale();
    final payload = message.data.map((k, v) => MapEntry(k, v.toString()));
    final handler = onNotificationOpened;
    if (handler != null) {
      handler(payload);
    } else {
      navigateFromNotificationPayload(payload);
    }
  }

  @visibleForTesting
  static void onLocalNotificationTap(Map<String, String?> payload) {
    debugPrint('Notification tapped: $payload');
    _notifyCachesStale();
    if (payload.isEmpty) return;
    final handler = onNotificationOpened;
    if (handler != null) {
      handler(payload);
    } else {
      navigateFromNotificationPayload(payload);
    }
  }
}

/// Shade/dialog hanya [AppLifecycleState.inactive]. Refresh inbox hanya
/// setelah app benar-benar background ([AppLifecycleState.paused] atau
/// [AppLifecycleState.hidden]).
///
/// ponytail: OEM yang mengirim `paused` saat shade tetap refetch.
/// Upgrade: abaikan background yang lebih singkat dari ~1 detik.
class NotificationResumeTracker {
  bool _backgrounded = false;

  /// True bila inbox perlu di-invalidate.
  bool onLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _backgrounded = true;
        return false;
      case AppLifecycleState.resumed:
        final refresh = _backgrounded;
        _backgrounded = false;
        return refresh;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        return false;
    }
  }
}

class _NotificationLifecycleObserver with WidgetsBindingObserver {
  final _tracker = NotificationResumeTracker();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_tracker.onLifecycle(state)) {
      NotificationService.onNotificationsMayHaveChanged?.call();
    }
  }
}
