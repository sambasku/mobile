import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/cache/cache_providers.dart';
import 'core/cache/evict_stale_image_assets.dart';
import 'core/i18n/locale_prefs.dart';
import 'core/network/auth_token_storage.dart';
import 'core/network/failover/api_host_resolver.dart';
import 'core/network/network_providers.dart';
import 'core/services/device_id_service.dart';
import 'core/services/device_registration_holder.dart';
import 'core/services/device_registration_service.dart';
import 'core/services/app_icon_badge.dart';
import 'core/services/notification_service.dart';
import 'core/services/notification_navigation.dart';
import 'core/services/analytics_service.dart';
import 'core/services/crashlytics_service.dart';
import 'core/theme/app_fonts.dart';
import 'core/theme/forui_palette_controller.dart';
import 'core/theme/font_scale_controller.dart';
import 'core/theme/theme_mode_controller.dart';
import 'core/utils/android_photo_picker_config.dart';
import 'core/utils/tabfreeze_log.dart';
import 'features/device/data/datasources/device_remote_datasource.dart';
import 'features/device/data/repositories/device_repository_impl.dart';
import 'features/dictionary/presentation/providers/search_history_provider.dart';
import 'features/notification/presentation/providers/notification_providers.dart';
import 'features/hot_topics/data/hot_topics_prefs.dart';
import 'features/onboarding/data/onboarding_prefs.dart';
import 'features/onboarding/data/speaker_status_prefs.dart';
import 'features/verifier_application/presentation/providers/verifier_application_providers.dart';
import 'flavors.dart';
import 'shared/dev_tool/dev_tool_overlay.dart';
import 'shared/dev_tool/exception_log/exception_log.dart';
import 'shared/dev_tool/local_notif_test/local_notif_test_log.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e, st) {
    debugPrint('FCM background: Firebase init failed: $e\n$st');
    return;
  }
  final unread = unreadCountFromFcmData(message.data);
  if (unread != null) {
    await syncAppIconBadge(unread);
    if (message.data['type'] == 'badge_sync') return;
  }
  debugPrint('Background message: ${message.messageId}');
}

