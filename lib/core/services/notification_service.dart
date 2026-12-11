import 'dart:async';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import 'app_icon_badge.dart';
import 'device_registration_holder.dart';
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

/// [osAllowed] dari channel Awesome Notifications.
/// [permanentlyDenied] dari status OS (ditolak permanen atau restricted).
NotificationAllowAction notificationAllowAction({
  required bool osAllowed,
  required bool permanentlyDenied,
}) {
  if (osAllowed) return NotificationAllowAction.alreadyAllowed;
  if (permanentlyDenied) return NotificationAllowAction.openSettings;
  return NotificationAllowAction.request;
}

/// Foreground FCM → Awesome Notifications (in-app saat app dibuka).
/// Permission diminta dari onboarding slide 3 atau shortcut profil,
/// bukan di cold start.
///
/// [onNotificationsMayHaveChanged] di-set dari bootstrap (`main`) agar
/// cache Riverpod (inbox + unread) di-invalidate tanpa `core` mengimpor
/// provider fitur.
class NotificationService {
  NotificationService._();

  static const _channelKey = 'sambasku_notifications';

  /// Dipanggil saat FCM foreground / tap / resume dari background.
  static VoidCallback? onNotificationsMayHaveChanged;

  /// Navigasi dari tap notifikasi (di-set di `main` setelah router siap).
  static void Function(Map<String, String?> payload)? onNotificationOpened;

  static bool _lifecycleAttached = false;
  static bool _initialMessageHandled = false;
  static final _lifecycleObserver = _NotificationLifecycleObserver();

  /// Init channel + listener tanpa meminta izin OS.
  static Future<void> init() async {
    await AwesomeNotifications().initialize(null, [
      NotificationChannel(
        channelKey: _channelKey,
        channelName: 'SambasKu',
        channelDescription: 'Notifikasi dari SambasKu',
        defaultColor: const Color(0xFF0F766E),
        ledColor: Colors.white,
        importance: NotificationImportance.High,
        channelShowBadge: true,
        playSound: true,
      ),
    ], debug: kDebugMode);

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      // Foreground banner di-render konsisten via AwesomeNotifications (onMessage),
      // jadi matikan alert/sound bawaan APNs saat app di foreground agar tidak ganda.
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: false,
            badge: true,
            sound: false,
          );
    }

    FirebaseMessaging.onMessage.listen(_showForegroundNotification);
    FirebaseMessaging.onMessageOpenedApp.listen(_onRemoteMessageOpened);

    AwesomeNotifications().setListeners(
      onActionReceivedMethod: _onActionReceived,
    );

    debugPrint('NotificationService initialized (awesome_notifications)');
  }

  /// Cold start dari tap notifikasi (FCM). Panggil setelah [runApp].
  static Future<void> handleInitialMessage() async {
    if (_initialMessageHandled) return;
    _initialMessageHandled = true;
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      _onRemoteMessageOpened(initial);
    }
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
    final osAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (osAllowed) return NotificationAllowAction.alreadyAllowed;
    final status = await Permission.notification.status;
    return notificationAllowAction(
      osAllowed: false,
      permanentlyDenied: status.isPermanentlyDenied || status.isRestricted,
    );
  }

  /// Dipanggil dari onboarding slide 3 dan shortcut profil.
  static Future<void> requestPermissions() async {
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    final allowed = await AwesomeNotifications().isNotificationAllowed();
    if (!allowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
    await DeviceRegistrationHolder.instance?.refreshFcmTokenAndRegister();
  }

  static bool _handleBadgeSyncMessage(RemoteMessage message) {
    if (message.data['type'] != _fcmDataBadgeSync) return false;
    final count = unreadCountFromFcmData(message.data) ?? 0;
    unawaited(syncAppIconBadge(count));
    _notifyCachesStale();
    return true;
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    if (_handleBadgeSyncMessage(message)) return;

    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] as String?;
    final body = notification?.body ?? message.data['body'] as String?;
    if (title == null && body == null) return;

    // Cek izin - bila tidak ada, skip buat hindari INSUFFICIENT_PERMISSIONS
    final isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      debugPrint('Foreground notification skipped (notifications not allowed)');
      _notifyCachesStale(); // Invalidasi inbox walau tidak tampil notifikasi
      return;
    }

    final imageUrl =
        message.data['image_url']?.toString() ??
        notification?.android?.imageUrl ??
        notification?.apple?.imageUrl;

    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: message.hashCode.abs() % 100000,
        channelKey: _channelKey,
        title: title ?? 'SambasKu',
        body: body ?? '',
        payload: message.data.map((k, v) => MapEntry(k, v.toString())),
        notificationLayout: hasImage
            ? NotificationLayout.BigPicture
            : NotificationLayout.Default,
        bigPicture: hasImage ? imageUrl : null,
      ),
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

  @pragma('vm:entry-point')
  static Future<void> _onActionReceived(ReceivedAction action) async {
    debugPrint('Notification tapped: ${action.payload}');
    _notifyCachesStale();
    final payload = action.payload;
    if (payload == null || payload.isEmpty) return;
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
