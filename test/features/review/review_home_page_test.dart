import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_home_page.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/discussion_review_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/meaning_report_review_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/review_providers.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/review_suggestions_providers.dart';
import 'package:sambasku_mobile/features/review/review_router.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  // Enriching kata sudah lewat usulan di detail kata - bukan menu hub.
  for (final role in ['admin', 'reviewer', 'root', 'contributor', 'editor']) {
    testWidgets('$role tidak melihat tile "Perbaiki/lengkapi kata"', (
      tester,
    ) async {
      await pumpHome(tester, role);
      expect(
        find.widgetWithText(FTile, 'Perbaiki/lengkapi kata'),
        findsNothing,
      );
    });
  }

  testWidgets('tanpa role (tamu) tidak melihat tile', (tester) async {
    await pumpHome(tester, null);
    expect(find.widgetWithText(FTile, 'Perbaiki/lengkapi kata'), findsNothing);
  });

  testWidgets('reviewer melihat tile Laporan makna', (tester) async {
    await pumpHome(tester, 'reviewer');
    expect(find.widgetWithText(FTile, 'Laporan makna'), findsOneWidget);
  });

  // #88: panel pencarian kosong = kerjaan verifikator (tayangkan / usul).
  for (final role in ['admin', 'reviewer', 'root']) {
    testWidgets('$role melihat tile "Pencarian kosong"', (tester) async {
      await pumpHome(tester, role);
      expect(find.widgetWithText(FTile, 'Pencarian kosong'), findsOneWidget);
    });
  }

  for (final role in ['contributor', 'editor']) {
    testWidgets('$role tidak melihat tile "Pencarian kosong"', (tester) async {
      await pumpHome(tester, role);
      expect(find.widgetWithText(FTile, 'Pencarian kosong'), findsNothing);
    });
  }

  testWidgets('tap tile pencarian kosong membuka panel', (tester) async {
    final router = await pumpHome(tester, 'reviewer');

    await tester.tap(find.widgetWithText(FTile, 'Pencarian kosong'));
    await tester.pumpAndSettle();

    expect(find.text('daftar miss'), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.matches.map(
        (m) => m.matchedLocation,
      ),
      contains(ReviewRouter.searchMisses.path),
    );
  });
}

Future<GoRouter> pumpHome(WidgetTester tester, String? role) async {
  final router = GoRouter(
    initialLocation: '/review',
    routes: [
      GoRoute(path: '/review', builder: (_, _) => const ReviewHomePage()),
      GoRoute(
        path: ReviewRouter.searchMisses.path,
        builder: (_, _) => const Scaffold(body: Text('daftar miss')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authStatusProvider.overrideWith(() => _FakeAuthStatus(role)),
        // Hilangkan panggilan jaringan: hub hanya butuh badge "ada antrean".
        reviewQueueHasPendingProvider.overrideWith((ref) async => false),
        reviewSuggestionsHasPendingProvider.overrideWith((ref) async => false),
        discussionReviewHasPendingProvider.overrideWith((ref) async => false),
        meaningReportReviewHasPendingProvider.overrideWith(
          (ref) async => false,
        ),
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
          child: child!,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return router;
}

class _FakeAuthStatus extends AuthStatusNotifier {
  _FakeAuthStatus(this.role);

  final String? role;

  @override
  Future<AuthStatusState> build() async =>
      AuthStatusState(isAuth: role != null, username: 'tester', role: role);
}