/// Entry utama. Flavor dari:
/// - `--flavor staging|production` → inject FLUTTER_APP_FLAVOR
/// - atau `--dart-define=FLAVOR=...` (fallback lokal)
Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Tahan native splash sampai SplashPage siap navigasi (lihat splash_page.dart).
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  debugPrint('MILESTONE main-start'); // ignore: avoid_print

  AppFonts.registerLicenses();

  // Play Product Requirements (memory, Feb 2027): batasi image decode
  // cache Flutter. Default = 1000 entri / 100 MiB - terlalu longgar di
  // device 4 GB saat feed/foto/peta menumpuk bitmap.
  if (!kIsWeb) {
    final imageCache = PaintingBinding.instance.imageCache;
    imageCache.maximumSize = 200;
    imageCache.maximumSizeBytes = 48 << 20; // 48 MiB
  }

  // Issue mobile#164: targetSdk 36 -> Android 15+ memaksa edge-to-edge.
  // Aktifkan eksplisit supaya perilaku seragam di semua versi Android;
  // inset ditangani SafeArea internal FHeader/FBottomNavigationBar (Forui).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Issue mobile#385: aktifkan Photo Picker hanya di Android 13+ yang punya
  // handler ACTION_PICK_IMAGES. Android <= 12 memakai ACTION_GET_CONTENT
  // (tetap tanpa READ_MEDIA_*).
  await configureAndroidPhotoPicker();

  // Abaikan hasil; preWarm fire-and-forget untuk cold start map lebih cepat.
  // TextureView di Android diset per-widget lewat androidView di SambasMapView.
  MapLibreMap.preWarm();

  const flutterFlavor = String.fromEnvironment('FLUTTER_APP_FLAVOR');
  const dartFlavor = String.fromEnvironment('FLAVOR', defaultValue: 'staging');
  final flavorName = flutterFlavor.isNotEmpty ? flutterFlavor : dartFlavor;

  F.appFlavor = Flavor.values.firstWhere(
    (element) => element.name == flavorName,
    orElse: () => Flavor.staging,
  );

  // Daftar tier API harus siap SEBELUM dioProvider dibaca di bawah - Dio
  // mengambil baseUrl awalnya dari resolver.
  ApiHostResolver.instance.configureFromEnv();
  // Pilihan host user (tile "Server" di Profil) berlaku di SEMUA build:
  // itu preferensi produk, bukan lagi override dev tool.
  await ApiHostResolver.instance.loadSavedTier();

  // Prefs sebelum runApp: frame pertama = preferensi tersimpan, bukan
  // ThemeMode.system (ikut device) yang lalu jump setelah hydrate async.
  debugPrint('MILESTONE before-prefs'); // ignore: avoid_print
  final prefs = await SharedPreferences.getInstance();
  debugPrint('MILESTONE after-prefs'); // ignore: avoid_print
  await ThemeModeController.preload(prefs);
  await ForuiPaletteController.preload(prefs);
  await FontScaleController.preload(prefs);
  await LocalePrefs.preload(prefs);
  // #296: hapus sisa key disk lama; riwayat pencarian hanya in-memory.
  await SearchHistoryController.preload(prefs);
  await OnboardingPrefs.preload(prefs);
  await HotTopicsPrefs.preload(prefs);
  await SpeakerStatusPrefs.preload(prefs);

  // L1 response cache (sqflite) sebelum frame pertama - cold start
  // boleh menyajikan reference/WOTD dari disk.
  debugPrint('MILESTONE before-cache'); // ignore: avoid_print
  await initResponseCacheStore();
  debugPrint('MILESTONE after-cache'); // ignore: avoid_print

  // Firebase hanya Android/iOS (ada google-services.json / GoogleService-Info).
  // Web + desktop (macOS/Windows/Linux): preview UI - initializeApp tanpa
  // options native throw [core/no-options] / [core/not-initialized] (flavor
  // macOS tetap set FLUTTER_APP_FLAVOR, tapi plist tidak ikut).
  // Kalau native init gagal di HP: jangan hard-crash; UI tetap jalan.
  final firebaseSupported =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  var firebaseReady = false;
  if (firebaseSupported) {
    try {
      await Firebase.initializeApp();
      firebaseReady = true;
    } catch (e, st) {
      debugPrint(
        'Firebase.initializeApp failed. '
        'Cek --flavor staging|production + google-services / '
        'GoogleService-Info ikut di build.\n$e\n$st',
      );
    }
    if (firebaseReady) {
      // Crashlytics SEBELUM ExceptionLog staging supaya sheet chain ke
      // FlutterError.onError / PlatformDispatcher yang sudah di-set di sini.
      await CrashlyticsService.instance.init();
      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );
      // Izin notifikasi diminta di onboarding slide 3, bukan di cold start.
      await NotificationService.init();
      await AnalyticsService.instance.init();
    }
  }
  if (F.isStaging && !F.hideDevChrome) {
    // Staging sheet lokal: web/desktop/HP (juga saat Firebase gagal).
    installStagingExceptionLog();
  }

  // getToken() bisa beberapa detik di OEM tertentu. Jangan ditunggu sebelum
  // frame pertama - DeviceRegistrationService.start() (setelah frame)
  // sudah fetch token sendiri.

  // Container agar device repo memakai Dio yang sama (dengan AuthInterceptor).
  debugPrint('MILESTONE after-firebase'); // ignore: avoid_print
  final container = ProviderContainer(retry: (_, _) => null);
  final dio = container.read(dioProvider);
  final registrationService = DeviceRegistrationService(
    repository: DeviceRepositoryImpl(DeviceRemoteDatasource(dio)),
    tokenStorage: AuthTokenStorage.instance,
    deviceIdService: DeviceIdService(prefs: prefs),
    initialFcmToken: '',
  );
  DeviceRegistrationHolder.instance = registrationService;

  // Bridge FCM → Riverpod: keepAlive inbox/unread tidak auto-refetch.
  NotificationService.onNotificationsMayHaveChanged = () {
    container.invalidate(unreadNotificationCountControllerProvider);
    container.invalidate(notificationInboxListControllerProvider);
    // Status pengajuan verifikator ikut refresh saat approve/reject push masuk.
    container.invalidate(verifierApplicationProvider);
  };
  NotificationService.onNotificationOpened = (payload) {
    if (devToolsEnabled) LocalNotifTestLog.add('Tap diterima: $payload');
    // Tunggu frame supaya GoRouter sudah punya navigator.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigateFromNotificationPayload(payload);
    });
  };
  NotificationService.attachAppLifecycle();

  // retry: null = matikan auto-retry Riverpod 3 (default: 10x backoff ~47s).
  // Failure 4xx tidak transient - retry manual via tombol "Coba lagi" di UI;
  // satu-satunya retry bermakna (401 -> refresh sekali) sudah di AuthInterceptor.
  debugPrint('MILESTONE before-runApp'); // ignore: avoid_print
  runApp(UncontrolledProviderScope(container: container, child: const App()));

  // Watchdog diagnostik tab-freeze (staging/debug): heartbeat internal tiap
  // 2 detik (tanpa log per detak). Saat freeze terjadi lagi: heartbeat jalan = Dart hidup,
  // input diblokir barrier/navigator (keluarga sheet race); heartbeat
  // berhenti = event loop Dart wedged. Jeda >8s saat resumed (bukan
  // background/doze) tercatat ke ExceptionLog - terlihat di panel
  // DevTool tanpa perlu logcat.
  if (devToolsEnabled) {
    DateTime? lastBeat;
    DateTime? lastNonResumed;
    AppLifecycleListener(
      onStateChange: (s) {
        if (s != AppLifecycleState.resumed) lastNonResumed = DateTime.now();
      },
    );
    Timer.periodic(const Duration(seconds: 2), (_) {
      final now = DateTime.now();
      final last = lastBeat;
      lastBeat = now;
      if (last == null) return;
      final gap = now.difference(last);
      if (gap <= const Duration(seconds: 8)) return;
      // Jeda yang tumpang tindih periode non-resumed bukan wedge.
      final nonResumed = lastNonResumed;
      if (nonResumed != null && nonResumed.isAfter(last)) return;
      if (WidgetsBinding.instance.lifecycleState !=
          AppLifecycleState.resumed) {
        return;
      }
      tfLog('wedge gap=${gap.inSeconds}s');
      ExceptionLog.buffer.add(
        StateError('UI wedged ${gap.inSeconds}s (event loop Dart tertahan)'),
        StackTrace.current,
      );
    });
  }

  // HTTP register device SETELAH frame pertama. Kalau DevTool memaksa
  // tier 3 (Render tidur), menunggu 75s di sini sebelum runApp = ANR.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    // preview web / Firebase gagal: jangan sentuh FCM
    if (kIsWeb || !firebaseReady) {
      unawaited(evictStaleImageAssets(prefs));
      return;
    }
    unawaited(registrationService.start());
    unawaited(NotificationService.handleInitialMessage());
    unawaited(evictStaleImageAssets(prefs));
  });
}
