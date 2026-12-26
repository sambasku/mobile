import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/i18n/l10n.dart';
import 'package:sambasku_mobile/core/services/notification_navigation.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/notification/domain/entities/inbox_notification.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../helpers/l10n_delegates.dart';

/// Router dummy: semua rute yang bisa dituju payload notifikasi, halaman
/// kosong. Urutan statis dulu, baru parametris, supaya '/usaha/saya' tidak
/// kena '/usaha/:slug'.
GoRouter buildTestRouter([NavigatorObserver? observer]) {
  Widget page() => const SizedBox.shrink();
  GoRoute route(String path) =>
      GoRoute(path: path, builder: (_, _) => page());
  return GoRouter(
    observers: [?observer],
    routes: [
      route('/'),
      // Statis.
      route('/notifications'),
      route('/explore/place/usulan'),
      route('/acara/usulan'),
      route('/usaha/usulan'),
      route('/usaha/saya'),
      route('/baleho/riwayat'),
      route('/bejelujor'),
      route('/discussions'),
      route('/discussions/rooms'),
      route('/discussions/my'),
      route('/verifier-application'),
      route('/encyclopedia'),
      // Parametris.
      route('/words/:id'),
      route('/encyclopedia/:slug'),
      route('/contributions/:kind/:id'),
      route('/usaha/:slug'),
      route('/bejelujor/:treeId'),
      route('/entertainment/pantun/:id'),
      route('/entertainment/tujuman/share/:id'),
      route('/jinye/:id'),
      route('/bekesah/:id'),
      route('/users/:username'),
      route('/welcome/:username'),
      route('/discussions/:id'),
      route('/review/discussions/:id'),
      route('/explore/place/:slug'),
      route('/explore/cuisine/:slug'),
      route('/acara/:slug'),
    ],
  );
}

final class _Tracker extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushes++;
  }
}

final class _FakeLauncher extends UrlLauncherPlatform {
  bool marketResult = true;
  bool externalResult = true;
  bool throwMarket = false;
  final List<String> launched = [];

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launched.add(url);
    final market = url.startsWith('market:');
    if (market && throwMarket) throw Exception('market gagal');
    return market ? marketResult : externalResult;
  }
}

Widget _routerApp(GoRouter router) => MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: appTestSupportedLocales,
      locale: appTestLocale,
      builder: (context, child) => FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: child ?? const SizedBox.shrink(),
      ),
    );

Future<(GoRouter, BuildContext)> _pump(WidgetTester tester) async {
  final router = buildTestRouter();
  await tester.pumpWidget(_routerApp(router));
  return (router, tester.element(find.byType(SizedBox).first));
}

