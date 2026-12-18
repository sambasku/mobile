import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/widgets/sponsor_badge_icon.dart';
import 'package:sambasku_mobile/features/about/data/datasources/about_api_datasource.dart';
import 'package:sambasku_mobile/features/about/about_router.dart';
import 'package:sambasku_mobile/features/about/presentation/pages/about_page.dart';
import 'package:sambasku_mobile/features/about/presentation/providers/about_api_providers.dart';
import 'package:sambasku_mobile/features/usaha/usaha_router.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

const _team = AboutTeamMember(
  username: 'ibnulmutaki',
  displayName: 'Ibnul Mutaki',
  teamAs: 'maintainer',
  teamNote: 'Penggagas',
);

const _contributor = AboutContributorName(username: 'ali', displayName: 'Ali');

const _verifier = AboutVerifier(username: 'fatimah', displayName: 'Fatimah');

const _sponsorWithUrl = AboutSponsorship(
  id: '1',
  name: 'JNN',
  since: '2026-10-12',
  note: 'Domain',
  url: 'https://example.org',
  tier: 'emas',
);

const _sponsorProfile = AboutSponsorship(
  id: '2',
  name: 'JNN Media',
  since: '2026-10-12',
  note: '',
  username: 'jnnmedia',
  userDisplayName: 'JNN Media',
  tier: 'mustika',
);

const _sponsorUsahaOnly = AboutSponsorship(
  id: '3',
  name: 'Kedai Contoh',
  since: '2026-10-12',
  note: '',
  usahaSlug: 'kedai-contoh',
  tier: 'intan',
);

const _sponsorDiffName = AboutSponsorship(
  id: '4',
  name: 'Org Sponsor',
  since: '2026-10-12',
  note: '',
  username: 'orgsponsor',
  userDisplayName: 'Nama Tampilan',
  tier: 'perak',
);

