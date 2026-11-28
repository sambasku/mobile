import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../features/device/domain/repositories/device_repository.dart';
import '../network/auth_token_storage.dart';
import 'device_id_service.dart';

const String kCampaignTopicAll = 'sambasku_campaigns';
const String kCampaignTopicAndroid = 'sambasku_campaigns_android';
const String kCampaignTopicIos = 'sambasku_campaigns_ios';

/// Platform device untuk kontrak API `device_tokens.platform` (`android` | `ios`).
String currentDevicePlatform() =>
    defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

/// Topic FCM spesifik platform untuk campaign bertarget platform.
String campaignTopicForPlatform(String platform) =>
    platform == 'ios' ? kCampaignTopicIos : kCampaignTopicAndroid;

/// Sync FCM token ke backend saat login / token refresh (pola jnn_mobile).
class DeviceRegistrationService {
  DeviceRegistrationService({
    required this._repository,
    required this._tokenStorage,
    required this._deviceIdService,
    required String initialFcmToken,
    this._platformOverride,
    Future<String?> Function()? getApnsToken,
    Future<String?> Function()? getFcmToken,
    Future<void> Function(String topic)? subscribeToTopic,
    Future<void> Function(String topic)? unsubscribeFromTopic,
    this._apnsRetryDelay = const Duration(milliseconds: 500),
  }) : _lastFcmToken = initialFcmToken,
       _getApnsTokenOverride = getApnsToken,
       _getFcmTokenOverride = getFcmToken,
       _subscribeToTopicOverride = subscribeToTopic,
       _unsubscribeFromTopicOverride = unsubscribeFromTopic;

  final DeviceRepository _repository;
  final AuthTokenStorage _tokenStorage;
  final DeviceIdService _deviceIdService;
  final String? _platformOverride;
  final Future<String?> Function()? _getApnsTokenOverride;
  final Future<String?> Function()? _getFcmTokenOverride;
  final Future<void> Function(String topic)? _subscribeToTopicOverride;
  final Future<void> Function(String topic)? _unsubscribeFromTopicOverride;
  final Duration _apnsRetryDelay;

  /// Lazy: di web preview (tanpa Firebase.initializeApp) akses getter ini
  /// tidak dieksekusi di konstruktor - [FirebaseMessaging.instance] throw
  /// kalau Firebase belum di-init.
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  String get _platform => _platformOverride ?? currentDevicePlatform();

  String _lastFcmToken;
  bool _revoking = false;
  StreamSubscription<bool>? _authSub;
  StreamSubscription<String>? _fcmSub;

  Future<void> start() async {
    final isAuth = await _tokenStorage.getIsAuth();
    if (isAuth) {
      await _register();
    }

    _authSub = _tokenStorage.authStateChanges.listen((isAuth) {
      if (isAuth) {
        _revoking = false;
        _register();
      }
    });

    // onRegistered (firebase_messaging 17) mengirim Firebase Installation ID,
    // bukan token FCM yang backend pakai untuk kirim push.
    // ignore: deprecated_member_use
    _fcmSub = _messaging.onTokenRefresh.listen((newToken) {
      _lastFcmToken = newToken;
      _registerIfAuth();
    });
  }

  /// Panggil sebelum clearTokens saat logout / session mati.
  Future<void> revokeBestEffort() async {
    _revoking = true;
    try {
      for (final topic in [
        kCampaignTopicAll,
        campaignTopicForPlatform(_platform),
      ]) {
        try {
          await _unsubscribeFromTopic(topic);
        } catch (e) {
          debugPrint('FCM topic unsubscribe ($topic) failed: $e');
        }
      }
      final udid = await _deviceIdService.getDeviceId();
      await _repository.revokeDevice(udid: udid);
    } catch (e) {
      debugPrint('device revoke failed: $e');
    }
  }

  /// Setelah user izinkan notifikasi (onboarding), sync token terbaru.
  Future<void> refreshFcmTokenAndRegister() async {
    await _registerIfAuth();
  }

  Future<void> _registerIfAuth() async {
    final isAuth = await _tokenStorage.getIsAuth();
    if (isAuth) await _register();
  }

  Future<String?> _ensureApnsTokenForIos() async {
    const maxAttempts = 3;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final apns = await _getApnsToken();
      if (apns != null && apns.isNotEmpty) return apns;
      if (attempt < maxAttempts - 1 && _apnsRetryDelay > Duration.zero) {
        await Future<void>.delayed(_apnsRetryDelay * (attempt + 1));
      }
    }
    return null;
  }

  Future<void> _register() async {
    if (_revoking) return;

    final platform = _platform;
    if (platform == 'ios') {
      final apnsToken = await _ensureApnsTokenForIos();
      if (apnsToken == null || apnsToken.isEmpty) {
        debugPrint(
          'device register skipped: APNs token belum tersedia (simulator / izin belum aktif)',
        );
        return;
      }
    }

    // Selalu ambil token terbaru. Cold start sering kosong karena izin
    // belum diberikan; login setelah Izinkan harus fetch ulang di sini.
    final fresh = await _getFcmToken() ?? '';
    if (fresh.isNotEmpty) {
      _lastFcmToken = fresh;
    }
    if (_lastFcmToken.isEmpty) {
      debugPrint('device register skipped: FCM token masih kosong');
      return;
    }

    final isAuth = await _tokenStorage.getIsAuth();
    if (!isAuth || _revoking) return;

    try {
      final udid = await _deviceIdService.getDeviceId();
      debugPrint(
        'device register: platform=$platform '
        'udid=${udid.substring(0, udid.length.clamp(0, 8))}... '
        'fcm=${_lastFcmToken.substring(0, _lastFcmToken.length.clamp(0, 12))}...',
      );
      await _repository.registerDevice(
        udid: udid,
        fcmToken: _lastFcmToken,
        platform: platform,
      );
      // Topic broadcast campaign (umum + spesifik platform).
      for (final topic in [
        kCampaignTopicAll,
        campaignTopicForPlatform(platform),
      ]) {
        try {
          await _subscribeToTopic(topic);
        } catch (e) {
          debugPrint('FCM topic subscribe ($topic) failed: $e');
        }
      }
    } catch (e) {
      debugPrint('device register failed: $e');
    }
  }

  Future<String?> _getApnsToken() =>
      _getApnsTokenOverride?.call() ?? _messaging.getAPNSToken();

  Future<String?> _getFcmToken() {
    if (_getFcmTokenOverride != null) return _getFcmTokenOverride();
    // getToken deprecated di firebase_messaging 17, penggantinya FID.
    // ignore: deprecated_member_use
    return _messaging.getToken();
  }

  Future<void> _subscribeToTopic(String topic) =>
      _subscribeToTopicOverride?.call(topic) ??
      _messaging.subscribeToTopic(topic);

  Future<void> _unsubscribeFromTopic(String topic) =>
      _unsubscribeFromTopicOverride?.call(topic) ??
      _messaging.unsubscribeFromTopic(topic);

  void dispose() {
    _authSub?.cancel();
    _fcmSub?.cancel();
  }
}