Future<String> _nav(
  WidgetTester tester,
  GoRouter router,
  Map<String, String?> data, {
  BuildContext? context,
}) async {
  await navigateFromNotificationPayload(data, context: context, router: router);
  await tester.pumpAndSettle();
  return router.state.uri.path;
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    UrlLauncherPlatform.instance = _FakeLauncher();
  });

  group('app baru dibuka (masih di splash)', () {
    GoRouter splashRouter() => GoRouter(
      initialLocation: '/splash',
      routes: [
        for (final path in ['/splash', '/', '/notifications'])
          GoRoute(path: path, builder: (_, _) => const SizedBox.shrink()),
      ],
    );

    String currentPath(GoRouter router) => router.state.uri.path;

    testWidgets('tujuan dibuka di atas beranda setelah splash selesai', (
      tester,
    ) async {
      final router = splashRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerApp(router));

      expect(await _nav(tester, router, {'type': 'campaign'}), '/splash');

      router.go('/');
      await tester.pumpAndSettle();
      expect(currentPath(router), '/notifications');

      router.pop();
      await tester.pumpAndSettle();
      expect(currentPath(router), '/');
    });

    // Di Android, plugin bisa mengirim tap yang sama lewat callback dan
    // launch payload.
    testWidgets('tap yang terkirim dua kali tidak menumpuk halaman', (
      tester,
    ) async {
      final router = splashRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerApp(router));
      await _nav(tester, router, {'type': 'campaign'});
      await _nav(tester, router, {'type': 'campaign'});

      router.go('/');
      await tester.pumpAndSettle();
      expect(currentPath(router), '/notifications');

      router.pop();
      await tester.pumpAndSettle();
      expect(currentPath(router), '/');
    });

    testWidgets('tujuan hanya dibuka sekali', (tester) async {
      final router = splashRouter();
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerApp(router));
      await _nav(tester, router, {'type': 'campaign'});

      router.go('/');
      await tester.pumpAndSettle();
      expect(currentPath(router), '/notifications');

      router.go('/');
      await tester.pumpAndSettle();
      expect(currentPath(router), '/');
    });
  });

  group('playStoreMarketUri', () {
    test('bukan https -> null', () {
      expect(
        playStoreMarketUri(Uri.parse('http://play.google.com/store/apps/details?id=a')),
        isNull,
      );
    });

    test('bukan play.google.com -> null', () {
      expect(
        playStoreMarketUri(Uri.parse('https://example.com/store/apps/details?id=a')),
        isNull,
      );
    });

    test('path bukan listing -> null', () {
      expect(
        playStoreMarketUri(Uri.parse('https://play.google.com/store/apps')),
        isNull,
      );
    });

    test('trailing slash tetap market', () {
      expect(
        playStoreMarketUri(Uri.parse('https://play.google.com/store/apps/details/?id=a')),
        Uri(scheme: 'market', host: 'details', queryParameters: {'id': 'a'}),
      );
    });

    test('id kosong / absen -> null', () {
      expect(
        playStoreMarketUri(Uri.parse('https://play.google.com/store/apps/details')),
        isNull,
      );
      expect(
        playStoreMarketUri(Uri.parse('https://play.google.com/store/apps/details?id=')),
        isNull,
      );
    });
  });

  group('openHttpsUrl', () {
    test('uri rusak -> pesan exception', () async {
      expect(await openHttpsUrl('https://sambasku.com:port/x'), isNotEmpty);
    });

    test('bukan https', () async {
      expect(await openHttpsUrl('http://sambasku.com/a'), 'Tautan harus https.');
    });

    test('host kosong', () async {
      expect(await openHttpsUrl('https://'), 'Tautan tidak valid.');
    });

    test('path mangga ../', () async {
      expect(await openHttpsUrl('https://sambasku.com/foo..bar/x'), 'Tautan tidak valid.');
    });

    test('market terbuka langsung', () async {
      final fake = _FakeLauncher();
      UrlLauncherPlatform.instance = fake;
      expect(
        await openHttpsUrl('https://play.google.com/store/apps/details?id=com.sambasku'),
        isNull,
      );
      expect(fake.launched, ['market://details?id=com.sambasku']);
    });

    test('market gagal lalu fallback https', () async {
      final fake = _FakeLauncher()..marketResult = false;
      UrlLauncherPlatform.instance = fake;
      expect(
        await openHttpsUrl('https://play.google.com/store/apps/details?id=com.sambasku'),
        isNull,
      );
      expect(fake.launched.length, 2);
    });

    test('market lempar lalu fallback https', () async {
      final fake = _FakeLauncher()..throwMarket = true;
      UrlLauncherPlatform.instance = fake;
      expect(
        await openHttpsUrl('https://play.google.com/store/apps/details?id=com.sambasku'),
        isNull,
      );
      expect(fake.launched.last.startsWith('https://play.google.com'), isTrue);
    });

    test('https eksternal sukses + UTM', () async {
      final fake = _FakeLauncher();
      UrlLauncherPlatform.instance = fake;
      expect(await openHttpsUrl('https://example.com/a?x=1'), isNull);
      expect(
        fake.launched.single,
        contains('utm_source=sambasku.com'),
      );
    });

    test('tidak ada aplikasi', () async {
      UrlLauncherPlatform.instance = _FakeLauncher()..externalResult = false;
      expect(
        await openHttpsUrl('https://example.com/a'),
        'Tidak ada aplikasi yang bisa membuka tautan ini.',
      );
    });
  });

  group('isAllowedNotificationHost', () {
    test('exact match + case-insensitive', () {
      expect(
        isAllowedNotificationHost(Uri.parse('https://SAMBASKU.COM/a')),
        isTrue,
      );
      expect(
        isAllowedNotificationHost(Uri.parse('https://sambasku.com.evil.io/a')),
        isFalse,
      );
      expect(
        isAllowedNotificationHost(Uri.parse('https://evilsambasku.com/a')),
        isFalse,
      );
    });
  });

  group('navigateFromNotificationPayload (routing)', () {
    testWidgets('semua cabang action_kind / type', (tester) async {
      final (router, ctx) = await _pump(tester);

      expect(
        await _nav(tester, router, {'action_kind': 'word', 'action_value': 'kata'}),
        '/words/kata',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'article', 'action_value': 'enso'}),
        '/encyclopedia/enso',
      );
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'contribution', 'action_value': 'c1'},
        ),
        '/contributions/contribution/c1',
      );
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'suggestion', 'action_value': 's1'},
        ),
        '/contributions/suggestion/s1',
      );
      expect(
        await _nav(tester, router, {'type': 'place_contribution_baru'}),
        '/explore/place/usulan',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'place_contribution'}),
        '/explore/place/usulan',
      );
      expect(
        await _nav(tester, router, {'type': 'event_contribution_baru'}),
        '/acara/usulan',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'event_contribution'}),
        '/acara/usulan',
      );
      expect(
        await _nav(tester, router, {'type': 'usaha_contribution_baru'}),
        '/usaha/usulan',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'usaha_contribution'}),
        '/usaha/usulan',
      );
      expect(await _nav(tester, router, {'type': 'usaha_claim_ok'}), '/usaha/saya');
      expect(
        await _nav(tester, router, {'action_kind': 'usaha_claim'}),
        '/usaha/saya',
      );
      expect(
        await _nav(tester, router, {'type': 'baleho_placement_done'}),
        '/baleho/riwayat',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'baleho_placement'}),
        '/baleho/riwayat',
      );
      expect(
        await _nav(
          tester,
          router,
          {'type': 'bejelujor_invite', 'action_value': '/bejelujor/t1'},
        ),
        '/bejelujor/t1',
      );
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'bejelujor_tree', 'action_value': '/bejelujor/t2'},
        ),
        '/bejelujor/t2',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'bejelujor_tree'}),
        '/bejelujor',
      );
      expect(
        await _nav(
          tester,
          router,
          {'type': 'bejelujor_lain', 'action_value': 'bukan-path'},
        ),
        '/bejelujor',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'usaha', 'action_value': 'warung'}),
        '/usaha/warung',
      );
    });

    testWidgets('photo komentar: semua kind host + fallback', (tester) async {
      final (router, ctx) = await _pump(tester);

      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'word:kata:foto/1'}),
        '/words/kata',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'place:curug:foto/2'}),
        '/explore/place/curug',
      );
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'photo', 'action_value': 'cuisine:laksan:foto/3'},
        ),
        '/explore/cuisine/laksan',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'usaha:geger:foto/4'}),
        '/usaha/geger',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'event:rawa:foto/5'}),
        '/acara/rawa',
      );
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'photo', 'action_value': 'tujuman:t9:foto/6'},
        ),
        '/entertainment/tujuman/share/t9',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'unknown:x:y'}),
        '/notifications',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'word::y'}),
        '/notifications',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'photo', 'action_value': 'noseparator'}),
        '/notifications',
      );
    });

    testWidgets('sosial: pantun, jinye, bekesah, user, welcome, chat', (tester) async {
      final (router, ctx) = await _pump(tester);

      expect(
        await _nav(tester, router, {'action_kind': 'pantun', 'action_value': 'p1'}),
        '/entertainment/pantun/p1',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'jinye', 'action_value': 'j1'}),
        '/jinye/j1',
      );
      expect(
        await _nav(tester, router, {'type': 'jinye_mention', 'action_value': 'j2'}),
        '/jinye/j2',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'bekesah', 'action_value': 'b1'}),
        '/bekesah/b1',
      );
      expect(
        await _nav(tester, router, {'type': 'bekesah_created', 'action_value': 'b2'}),
        '/bekesah/b2',
      );
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'user', 'action_value': 'budi an'},
        ),
        '/users/budi%20an',
      );
      expect(
        await _nav(tester, router, {'type': 'user_followed', 'action_value': 'sari'}),
        '/users/sari',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'welcome', 'action_value': 'adi'}),
        '/welcome/adi',
      );
      expect(
        await _nav(
          tester,
          router,
          {'type': 'welcome_comment', 'action_value': 'nia'},
        ),
        '/welcome/nia',
      );
      expect(await _nav(tester, router, {'action_kind': 'chat'}), '/discussions');
      expect(await _nav(tester, router, {'type': 'chat_mention'}), '/discussions');
      expect(
        await _nav(
          tester,
          router,
          {
            'action_kind': 'discussion',
            'action_value': 'd1',
            'type': 'discussion_pending_review',
          },
        ),
        '/review/discussions/d1',
      );
      expect(
        await _nav(tester, router, {'action_kind': 'discussion', 'action_value': 'd2'}),
        '/discussions/d2',
      );
    });

    testWidgets('campaign + deep_link fallback', (tester) async {
      final (router, ctx) = await _pump(tester);

      expect(
        await _nav(
          tester,
          router,
          {'type': 'campaign', 'deep_link_kind': 'word', 'deep_link_value': 'cw'},
        ),
        '/words/cw',
      );
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'campaign',
            'deep_link_kind': 'contribution',
            'deep_link_value': 'cc1',
          },
        ),
        '/contributions/contribution/cc1',
      );
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'campaign',
            'deep_link_kind': 'suggestion',
            'deep_link_value': 'cs1',
          },
        ),
        '/contributions/suggestion/cs1',
      );
      expect(
        await _nav(tester, router, {'type': 'campaign'}),
        '/notifications',
      );
      expect(
        await _nav(tester, router, {'target_kind': 'campaign'}),
        '/notifications',
      );
    });

    testWidgets('campaign deep_link saat action_kind bukan CTA', (tester) async {
      final (router, ctx) = await _pump(tester);

      // Guard CTA atas (actionKind/actionValue) tidak match, cabang
      // deep_link di blok campaign yang jalan.
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'campaign',
            'action_kind': 'noop',
            'deep_link_kind': 'word',
            'deep_link_value': 'cw2',
          },
        ),
        '/words/cw2',
      );
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'campaign',
            'action_kind': 'noop',
            'deep_link_kind': 'contribution',
            'deep_link_value': 'cc2',
          },
        ),
        '/contributions/contribution/cc2',
      );
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'campaign',
            'action_kind': 'noop',
            'deep_link_kind': 'suggestion',
            'deep_link_value': 'cs2',
          },
        ),
        '/contributions/suggestion/cs2',
      );
    });

    testWidgets('campaign deep_link url saat action_kind bukan url', (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final router = buildTestRouter();
      await tester.pumpWidget(_routerApp(router));

      final fut = navigateFromNotificationPayload(
        {
          'type': 'campaign',
          'action_kind': 'noop',
          'deep_link_kind': 'url',
          'deep_link_value': 'https://sambasku.com/promo2',
        },
        router: router,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await fut;
      expect(router.state.uri.path, '/');
    });

    testWidgets('tanpa router: default AppRouter.router, error ditelan', (tester) async {
      final router = buildTestRouter();
      await tester.pumpWidget(_routerApp(router));

      // Tidak inject router -> target = AppRouter.router (tidak ter-attach
      // di test) -> _go menelan error state kosong, tidak crash.
      await navigateFromNotificationPayload({'type': 'campaign'});
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/');
    });

    testWidgets('cabang target_kind', (tester) async {
      final (router, ctx) = await _pump(tester);

      expect(
        await _nav(tester, router, {'target_kind': 'word', 'target_id': 'tw'}),
        '/words/tw',
      );
      expect(
        await _nav(
          tester,
          router,
          {'target_kind': 'article', 'target_id': 'ta', 'action_value': 'ta-slug'},
        ),
        '/encyclopedia/ta-slug',
      );
      expect(
        await _nav(tester, router, {'type': 'article_clap', 'target_id': 'ta2'}),
        '/encyclopedia',
      );
      expect(
        await _nav(tester, router, {'target_kind': 'pantun', 'target_id': 'tp'}),
        '/entertainment/pantun/tp',
      );
      expect(
        await _nav(tester, router, {'target_kind': 'discussion', 'target_id': 'td1'}),
        '/discussions/td1',
      );
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'discussion_pending_review',
            'target_kind': 'discussion',
            'target_id': 'td2',
          },
        ),
        '/review/discussions/td2',
      );
      expect(
        await _nav(tester, router, {'target_kind': 'discussion'}),
        '/discussions/my',
      );
      expect(
        await _nav(tester, router, {'target_kind': 'verifier_application'}),
        '/verifier-application',
      );
      expect(
        await _nav(tester, router, {'type': 'verifier_application_approved'}),
        '/verifier-application',
      );
      expect(
        await _nav(
          tester,
          router,
          {'target_kind': 'baleho_placement', 'target_id': 'x'},
        ),
        '/baleho/riwayat',
      );
      expect(
        await _nav(
          tester,
          router,
          {'target_kind': 'bejelujor_tree', 'target_id': 'x'},
        ),
        '/bejelujor',
      );
      // target_kind bejelujor_tree + action_value path -> invite spesifik.
      expect(
        await _nav(
          tester,
          router,
          {
            'target_kind': 'bejelujor_tree',
            'target_id': 'x',
            'action_value': '/bejelujor/inv10',
          },
        ),
        '/bejelujor/inv10',
      );
      expect(
        await _nav(
          tester,
          router,
          {
            'type': 'bejelujor_tree_shared',
            'target_kind': 'bejelujor_x',
            'target_id': 'x',
            'action_value': '/bejelujor/inv9',
          },
        ),
        '/bejelujor/inv9',
      );
      expect(
        await _nav(tester, router, {'target_kind': 'review', 'target_id': 'r1'}),
        '/contributions/review/r1',
      );
      expect(
        await _nav(tester, router, {'contribution_id': 'c9'}),
        '/contributions/contribution/c9',
      );
      expect(
        await _nav(tester, router, {'type': 'asal saja'}),
        '/notifications',
      );
    });

    testWidgets('payload tanpa petunjuk: tidak push apa pun', (tester) async {
      final tracker = _Tracker();
      final router = buildTestRouter(tracker);
      await tester.pumpWidget(_routerApp(router));
      final before = tracker.pushes;
      await navigateFromNotificationPayload(
        {'type': '', 'target_kind': '', 'action_value': '  '},
        router: router,
      );
      await tester.pumpAndSettle();
      expect(tracker.pushes, before);
    });

    testWidgets('pantun target tanpa id jatuh ke list', (tester) async {
      final (router, ctx) = await _pump(tester);
      expect(
        await _nav(tester, router, {'target_kind': 'pantun', 'type': 'pantun_baru'}),
        '/notifications',
      );
    });

    test('router rusak: _go menelan error', () async {
      final headless = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
      ]);
      // Router belum ter-attach ke widget: router.state melempar -> catch.
      await navigateFromNotificationPayload(
        {'action_kind': 'word', 'action_value': 'kata'},
        router: headless,
      );
    });
  });

  group('url payload', () {
    testWidgets('host diizinkan: buka eksternal, tidak push', (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final tracker = _Tracker();
      final router = buildTestRouter(tracker);
      await tester.pumpWidget(_routerApp(router));
      final before = tracker.pushes;
      final fut = navigateFromNotificationPayload(
        {'action_kind': 'url', 'action_value': 'https://sambasku.com/a'},
        router: router,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await fut;
      expect(tracker.pushes, before);
    });

    testWidgets('host dicurigai: fallback inbox', (tester) async {
      final (router, ctx) = await _pump(tester);
      expect(
        await _nav(
          tester,
          router,
          {'action_kind': 'url', 'action_value': 'https://evil.example.com/phish'},
          context: ctx,
        ),
        '/notifications',
      );
    });

    testWidgets('fallback inbox saat sudah di inbox: tidak push dobel', (tester) async {
      final tracker = _Tracker();
      final router = buildTestRouter(tracker);
      await tester.pumpWidget(_routerApp(router));
      router.go('/notifications');
      await tester.pumpAndSettle();
      final before = tracker.pushes;
      await navigateFromNotificationPayload(
        {'action_kind': 'url', 'action_value': 'https://evil.example.com/phish'},
        router: router,
      );
      await tester.pumpAndSettle();
      expect(tracker.pushes, before);
    });

    testWidgets('gagal buka + context: sheet error', (tester) async {
      UrlLauncherPlatform.instance = _FakeLauncher()..externalResult = false;
      final (router, ctx) = await _pump(tester);
      final before = router.state.uri.path;
      final fut = navigateFromNotificationPayload(
        {'action_kind': 'url', 'action_value': 'https://sambasku.com/a'},
        context: ctx,
        router: router,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.notificationOpenLinkFailed), findsOneWidget);
      expect(
        find.text('Tidak ada aplikasi yang bisa membuka tautan ini.'),
        findsOneWidget,
      );
      expect(router.state.uri.path, before);
      await tester.tap(find.byType(FButton).last);
      await tester.pumpAndSettle();
      await fut;
    });

    testWidgets('dari shade (tanpa context) + lifecycle resumed', (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final tracker = _Tracker();
      final router = buildTestRouter(tracker);
      await tester.pumpWidget(_routerApp(router));
      final before = tracker.pushes;
      final fut = navigateFromNotificationPayload(
        {'action_kind': 'url', 'action_value': 'https://sambasku.com/a'},
        router: router,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await fut;
      expect(tracker.pushes, before);
    });

    testWidgets('dari shade: activity resume (listener onResume)', (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      final router = buildTestRouter();
      await tester.pumpWidget(_routerApp(router));
      final fut = navigateFromNotificationPayload(
        {'action_kind': 'url', 'action_value': 'https://sambasku.com/a'},
        router: router,
      );
      await tester.pump();
      // Transisi AppLifecycleListener harus legal: paused -> hidden ->
      // inactive -> resumed. Loncat langsung melempar assertion framework.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 3));
      await fut;
    });

    testWidgets('dari shade: activity tidak resume (timeout 2 detik)', (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      final router = buildTestRouter();
      await tester.pumpWidget(_routerApp(router));
      final fut = navigateFromNotificationPayload(
        {'action_kind': 'url', 'action_value': 'https://sambasku.com/a'},
        router: router,
      );
      await tester.pump(const Duration(seconds: 3));
      await fut;
    });

    testWidgets('campaign url diizinkan lewat deep_link', (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final tracker = _Tracker();
      final router = buildTestRouter(tracker);
      await tester.pumpWidget(_routerApp(router));
      final before = tracker.pushes;
      final fut = navigateFromNotificationPayload(
        {
          'type': 'campaign',
          'deep_link_kind': 'url',
          'deep_link_value': 'https://sambasku.com/promo',
        },
        router: router,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await fut;
      expect(tracker.pushes, before);
    });
  });

  group('navigateFromInboxNotification', () {
    testWidgets('tile word', (tester) async {
      final (router, ctx) = await _pump(tester);
      await navigateFromInboxNotification(
        ctx,
        InboxNotification(
          id: 'n1',
          type: 'word_like',
          title: 't',
          body: 'b',
          targetKind: 'word',
          targetId: '',
          createdAt: '2026-12-20',
          actionKind: 'word',
          actionValue: 'kasih',
        ),
        router: router,
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/words/kasih');
    });

    testWidgets('tile discussion', (tester) async {
      final (router, ctx) = await _pump(tester);
      await navigateFromInboxNotification(
        ctx,
        InboxNotification(
          id: 'n2',
          type: 'discussion_reply',
          title: 't',
          body: 'b',
          targetKind: 'discussion',
          targetId: 'dd',
          createdAt: '2026-12-20',
        ),
        router: router,
      );
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/discussions/dd');
    });
  });
}
