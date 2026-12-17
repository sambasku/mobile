import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/activity/domain/entities/feed_activity_item.dart';
import 'package:sambasku_mobile/features/activity/presentation/widgets/activity_feed_tile.dart';
import 'package:sambasku_mobile/features/activity/presentation/widgets/feed_audio_chip.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/cached_network_image_with_fallback.dart';

class _FakeAuth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState();
}

Future<void> _pump(
  WidgetTester tester,
  FeedActivityItem item, {
  bool showCta = true,
}) async {
  final container = ProviderContainer(
    overrides: [authStatusProvider.overrideWith(_FakeAuth.new)],
  );
  addTearDown(container.dispose);

  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: SizedBox(
            width: 400,
            child: ActivityFeedTile(item: item, showCta: showCta),
          ),
        ),
      ),
      GoRoute(
        path: '/words/:id',
        builder: (_, _) => const Scaffold(body: Text('kata')),
      ),
      GoRoute(
        path: '/users/:username',
        name: 'UserProfileRouter.profile',
        builder: (_, state) => Scaffold(
          body: Text('profil:${state.pathParameters['username']}'),
        ),
      ),
    ],
  );

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        routerConfig: router,
        builder: (context, child) => FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: FToaster(child: child!),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('alasan trending tak dikenal: judul cadangan, bukan Warga', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'fyp_word:02',
      kind: FeedActivityKind.word,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: '"makatn"',
      target: FeedActivityTarget(type: 'word', id: 'w1'),
      reason: 'trending_masa_depan',
    );

    await _pump(tester, item);

    expect(find.text('Lagi ramai'), findsOneWidget);
    expect(find.text('Warga'), findsNothing);
  });

  testWidgets('item trending: alasan jadi judul, tanpa waktu relatif', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'fyp_place:01',
      kind: FeedActivityKind.placeListing,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Sedang ramai dilihat',
      subtitle: 'Pantai Tanjung Bajau',
      target: FeedActivityTarget(type: 'place', id: 'pantai-tanjung-bajau'),
      reason: 'trending_viewed',
    );

    await _pump(tester, item);

    expect(find.text('Lagi ramai dilihat'), findsOneWidget);
    expect(find.text('Pantai Tanjung Bajau'), findsOneWidget);
    expect(find.text('Sedang ramai dilihat'), findsNothing);
    expect(find.textContaining('tahun'), findsNothing);
  });

  testWidgets('acara trending: alasan going + nama acara', (tester) async {
    const item = FeedActivityItem(
      id: 'fyp_event:01',
      kind: FeedActivityKind.event,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Banyak yang berencana hadir',
      subtitle: 'Hajatan Kampung',
      target: FeedActivityTarget(type: 'event', id: 'hajatan'),
      reason: 'trending_going',
    );

    await _pump(tester, item);

    expect(find.text('Banyak yang mau datang'), findsOneWidget);
    expect(find.text('Hajatan Kampung'), findsOneWidget);
  });

  testWidgets('pantun trending: alasan reacted + baris pertama pantun', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'fyp_pantun:01',
      kind: FeedActivityKind.pantun,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Banyak yang bereaksi',
      subtitle: 'Pergi ke pasar membeli ikan',
      target: FeedActivityTarget(type: 'pantun', id: 'p1'),
      reason: 'trending_reacted',
    );

    await _pump(tester, item);

    expect(find.text('Banyak yang bereaksi'), findsOneWidget);
    expect(find.text('Pergi ke pasar membeli ikan'), findsOneWidget);
  });

  testWidgets('menampilkan thumbnail bila previewImageUrl ada', (tester) async {
    const item = FeedActivityItem(
      id: 'word_image:01',
      kind: FeedActivityKind.wordImage,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Menambah foto · "lawang"',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'word', id: 'w1'),
      previewImageUrl: 'https://cdn.example/img.jpg',
    );

    await _pump(tester, item);

    expect(find.byType(CachedNetworkImageWithFallback), findsOneWidget);
  });

  testWidgets('tanpa preview tidak memuat CachedNetworkImageWithFallback', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'word:01',
      kind: FeedActivityKind.word,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: '"lawang"',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'word', id: 'w1'),
    );

    await _pump(tester, item);

    expect(find.byType(CachedNetworkImageWithFallback), findsNothing);
  });

  testWidgets('Jinye audio-only tampil chip play, bukan teks Suara', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'jinye:01',
      kind: FeedActivityKind.jinye,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Suara',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'jinye', id: 'j1'),
      previewAudioUrl: 'https://cdn.example/v.wav',
      previewAudioDurationMs: 5000,
    );

    await _pump(tester, item);

    expect(find.byType(FeedAudioChip), findsOneWidget);
    expect(find.text('Suara'), findsNothing);
    expect(find.textContaining('Rekaman suara'), findsWidgets);
  });

  testWidgets('word_audio tampil slot play di kanan', (tester) async {
    const item = FeedActivityItem(
      id: 'word_audio:01',
      kind: FeedActivityKind.wordAudio,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Merekam suara · "lawang"',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'word', id: 'w1'),
    );

    await _pump(tester, item);

    expect(find.byType(FeedAudioThumb), findsOneWidget);
  });

  testWidgets(
    'CTA Lihat Jinye dengan foto sejajar kanan tile (bukan menjorok)',
    (tester) async {
      const withPhoto = FeedActivityItem(
        id: 'jinye:photo',
        kind: FeedActivityKind.jinye,
        createdAt: '2020-01-01T00:00:00.000Z',
        body: 'Halo dari Sambas',
        actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
        target: FeedActivityTarget(type: 'jinye', id: 'j1'),
        previewImageUrl: 'https://cdn.example/jinye.jpg',
      );
      const withoutPhoto = FeedActivityItem(
        id: 'jinye:text',
        kind: FeedActivityKind.jinye,
        createdAt: '2020-01-01T00:00:00.000Z',
        body: 'Halo dari Sambas',
        actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
        target: FeedActivityTarget(type: 'jinye', id: 'j1'),
      );

      await _pump(tester, withPhoto);
      final ctaPhoto = tester.getRect(find.text('Lihat Jinye'));
      await _pump(tester, withoutPhoto);
      final ctaText = tester.getRect(find.text('Lihat Jinye'));

      // Lebar tile uji = 400; CTA harus di tepi kanan yang sama (±2px).
      expect((ctaPhoto.right - ctaText.right).abs(), lessThan(2.0));
      expect(find.text('Jinye'), findsNothing);
    },
  );

  testWidgets('Karya: judul tetap, label jenis tidak dobel dengan CTA', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'karya:01',
      kind: FeedActivityKind.karya,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Menambahkan karya',
      subtitle: 'Pesta Rakyat',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'karya', id: 'lagu-1'),
    );

    await _pump(tester, item);

    expect(find.text('Pesta Rakyat'), findsOneWidget);
    expect(find.text('Lihat karya'), findsOneWidget);
    expect(find.text('Karya'), findsNothing);
  });

  testWidgets('tanpa CTA, label jenis Jinye tetap', (tester) async {
    const item = FeedActivityItem(
      id: 'jinye:own',
      kind: FeedActivityKind.jinye,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: 'Halo dari Sambas',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'jinye', id: 'j1'),
    );

    await _pump(tester, item, showCta: false);

    expect(find.text('Jinye'), findsOneWidget);
    expect(find.text('Lihat Jinye'), findsNothing);
  });

  testWidgets('tap @username buka profil', (tester) async {
    const item = FeedActivityItem(
      id: 'word:tap-user',
      kind: FeedActivityKind.word,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: '"lawang"',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'word', id: 'w1'),
    );

    await _pump(tester, item);
    await tester.tap(find.text('@budi'));
    await tester.pumpAndSettle();

    expect(find.text('profil:budi'), findsOneWidget);
    expect(find.text('kata'), findsNothing);
  });

  testWidgets('tap body buka target kata', (tester) async {
    const item = FeedActivityItem(
      id: 'word:tap-body',
      kind: FeedActivityKind.word,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: '"lawang"',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'word', id: 'w1'),
    );

    await _pump(tester, item);
    // InkWell baris = target; hindari finder Text.rich lemma.
    await tester.tap(find.byType(InkWell));
    await tester.pumpAndSettle();

    expect(find.text('kata'), findsOneWidget);
    expect(find.text('profil:budi'), findsNothing);
  });

  testWidgets('tap kanan strip header buka target bukan profil', (
    tester,
  ) async {
    const item = FeedActivityItem(
      id: 'word:tap-header-gap',
      kind: FeedActivityKind.word,
      createdAt: '2020-01-01T00:00:00.000Z',
      body: '"lawang"',
      actor: FeedActivityActor(username: 'budi', displayName: 'Budi'),
      target: FeedActivityTarget(type: 'word', id: 'w1'),
    );

    await _pump(tester, item);

    final userBox = tester.getRect(find.text('@budi'));
    // Kanan strip header (bukan teks @username) harus jatuh ke InkWell target.
    await tester.tapAt(Offset(userBox.right + 80, userBox.center.dy));
    await tester.pumpAndSettle();

    expect(find.text('kata'), findsOneWidget);
    expect(find.text('profil:budi'), findsNothing);
  });
}