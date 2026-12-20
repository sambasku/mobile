import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/features/activity/data/activity_feed_repository.dart';
import 'package:sambasku_mobile/features/activity/domain/entities/feed_activity_item.dart';
import 'package:sambasku_mobile/features/activity/presentation/providers/activity_feed_providers.dart';
import 'package:sambasku_mobile/features/activity/presentation/providers/home_hashtag_trending_provider.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_detail.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_of_day.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/pages/home_search_page.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/providers/word_of_day_providers.dart';
import 'package:sambasku_mobile/features/hot_topics/domain/hot_topics.dart';
import 'package:sambasku_mobile/features/hot_topics/presentation/providers/hot_topics_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/search_hub/domain/search_hub_models.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

/// Chip beranda: Semua / Rekomendasi / Trending / Bekesah / Pengumuman.
class RecordingRepository implements ActivityFeedRepository {
  final calls = <FeedCategory>[];

  int itemCount = 1;

  @override
  Future<ActivityFeedPage> list({
    int limit = 20,
    String? cursor,
    bool forceRefresh = false,
    bool excludeSelf = false,
    String? viewerKey,
    FeedCategory category = FeedCategory.all,
  }) async {
    calls.add(category);
    return ActivityFeedPage(
      items: [
        for (var i = 0; i < itemCount; i++)
          FeedActivityItem(
            id: 'a-${category.wire}-$i',
            kind: FeedActivityKind.comment,
            createdAt: '2026-10-01T10:00:00Z',
            body: 'aktivitas kategori ${category.wire} baris $i',
            actor: const FeedActivityActor(
              username: 'budi',
              displayName: 'Budi Santoso',
            ),
          ),
      ],
      nextCursor: null,
      hasMore: false,
    );
  }
}

