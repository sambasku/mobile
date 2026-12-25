import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/review/domain/entities/review_contribution.dart';
import 'package:sambasku_mobile/features/review/domain/entities/review_search_miss.dart';
import 'package:sambasku_mobile/features/review/domain/failures/review_failure.dart';
import 'package:sambasku_mobile/features/review/domain/repositories/review_repository.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_forbidden_page.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_home_page.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_queue_page.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_search_miss_page.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_session_page.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/discussion_review_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/meaning_report_review_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/review_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/review_search_miss_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/review_suggestions_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/utils/leave_review.dart';
import 'package:sambasku_mobile/features/review/presentation/widgets/review_gate.dart';
import 'package:sambasku_mobile/features/review/review_router.dart';

import '../../helpers/l10n_delegates.dart';

const _idA = '01REVIEWITEM0000000000000A';

class _ReviewerAuth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(
    isAuth: true,
    username: 'rina',
    role: 'reviewer',
  );
}

class _ContributorAuth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(
    isAuth: true,
    username: 'budi',
    role: 'contributor',
  );
}

class _FakeReviewRepository implements ReviewRepository {
  _FakeReviewRepository({this.items = const [], this.details = const {}});

  final List<ReviewItem> items;
  final Map<String, ReviewDetail> details;

  @override
  Future<Either<ReviewFailure, ReviewListPage>> list({
    String? status,
    String? entityType,
    String? wordId,
    bool mine = false,
    bool hideSkipped = false,
    bool prioritySort = true,
    int limit = 20,
    String? cursor,
  }) async => Either.right(ReviewListPage(items: items));

  @override
  Future<Either<ReviewFailure, ReviewDetail>> detail(String id) async {
    final cached = details[id];
    if (cached == null) return Either.left(ReviewFailure('tidak dipakai'));
    return Either.right(cached);
  }

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> approve(
    String id, {
    String? comment,
  }) async => Either.left(ReviewFailure('tidak dipakai'));

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> reject(
    String id, {
    required String comment,
  }) async => Either.left(ReviewFailure('tidak dipakai'));

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> correct(
    String id,
    Map<String, dynamic> body,
  ) async => Either.left(ReviewFailure('tidak dipakai'));

  @override
  Future<Either<ReviewFailure, ReviewDecisionResult>> reopen(String id) async =>
      Either.left(ReviewFailure('tidak dipakai'));

  @override
  Future<Either<ReviewFailure, Unit>> skip(String id) async =>
      Either.right(unit);

  @override
  Future<Either<ReviewFailure, Unit>> unskip(String id) async =>
      Either.right(unit);

  @override
  Future<Either<ReviewFailure, Unit>> unverifyWord(String wordId) async =>
      Either.left(ReviewFailure('tidak dipakai'));

  @override
  Future<Either<ReviewFailure, Unit>> verifyMeaning(String meaningId) async =>
      Either.left(ReviewFailure('tidak dipakai'));
}

ReviewDetail _wordDetail() => ReviewDetail(
  contribution: const ReviewItem(
    id: _idA,
    contributorUsername: 'budi',
    entityType: 'word',
    entityId: '01WORD00000000000000000001',
    action: 'create',
    status: 'pending',
    createdAt: '2026-09-23T00:00:00.000Z',
    wordLemma: 'kalintiak',
  ),
  entity: const {
    'lemma': 'kalintiak',
    'wordType': 'word',
    'isVerified': false,
    'meanings': <Map<String, dynamic>>[],
    'images': <Map<String, dynamic>>[],
  },
);

Future<void> _swipeBack(WidgetTester tester) async {
  await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
  await tester.pumpAndSettle();
}

Widget _app(GoRouter router) {
  return MaterialApp.router(
    routerConfig: router,
    localizationsDelegates: appLocalizationDelegates,
    locale: appTestLocale,
    supportedLocales: appTestSupportedLocales,
    builder: (context, child) => FTheme(
      data: foruiPalettes['zinc']!.light.touch,
      child: FToaster(child: child!),
    ),
  );
}

