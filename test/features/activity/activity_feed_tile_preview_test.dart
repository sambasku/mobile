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

Future<void> _pump(WidgetTester tester, FeedActivityItem item) async {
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
            child: ActivityFeedTile(item: item),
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