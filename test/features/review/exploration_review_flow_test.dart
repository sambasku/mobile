import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/place.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/places_providers.dart';
import 'package:sambasku_mobile/features/review/domain/entities/exploration_proposal.dart';
import 'package:sambasku_mobile/features/review/domain/failures/review_failure.dart';
import 'package:sambasku_mobile/features/review/domain/repositories/exploration_review_repository.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/exploration_review_providers.dart';
import 'package:sambasku_mobile/features/review/review_router.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  for (final domain in ExplorationReviewDomain.values) {
    testWidgets('${domain.name}: submenu -> daftar -> detail -> setujui', (
      tester,
    ) async {
      final repo = _FakeRepo();
      await _pump(tester, repo, places: Future.value(const []));
      await tester.tap(find.byType(FTile).at(
        [
          ExplorationReviewDomain.usaha,
          ExplorationReviewDomain.place,
          ExplorationReviewDomain.culinary,
          ExplorationReviewDomain.event,
          ExplorationReviewDomain.layanan,
        ].indexOf(domain),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Contoh ${domain.name}'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Setujui'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      expect(repo.approved, ['${domain.name}-1']);
      // Kembali ke daftar yang sudah kosong.
      expect(find.text('Tidak ada usulan menunggu'), findsOneWidget);
      expect(find.text('Detail usulan'), findsNothing);
    });
  }

  testWidgets('setujui wisata: katalog lambat tidak menahan halaman', (
    tester,
  ) async {
    final repo = _FakeRepo();
    final never = Completer<List<Place>?>();
    await _pump(tester, repo, places: never.future);
    await tester.tap(find.byType(FTile).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contoh place'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Setujui'));
    // Selama animasi menutup pun isi usulan tidak berganti jadi pesan gagal.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('Gagal memuat'), findsNothing);
      expect(find.textContaining('sudah ditinjau'), findsNothing);
    }
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Detail usulan'), findsNothing);
  });

  testWidgets('submenu menampilkan jumlah, kosong, dan gagal muat', (
    tester,
  ) async {
    final repo = _FakeRepo()
      ..approved.add('event-1')
      ..failing = ExplorationReviewDomain.layanan;
    await _pump(tester, repo, places: Future.value(const []));
    expect(find.text('1 menunggu ditinjau'), findsNWidgets(3));
    expect(find.text('Tidak ada yang menunggu'), findsOneWidget);
    expect(find.textContaining('Gagal memuat'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester,
  _FakeRepo repo, {
  required Future<List<Place>?> places,
}) async {
  final router = GoRouter(
    initialLocation: ReviewRouter.exploration.path,
    routes: [
      for (final r in ReviewRouter.routes.whereType<GoRoute>())
        if (r.builder != null)
        GoRoute(path: r.path, builder: r.builder),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        authStatusProvider.overrideWith(_FakeAuthStatus.new),
        explorationReviewRepositoryProvider.overrideWithValue(repo),
        placesRefreshProvider.overrideWith((ref) => places),
        explorationNamesProvider.overrideWith((ref, _) async => const {}),
      ],
      child: MaterialApp.router(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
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
  await tester.pumpAndSettle();
}

class _FakeRepo implements ExplorationReviewRepository {
  final approved = <String>[];
  ExplorationReviewDomain? failing;

  @override
  Future<Either<ReviewFailure, List<ExplorationProposal>>> listPending(
    ExplorationReviewDomain domain, {
    ExplorationListQuery query = const ExplorationListQuery(),
  }) async {
    if (domain == failing) return Either.left(ReviewFailure('gagal'));
    final id = '${domain.name}-1';
    return Either.right([
      if (!approved.contains(id))
        ExplorationProposal(
          id: id,
          domain: domain,
          status: 'pending',
          title: 'Contoh ${domain.name}',
          createdAtLabel: '1 Des 2026',
          payload: const {'name': 'x', 'region_id': '01HX', 'lat': 1.2},
        ),
    ]);
  }

  @override
  Future<Either<ReviewFailure, Unit>> approve(
    ExplorationReviewDomain domain,
    String id,
  ) async {
    approved.add(id);
    return Either.right(unit);
  }

  @override
  Future<Either<ReviewFailure, Unit>> reject(
    ExplorationReviewDomain domain,
    String id, {
    required String reasonCode,
    String? reasonText,
  }) async => Either.right(unit);

  @override
  Future<Either<ReviewFailure, Unit>> requestRevision(
    ExplorationReviewDomain domain,
    String id, {
    required String note,
  }) async => Either.right(unit);
}

class _FakeAuthStatus extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, username: 'uji', role: 'reviewer');
}