void main() {
  Future<void> pumpSponsorshipPage(
    WidgetTester tester, {
    required GoRouter router,
    List<AboutTeamMember> team = const [],
    List<AboutContributorName> contributors = const [],
    List<AboutVerifier> verifiers = const [],
    List<AboutSponsorship> sponsorships = const [],
    AboutContributors Function()? contributorsBuilder,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aboutTeamProvider.overrideWith((ref) async => team),
          aboutVerifiersProvider.overrideWith(() => _FakeVerifiers(verifiers)),
          aboutSponsorshipsProvider.overrideWith((ref) async => sponsorships),
          aboutContributorsProvider.overrideWith(
            contributorsBuilder ?? () => _FakeContributors(contributors),
          ),
        ],
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              ...FLocalizations.localizationsDelegates,
            ],
            supportedLocales: const [Locale('id')],
            locale: const Locale('id'),
          ),
        ),
      ),
    );
  }

  GoRouter teamRouter() => GoRouter(
    initialLocation: '/about/sponsorship?tab=team',
    routes: [
      GoRoute(
        path: '/about/sponsorship',
        builder: (_, _) => const SponsorshipTeamPage(showTeam: true),
      ),
      GoRoute(
        path: '/users/:username',
        name: 'UserProfileRouter.profile',
        builder: (context, state) =>
            Text('PROFILE:${state.pathParameters['username']}'),
      ),
    ],
  );

  GoRouter sponsorRouter() => GoRouter(
    initialLocation: '/about/sponsorship',
    routes: [
      GoRoute(
        path: '/about/sponsorship',
        builder: (_, _) => const SponsorshipTeamPage(),
      ),
      GoRoute(
        path: AboutRouter.sponsorshipForm.path,
        builder: (_, _) => const Text('SPONSOR_FORM'),
      ),
      GoRoute(
        path: UsahaRouter.detail.path,
        name: UsahaRouter.detail.name,
        builder: (context, state) =>
            Text('USAHA:${state.pathParameters['slug']}'),
      ),
      GoRoute(
        path: '/users/:username',
        name: 'UserProfileRouter.profile',
        builder: (context, state) =>
            Text('PROFILE:${state.pathParameters['username']}'),
      ),
    ],
  );

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('tap inti tim -> profil', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: teamRouter(),
      team: const [_team],
    );
    await pumpFrames(tester);

    expect(find.text('Ibnul Mutaki'), findsOneWidget);
    expect(find.text('maintainer'), findsOneWidget);
    expect(find.text('Penggagas'), findsOneWidget);
    await tester.tap(find.text('Ibnul Mutaki'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE:ibnulmutaki'), findsOneWidget);
  });

  testWidgets('tap nama kontributor flat -> profil', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: teamRouter(),
      contributors: const [_contributor],
    );
    await pumpFrames(tester);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await pumpFrames(tester);
    await tester.tap(find.text('Warga'));
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Ali'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);

    expect(find.text('Ali'), findsOneWidget);
    await tester.tap(find.text('Ali'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE:ali'), findsOneWidget);
  });

  testWidgets('scroll ekor daftar warga memanggil loadMore', (tester) async {
    tester.view.physicalSize = const Size(800, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var loadMoreCalls = 0;
    final names = [
      for (var i = 0; i < 50; i++)
        AboutContributorName(username: 'warga$i', displayName: 'Warga $i'),
    ];

    await pumpSponsorshipPage(
      tester,
      router: teamRouter(),
      contributorsBuilder: () => _CountingContributors(names, () {
        loadMoreCalls++;
      }),
    );
    await pumpFrames(tester);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await pumpFrames(tester);
    await tester.tap(find.text('Warga'));
    await pumpFrames(tester);
    expect(loadMoreCalls, 0);
    expect(find.text('Muat lebih banyak'), findsNothing);

    final controller = tester
        .widget<CustomScrollView>(find.byType(CustomScrollView))
        .controller!;
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();

    expect(loadMoreCalls, greaterThanOrEqualTo(1));
    expect(find.text('Muat lebih banyak'), findsNothing);
  });

  testWidgets('tap verifikator -> profil', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: teamRouter(),
      verifiers: const [_verifier],
    );
    await pumpFrames(tester);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await pumpFrames(tester);
    await tester.tap(find.text('Verifikator'));
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Fatimah'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);

    expect(find.text('Fatimah'), findsOneWidget);
    await tester.tap(find.text('Fatimah'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE:fatimah'), findsOneWidget);
  });

  testWidgets('sponsor CTA -> form sponsorship', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(tester, router: sponsorRouter());
    await pumpFrames(tester);

    expect(find.text('Ingin mendukung SambasKu?'), findsOneWidget);
    await tester.tap(find.text('Lihat peluang kerja sama'));
    await tester.pumpAndSettle();
    expect(find.text('SPONSOR_FORM'), findsOneWidget);
  });

  testWidgets('tap sponsor + username -> profil + chevron', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: sponsorRouter(),
      sponsorships: const [_sponsorProfile],
    );
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('@jnnmedia'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('JNN Media'),
          matching: find.byType(InkWell),
        ),
        matching: find.byIcon(FLucideIcons.chevronRight),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('JNN Media'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE:jnnmedia'), findsOneWidget);
  });

  testWidgets('tap sponsor usaha saja -> detail usaha + chevron', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: sponsorRouter(),
      sponsorships: const [_sponsorUsahaOnly],
    );
    await pumpFrames(tester);

    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('Kedai Contoh'),
          matching: find.byType(InkWell),
        ),
        matching: find.byIcon(FLucideIcons.chevronRight),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Kedai Contoh'));
    await tester.pumpAndSettle();
    expect(find.text('USAHA:kedai-contoh'), findsOneWidget);
  });

  testWidgets('sponsor tanpa target nav tanpa chevron', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: sponsorRouter(),
      sponsorships: const [
        AboutSponsorship(
          id: '5',
          name: 'Anonim Dukung',
          since: '2026-10-12',
          note: 'Terima kasih',
        ),
      ],
    );
    await pumpFrames(tester);

    expect(
      find.descendant(
        of: find.ancestor(
          of: find.text('Anonim Dukung'),
          matching: find.byType(InkWell),
        ),
        matching: find.byIcon(FLucideIcons.chevronRight),
      ),
      findsNothing,
    );
  });

  testWidgets('nama sponsor beda tampilkan display name', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: sponsorRouter(),
      sponsorships: const [_sponsorDiffName],
    );
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('Nama Tampilan'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Org Sponsor'), findsOneWidget);
    expect(find.text('Nama Tampilan'), findsOneWidget);
    expect(find.text('@orgsponsor'), findsOneWidget);
  });

  testWidgets('tile sponsor tampilkan badge tier', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: sponsorRouter(),
      sponsorships: const [_sponsorProfile],
    );
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('@jnnmedia'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.byType(SponsorBadgeIcon), findsOneWidget);
    final badge = tester.widget<SponsorBadgeIcon>(
      find.byType(SponsorBadgeIcon),
    );
    expect(badge.tier, 'mustika');
    expect(
      find.descendant(
        of: find.byType(SponsorBadgeIcon),
        matching: find.byIcon(FLucideIcons.handshake),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tap badge sponsor buka sheet, tidak navigasi profil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpSponsorshipPage(
      tester,
      router: sponsorRouter(),
      sponsorships: const [_sponsorProfile],
    );
    await pumpFrames(tester);
    await tester.scrollUntilVisible(
      find.text('@jnnmedia'),
      300,
      scrollable: find.byType(Scrollable).first,
    );

    await tester.tap(find.byType(SponsorBadgeIcon));
    await tester.pumpAndSettle();

    expect(find.text('Sponsor Mustika'), findsOneWidget);
    expect(find.text('PROFILE:jnnmedia'), findsNothing);
  });

  group('sponsor website', () {
    final launched = <String>[];

    setUp(() {
      launched.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/url_launcher'),
            (call) async {
              if (call.method == 'launch') {
                launched.add((call.arguments as Map)['url'] as String);
                return true;
              }
              return true;
            },
          );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/url_launcher'),
            null,
          );
    });

    testWidgets('tap globe sponsor buka browser', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await pumpSponsorshipPage(
        tester,
        router: sponsorRouter(),
        sponsorships: const [_sponsorWithUrl],
      );
      await pumpFrames(tester);
      await tester.scrollUntilVisible(
        find.byIcon(FLucideIcons.globe),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await pumpFrames(tester);

      expect(find.byIcon(FLucideIcons.globe), findsOneWidget);
      await tester.tap(find.byIcon(FLucideIcons.globe));
      await tester.pumpAndSettle();
      expect(launched, [
        'https://example.org?utm_source=sambasku.com&utm_medium=referral',
      ]);
    });
  });
}

class _FakeContributors extends AboutContributors {
  _FakeContributors(this.items);

  final List<AboutContributorName> items;

  @override
  Future<AboutContributorsState?> build() async {
    return AboutContributorsState(items: items, hasMore: false);
  }
}

class _CountingContributors extends AboutContributors {
  _CountingContributors(this.items, this.onLoadMore);

  final List<AboutContributorName> items;
  final void Function() onLoadMore;

  @override
  Future<AboutContributorsState?> build() async {
    return AboutContributorsState(
      items: items,
      nextCursor: 'next',
      hasMore: true,
    );
  }

  @override
  Future<void> loadMore() async {
    onLoadMore();
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(hasMore: false, clearCursor: true));
  }
}

class _FakeVerifiers extends AboutVerifiers {
  _FakeVerifiers(this.items);

  final List<AboutVerifier> items;

  @override
  Future<AboutVerifiersState?> build() async {
    return AboutVerifiersState(items: items, hasMore: false);
  }
}
