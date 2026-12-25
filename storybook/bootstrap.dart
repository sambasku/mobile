// Penyimpanan tiruan bawaan plugin dipakai supaya storybook tidak pernah
// membaca atau menimpa sesi login di perangkat.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sambasku_mobile/app.dart';
import 'package:sambasku_mobile/core/i18n/locale_prefs.dart';
import 'package:sambasku_mobile/core/network/auth_token_storage.dart';
import 'package:sambasku_mobile/core/network/connectivity_provider.dart';
import 'package:sambasku_mobile/core/network/failover/api_host_resolver.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/router/app_router.dart';
import 'package:sambasku_mobile/core/theme/theme_mode_controller.dart';
import 'package:sambasku_mobile/features/dictionary/data/dataset/lemma_dataset_providers.dart';
import 'package:sambasku_mobile/features/dictionary/data/dataset/lemma_sticky_store.dart';
import 'package:sambasku_mobile/features/onboarding/data/onboarding_prefs.dart';
import 'package:sambasku_mobile/flavors.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sample_api.dart';
import 'stories.dart';

const _host = 'https://storybook.invalid';

/// Klien HTTP di luar dioProvider (gambar, dataset kamus) ikut diputus.
class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..findProxy = ((_) => 'DIRECT')
        ..connectionFactory = (_, _, _) =>
            throw const SocketException('Storybook berjalan tanpa jaringan');
}

/// Request pencarian yang dibatalkan ikut memindahkan kamus ke data lokal,
/// padahal storybook tidak punya data lokal.
class _NeverSticky extends LemmaStickyStore {
  @override
  bool get isActive => false;
}

/// Sekali di awal, pengganti `main()` aplikasi.
void initStorybook() {
  HttpOverrides.global = _NoNetwork();
  // Flavor production: tanpa label BETA dan logo staging di screenshot.
  F.appFlavor = Flavor.production;
  OnboardingPrefs.done = true;
  LocalePrefs.chosen = true;
  SharedPreferences.setMockInitialValues({
    'sessionUsername': 'dayang.sari',
    'sessionDisplayName': 'Dayang Sari',
    'sessionRole': 'user',
    'sessionUserId': 'u-dayang.sari',
    'tujuman_howto_seen': true,
  });
  FlutterSecureStorage.setMockInitialValues({
    'accessToken': 'contoh',
    'refreshToken': 'contoh',
  });
  PackageInfo.setMockInitialValues(
    appName: 'SambasKu',
    packageName: 'storybook',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  ApiHostResolver.instance.configure(primaryHost: _host, fallbackHosts: const []);
}

/// Aplikasi asli yang langsung terbuka di [story].
Future<Widget> buildStory(
  Story story, {
  required ThemeMode theme,
  required SampleApiAdapter api,
}) async {
  ThemeModeController.initial = theme;
  await AuthTokenStorage.instance.setIsAuth(story.loggedIn);
  // Router aplikasi statis. Tanpa ini, frame pertama masih membangun layar
  // cerita sebelumnya.
  final router = AppRouter.router;
  await router.routerDelegate.setNewRoutePath(
    router.configuration.findMatch(Uri.parse(story.route)),
  );
  router.go(story.route);
  return ProviderScope(
    key: UniqueKey(),
    retry: (_, _) => null,
    overrides: [
      dioProvider.overrideWithValue(
        Dio(BaseOptions(baseUrl: _host))..httpClientAdapter = api,
      ),
      isOfflineProvider.overrideWithValue(false),
      lemmaStickyStoreProvider.overrideWithValue(_NeverSticky()),
    ],
    child: const App(),
  );
}
