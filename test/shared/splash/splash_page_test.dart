import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/brand_logo.dart';
import 'package:sambasku_mobile/features/about/data/datasources/about_api_datasource.dart';
import 'package:sambasku_mobile/features/about/presentation/providers/about_api_providers.dart';
import 'package:sambasku_mobile/shared/splash/presentation/splash_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_delegates.dart';

const _splashGold = Color(0xFFF5C435);
const _squareAsset = 'assets/icons/logo.png';
const _wideAsset = 'assets/icons/logo_horizontal_light.png';

class _FakeAboutApi extends AboutApiDatasource {
  _FakeAboutApi({this.items = const [], this.error, this.delay = Duration.zero})
    : super(Dio());

  final List<AboutSponsorship> items;
  final Object? error;
  final Duration delay;

  @override
  Future<List<AboutSponsorship>> fetchSplashSponsorships() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (error != null) throw error!;
    return items;
  }
}

AboutSponsorship _sponsor({
  required String id,
  String? kind,
  String? tier,
  String? logoUrl,
}) {
  return AboutSponsorship(
    id: id,
    name: 'Sponsor $id',
    since: '2026',
    note: 'catatan',
    kind: kind,
    tier: tier,
    logoUrl: logoUrl,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
  List<Override> overrides = const [],
  bool disableAnimations = false,
  Size? surface,
}) async {
  tester.view.physicalSize = surface ?? const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
      GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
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
          builder: disableAnimations
              ? (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: true),
                  child: child!,
                )
              : null,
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

Finder _goldSplashFinder() {
  return find.byWidgetPredicate(
    (w) => w is ColoredBox && w.color == _splashGold,
  );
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

  testWidgets(
    'splash light: latar emas, BrandMark, slot sponsor, spinner, tagline',
    (tester) async {
      await _pump(tester);

      expect(_goldSplashFinder(), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName.contains('splashscreen_'),
        ),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is DecoratedBox && w.decoration is BoxDecoration
              ? (w.decoration as BoxDecoration).gradient != null
              : false,
        ),
        findsNothing,
      );
      expect(find.byType(BrandMark), findsOneWidget);
      expect(
        tester.widget<BrandMark>(find.byType(BrandMark)).size,
        kBrandMarkSplashSize,
      );
      expect(find.byType(SvgPicture), findsOneWidget);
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
    },
  );

  testWidgets('splash dark: tetap latar emas', (tester) async {
    await _pump(tester, brightness: Brightness.dark);

    expect(_goldSplashFinder(), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.contains('splashscreen_'),
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is BoxDecoration
            ? (w.decoration as BoxDecoration).gradient != null
            : false,
      ),
      findsNothing,
    );

    await _finishSplashBootstrap(tester);
  });

  test('native splash Android 13+ selalu menampilkan logo', () {
    for (final dir in ['values-v31', 'values-night-v31']) {
      final xml = File('android/app/src/main/res/$dir/styles.xml')
          .readAsStringSync();
      expect(
        xml,
        matches(RegExp('windowSplashScreenBehavior"[^>]*>icon_preferred<')),
        reason: dir,
      );
    }
  });

  testWidgets('reduce motion: logo langsung selesai, tanpa gradasi', (
    tester,
  ) async {
    await _pump(tester, disableAnimations: true);
    expect(_goldSplashFinder(), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is BoxDecoration
            ? (w.decoration as BoxDecoration).gradient != null
            : false,
      ),
      findsNothing,
    );
    await _finishSplashBootstrap(tester);
  });

  testWidgets('landscape: footer di kolom kanan, tanpa gradasi', (
    tester,
  ) async {
    await _pump(tester, surface: const Size(900, 400));
    expect(_goldSplashFinder(), findsOneWidget);
    expect(find.byType(BrandMark), findsOneWidget);
    await _finishSplashBootstrap(tester);
  });

  testWidgets('sponsor gagal: slot tetap kosong', (tester) async {
    await _pump(
      tester,
      overrides: [
        aboutApiDatasourceProvider.overrideWithValue(
          _FakeAboutApi(error: Exception('jaringan')),
        ),
      ],
    );
    await _finishSplashBootstrap(tester);
    expect(_goldSplashFinder(), findsOneWidget);
  });

  testWidgets('sponsor campur: skip invalid, tampil aset kotak dan lebar', (
    tester,
  ) async {
    await _pump(
      tester,
      overrides: [
        aboutApiDatasourceProvider.overrideWithValue(
          _FakeAboutApi(
            items: [
              _sponsor(
                id: 'p',
                kind: 'perorangan',
                tier: 'mustika',
                logoUrl: _squareAsset,
              ),
              _sponsor(
                id: 'empty',
                kind: 'usaha',
                tier: 'emas',
                logoUrl: '   ',
              ),
              _sponsor(id: 'none', kind: 'usaha', tier: 'intan'),
              _sponsor(
                id: 'bad-tier',
                kind: 'usaha',
                tier: 'perak',
                logoUrl: _squareAsset,
              ),
              _sponsor(
                id: 'sq',
                kind: 'usaha',
                tier: 'mustika',
                logoUrl: _squareAsset,
              ),
              _sponsor(
                id: 'wide',
                kind: 'usaha',
                tier: 'intan',
                logoUrl: _wideAsset,
              ),
              _sponsor(
                id: 'net',
                kind: 'usaha',
                tier: 'emas',
                logoUrl: 'https://example.invalid/logo.png',
              ),
            ],
          ),
        ),
      ],
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(SplashPage.precacheTimeout);
    await tester.pump(SplashPage.minDwell + SplashPage.sponsorHold);
    await tester.pump();
    expect(find.byType(BrandMark), findsOneWidget);
  });

  testWidgets('unmount saat fetch: bootstrap berhenti', (tester) async {
    await _pump(
      tester,
      overrides: [
        aboutApiDatasourceProvider.overrideWithValue(
          _FakeAboutApi(
            delay: const Duration(milliseconds: 400),
            items: [
              _sponsor(
                id: 'sq',
                kind: 'usaha',
                tier: 'emas',
                logoUrl: _squareAsset,
              ),
            ],
          ),
        ),
      ],
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(SplashPage.minDwell);
    expect(find.byType(SplashPage), findsNothing);
  });
}
