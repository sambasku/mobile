import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/brand_logo.dart';
import 'package:sambasku_mobile/shared/splash/presentation/splash_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_delegates.dart';

Future<void> _pump(WidgetTester tester, {Brightness brightness = Brightness.light}) async {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      child: FTheme(
        data: brightness == Brightness.dark
            ? foruiPalettes['zinc']!.dark.touch
            : foruiPalettes['zinc']!.light.touch,
        child: MaterialApp.router(
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          locale: appTestLocale,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pump();
  // Bootstrap jalan; splash masih tampil sampai minDwell selesai.
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> _finishSplashBootstrap(WidgetTester tester) async {
  await tester.pump(SplashPage.minDwell);
  await tester.pump();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'SambasKu',
      packageName: 'com.sambasku.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  testWidgets('splash light: latar, BrandMark, slot sponsor, spinner, tagline', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.contains('splashscreen_white'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BrandMark), findsOneWidget);
    expect(find.byType(FCircularProgress), findsOneWidget);
    expect(
      find.textContaining('Rumah Digital Bahasa & Budaya Sambas'),
      findsOneWidget,
    );

    // Slot Area sponsor reserved (tinggi tetap).
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is SizedBox &&
            w.height == SplashPage.sponsorSlotHeight &&
            w.width == double.infinity,
      ),
      findsOneWidget,
    );

    await _finishSplashBootstrap(tester);
  });

  testWidgets('splash dark: pakai splashscreen_dark', (tester) async {
    await _pump(tester, brightness: Brightness.dark);

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.contains('splashscreen_dark'),
      ),
      findsOneWidget,
    );

    await _finishSplashBootstrap(tester);
  });
}