void main() {
  testWidgets('chips: lima chip berurutan termasuk Bekesah', (tester) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo);

    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Rekomendasi'), findsOneWidget);
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('Bekesah'), findsOneWidget);
    expect(find.text('Pengumuman'), findsOneWidget);

    expect(find.text('Perbaikan'), findsNothing);
    expect(find.text('Eksplorasi'), findsNothing);
    expect(find.text('Jinye'), findsNothing);
    expect(find.text('Warga'), findsNothing);

    final screenLeft = tester.getTopLeft(find.byType(FTheme)).dx;
    final listLeft = tester
        .getTopLeft(find.byKey(const ValueKey('feed_category_chips')))
        .dx;
    expect(listLeft - screenLeft, lessThan(1));

    final chipTop = tester.getTopLeft(find.text('Semua')).dy;
    final firstItemTop = tester
        .getTopLeft(find.textContaining('aktivitas kategori all'))
        .dy;
    expect(chipTop, lessThan(firstItemTop));
  });

  testWidgets('kategori activity lain TIDAK load sebelum chip di-tap', (
    tester,
  ) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo);
    await tester.pumpAndSettle();

    expect(repo.calls, [FeedCategory.all]);

    await tapChip(tester, 'Pengumuman');

    expect(repo.calls, contains(FeedCategory.announcement));
    expect(
      repo.calls.where((c) => c == FeedCategory.announcement),
      hasLength(1),
    );
  });

  testWidgets('tap chip Trending tidak memanggil activity feed', (
    tester,
  ) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo);
    await tester.pumpAndSettle();
    final before = repo.calls.length;

    await tapChip(tester, 'Trending');
    await tester.pumpAndSettle();

    expect(repo.calls.length, before);
    expect(find.text('#sambas'), findsOneWidget);
  });

  testWidgets('tap chip Bekesah tidak memanggil activity feed', (tester) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo, authLoggedIn: false);
    await tester.pumpAndSettle();
    final before = repo.calls.length;

    await tapChip(tester, 'Bekesah');
    await tester.pumpAndSettle();

    expect(repo.calls.length, before);
    expect(
      find.textContaining('Masuk dulu untuk melihat Bekesah'),
      findsOneWidget,
    );
  });

  testWidgets('tap chip yang sama dua kali = satu request (cache memori)', (
    tester,
  ) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo);
    await tester.pumpAndSettle();

    await tapChip(tester, 'Pengumuman');
    await tester.pumpAndSettle();
    final afterFirst = repo.calls
        .where((c) => c == FeedCategory.announcement)
        .length;

    await tapChip(tester, 'Semua');
    await tester.pumpAndSettle();
    await tapChip(tester, 'Pengumuman');
    await tester.pumpAndSettle();

    expect(
      repo.calls.where((c) => c == FeedCategory.announcement).length,
      afterFirst,
      reason: 'kategori yang sudah pernah dimuat tidak boleh fetch ulang',
    );
  });

  testWidgets('konten chip ikut berubah sesuai kategori', (tester) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo);
    await tester.pumpAndSettle();

    await tapChip(tester, 'Pengumuman');
    await tester.pumpAndSettle();

    expect(
      find.textContaining('aktivitas kategori announcement'),
      findsOneWidget,
    );
    expect(find.textContaining('aktivitas kategori all'), findsNothing);
  });

  testWidgets('chip terpilih tetap benar & bisa di-tap saat kategori memuat', (
    tester,
  ) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pengumuman'));
    await tester.pump();

    expect(find.byKey(const ValueKey('feed_category_chips')), findsOneWidget);
    final chip = find.ancestor(
      of: find.text('Pengumuman'),
      matching: find.byType(FBadge),
    );
    expect(
      tester.widget<FBadge>(chip).variant,
      FBadgeVariant.primary,
      reason: 'chip yang di-tap harus tampil terpilih selama loading',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('baris chip menempel di bawah app bar saat feed di-scroll', (
    tester,
  ) async {
    final repo = RecordingRepository();
    await pumpHome(tester, repo, itemCount: 30);
    await tester.pumpAndSettle();

    final chipTopBefore = tester.getTopLeft(find.text('Semua')).dy;
    final feed = find
        .byWidgetPredicate((w) => w is CustomScrollView && w.controller != null)
        .first;
    await tester.drag(feed, const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.text('Semua'), findsOneWidget);
    final chipTopAfter = tester.getTopLeft(find.text('Semua')).dy;
    expect(
      chipTopAfter,
      lessThan(chipTopBefore),
      reason: 'baris chip harus naik ke atas (menempel) saat feed di-scroll',
    );
    expect(
      chipTopAfter,
      greaterThanOrEqualTo(0),
      reason: 'baris chip harus tetap di dalam viewport',
    );
  });
}

Future<void> tapChip(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> pumpHome(
  WidgetTester tester,
  RecordingRepository repo, {
  int itemCount = 1,
  bool authLoggedIn = false,
}) async {
  repo.itemCount = itemCount;
  final wotd = WordOfDay(
    word: const WordDetail(
      id: 'w1',
      lemma: 'lading',
      languageId: 'mly-smb',
      wordType: 'lemma',
      status: 'published',
      isVerified: true,
      isCorrected: false,
      meanings: [WordMeaning(id: 'm1', definition: 'cicada', orderIndex: 0)],
    ),
    date: '2026-10-02',
    isNewThisWeek: false,
  );

  tester.view.physicalSize = const Size(1000, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  const emptyHot = HotTopicsBundle(
    verified: HotTopicTab(
      items: [],
      meta: HotTopicTabMeta(inWindow: 0, backfilled: 0, backfillUsed: false),
    ),
    commented: HotTopicTab(
      items: [],
      meta: HotTopicTabMeta(inWindow: 0, backfilled: 0, backfillUsed: false),
    ),
    searched: HotTopicTab(
      items: [],
      meta: HotTopicTabMeta(inWindow: 0, backfilled: 0, backfillUsed: false),
    ),
    proposed: HotTopicTab(
      items: [],
      meta: HotTopicTabMeta(inWindow: 0, backfilled: 0, backfillUsed: false),
    ),
    viewed: HotTopicTab(
      items: [],
      meta: HotTopicTabMeta(inWindow: 0, backfilled: 0, backfillUsed: false),
    ),
    check: HotTopicTab(
      items: [],
      meta: HotTopicTabMeta(inWindow: 0, backfilled: 0, backfillUsed: false),
    ),
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activityFeedRepositoryProvider.overrideWithValue(repo),
        wordOfDayProvider.overrideWith((ref) async => wotd),
        hotTopicsProvider.overrideWith((ref) async => emptyHot),
        jinyeCirclesProvider.overrideWith(
          (ref) async => const JinyeCirclePage(me: null, items: []),
        ),
        homeHashtagTrendingProvider.overrideWith(
          () => _FakeHomeHashtagTrending(),
        ),
        authStatusProvider.overrideWith(
          () => _FakeAuthStatus(loggedIn: authLoggedIn),
        ),
      ],
      child: FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeSearchPage(),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
}

class _FakeHomeHashtagTrending extends HomeHashtagTrendingNotifier {
  @override
  Future<List<TrendingHashtag>> build() async => const [
    TrendingHashtag(tag: 'sambas', recentAuthors: 3),
  ];
}

class _FakeAuthStatus extends AuthStatusNotifier {
  _FakeAuthStatus({required this.loggedIn});

  final bool loggedIn;

  @override
  Future<AuthStatusState> build() async =>
      AuthStatusState(isAuth: loggedIn, userId: loggedIn ? 'u1' : null);
}