void main() {
  Future<GoRouter> pumpReview(
    WidgetTester tester, {
    required String start,
    AuthStatusNotifier Function()? auth,
    ReviewRepository? repo,
    List<ReviewSearchMiss> misses = const [],
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(path: '/profile', builder: (_, _) => const Text('profil')),
        GoRoute(
          path: ReviewRouter.list.path,
          builder: (_, _) => const ReviewGate(child: ReviewHomePage()),
        ),
        GoRoute(
          path: ReviewRouter.queue.path,
          builder: (_, _) => const ReviewQueuePage(),
        ),
        GoRoute(
          path: ReviewRouter.session.path,
          builder: (_, state) => ReviewSessionPage(
            startId: state.uri.queryParameters['startId'],
            openCorrect: state.uri.queryParameters['mode'] == 'correct',
          ),
        ),
        GoRoute(
          path: ReviewRouter.searchMisses.path,
          builder: (_, _) => const ReviewSearchMissPage(),
        ),
        GoRoute(
          path: '/forbidden',
          builder: (_, _) => const ReviewForbiddenPage(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(auth ?? _ReviewerAuth.new),
          reviewQueueHasPendingProvider.overrideWith((ref) async => false),
          reviewSuggestionsHasPendingProvider.overrideWith((ref) async => false),
          discussionReviewHasPendingProvider.overrideWith((ref) async => false),
          meaningReportReviewHasPendingProvider.overrideWith(
            (ref) async => false,
          ),
          if (repo != null) reviewRepositoryProvider.overrideWithValue(repo),
          reviewSearchMissProvider.overrideWith((ref) async => misses),
        ],
        child: _app(router),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('iOS: swipe hub Area Verifikator kembali ke Profil', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final router = await pumpReview(tester, start: '/profile');
    router.push(ReviewRouter.list.path);
    await tester.pumpAndSettle();
    expect(find.text('Area Verifikator'), findsOneWidget);

    await _swipeBack(tester);
    expect(find.text('profil'), findsOneWidget);
  });

  testWidgets('iOS: swipe antrean tinjau kembali ke hub', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final repo = _FakeReviewRepository(items: [_wordDetail().contribution]);
    final router = await pumpReview(
      tester,
      start: ReviewRouter.list.path,
      repo: repo,
    );
    router.push(ReviewRouter.queue.path);
    await tester.pumpAndSettle();
    expect(find.text('kalintiak'), findsOneWidget);

    await _swipeBack(tester);
    expect(find.text('Area Verifikator'), findsOneWidget);
  });

  testWidgets('iOS: swipe sesi tinjau kembali ke antrean', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final detail = _wordDetail();
    final repo = _FakeReviewRepository(
      items: [detail.contribution],
      details: {_idA: detail},
    );
    final router = await pumpReview(
      tester,
      start: ReviewRouter.queue.path,
      repo: repo,
    );
    router.push(ReviewRouter.sessionPath(startId: _idA));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tinjau'), findsWidgets);

    await _swipeBack(tester);
    expect(find.text('Mulai tinjau'), findsOneWidget);
    expect(find.textContaining('Tinjau ·'), findsNothing);
  });

  testWidgets('iOS: swipe mode koreksi keluar mode dulu', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final detail = _wordDetail();
    final repo = _FakeReviewRepository(
      items: [detail.contribution],
      details: {_idA: detail},
    );
    final router = await pumpReview(
      tester,
      start: ReviewRouter.queue.path,
      repo: repo,
    );
    router.push(ReviewRouter.sessionPath(startId: _idA, openCorrect: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('Koreksi'), findsWidgets);

    await tester.flingFrom(const Offset(2, 400), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tinjau ·'), findsOneWidget);
    expect(find.text('kalintiak'), findsWidgets);
  });

  testWidgets('iOS: swipe layar peran ditolak keluar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final router = await pumpReview(
      tester,
      start: '/profile',
      auth: _ContributorAuth.new,
    );
    router.push('/forbidden');
    await tester.pumpAndSettle();
    expect(find.text('Kamu tidak berwenang meninjau usulan.'), findsOneWidget);

    await _swipeBack(tester);
    expect(find.text('profil'), findsOneWidget);
  });

  testWidgets('iOS: swipe sesi pencarian kosong kembali ke daftar', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    const miss = ReviewSearchMiss(
      id: 'miss-baru',
      term: 'kepayang',
      searchIn: 'lemma',
      hitCount: 7,
      isVisible: false,
      isFulfilled: false,
    );
    final router = await pumpReview(
      tester,
      start: ReviewRouter.list.path,
      misses: const [miss],
    );
    router.push(ReviewRouter.searchMisses.path);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai tinjau (1)'));
    await tester.pumpAndSettle();
    expect(find.text('kepayang'), findsOneWidget);

    await tester.flingFrom(const Offset(2, 400), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Mulai tinjau (1)'), findsOneWidget);
    expect(find.text('Area Verifikator'), findsNothing);
  });

  testWidgets('header back hub dengan stack kembali ke Profil', (tester) async {
    final router = await pumpReview(tester, start: '/profile');
    router.push(ReviewRouter.list.path);
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    expect(find.text('profil'), findsOneWidget);
  });

  testWidgets('header back hub tanpa stack ke Profil', (tester) async {
    await pumpReview(tester, start: ReviewRouter.list.path);
    expect(find.text('Area Verifikator'), findsOneWidget);

    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    expect(find.text('profil'), findsOneWidget);
  });

  testWidgets('header back antrean tanpa stack ke hub', (tester) async {
    final repo = _FakeReviewRepository(items: [_wordDetail().contribution]);
    await pumpReview(tester, start: ReviewRouter.queue.path, repo: repo);
    expect(find.text('Mulai tinjau'), findsOneWidget);

    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    expect(find.text('Area Verifikator'), findsOneWidget);
  });

  testWidgets('reviewCanPop tanpa route/navigator = false', (tester) async {
    late bool value;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            value = reviewCanPop(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(value, isFalse);
  });

  testWidgets('reviewCanPop tanpa ModalRoute pakai GoRouter', (tester) async {
    late bool value;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: InheritedGoRouter(
          goRouter: router,
          child: Builder(
            builder: (context) {
              value = reviewCanPop(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
    expect(value, isFalse);
  });

  testWidgets('overlay iOS abaikan geser pelan di mode koreksi', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final detail = _wordDetail();
    final repo = _FakeReviewRepository(
      items: [detail.contribution],
      details: {_idA: detail},
    );
    final router = await pumpReview(
      tester,
      start: ReviewRouter.queue.path,
      repo: repo,
    );
    router.push(ReviewRouter.sessionPath(startId: _idA, openCorrect: true));
    await tester.pumpAndSettle();
    expect(find.textContaining('Koreksi'), findsWidgets);

    final gesture = await tester.startGesture(const Offset(2, 400));
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump(const Duration(milliseconds: 400));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.textContaining('Koreksi'), findsWidgets);
  });
}
