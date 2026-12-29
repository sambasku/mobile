import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/f_colors_x.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/admin_analytics/domain/entities/dashboard_stats.dart';
import 'package:sambasku_mobile/features/admin_analytics/presentation/widgets/kpi_cards.dart';
import 'package:sambasku_mobile/features/admin_analytics/presentation/widgets/status_bars_panel.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

DashboardStats _stats({
  int verified = 860,
  int published = 900,
  int pendingContributions = 6,
  int pendingWords = 12,
  int openProblems = 2,
  int pendingVerifier = 1,
}) => DashboardStats(
  words: WordsStats(
    total: 1280,
    verified: verified,
    deleted: 4,
    byStatus: {
      'pending_review': pendingWords,
      'draft': 8,
      'published': published,
      'rejected': 3,
    },
  ),
  contributions: ContributionsStats(
    total: 240,
    byStatus: {'pending': pendingContributions},
  ),
  users: const UsersStats(active: 80, onlineRecently: 5, byRole: {}),
  activity: const ActivityStats(auditLogsLast7Days: 42, dailyLast30Days: []),
  problems: ProblemsStats(
    open: openProblems,
    closed: 10,
    bySource: const ProblemSourceByKind(
      bugReports: ProblemSourceCounts(open: 1, closed: 4),
      wordReports: ProblemSourceCounts(open: 1, closed: 6),
    ),
  ),
  verifierApplications: VerifierApplicationsStats(
    pending: pendingVerifier,
    approved: 4,
    rejected: 1,
  ),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  GoRouter? router,
}) async {
  final theme = foruiPalettes['zinc']!.light.touch;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp.router(
        locale: const Locale('id'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        routerConfig:
            router ??
            GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => child),
                GoRoute(
                  path: '/review/session',
                  builder: (_, _) => const Text('sesi tinjau'),
                ),
              ],
            ),
        builder: (context, nav) => FTheme(data: theme, child: nav!),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

Color? _rowValueColor(WidgetTester tester, String label) {
  final row = find.ancestor(of: find.text(label), matching: find.byType(Row));
  final texts = tester.widgetList<Text>(
    find.descendant(of: row.first, matching: find.byType(Text)),
  );
  return texts.last.style?.color;
}

void main() {
  testWidgets('KPI pending pakai kuning brand', (tester) async {
    await _pump(tester, AnalyticsKpiCards(stats: _stats()));
    expect(_textColor(tester, '6 menunggu review'), brandYellow);
    expect(_textColor(tester, '240'), brandYellow);
    expect(_textColor(tester, '1.280'), isNot(brandYellow));
  });

  testWidgets('KPI tanpa antrean tidak pakai warning', (tester) async {
    await _pump(
      tester,
      AnalyticsKpiCards(
        stats: _stats(verified: 0, published: 0, pendingContributions: 0),
      ),
    );
    expect(find.text('Tidak ada antrean.'), findsOneWidget);
    expect(find.text('Total entri kamus'), findsOneWidget);
    expect(_textColor(tester, 'Tidak ada antrean.'), isNot(brandYellow));
    expect(_textColor(tester, '240'), isNot(brandYellow));
  });

  testWidgets('KPI pending buka sesi tinjau', (tester) async {
    await _pump(tester, AnalyticsKpiCards(stats: _stats()));
    await tester.tap(find.text('Kontribusi'));
    await tester.pumpAndSettle();
    expect(find.text('sesi tinjau'), findsOneWidget);
  });

  testWidgets('status pending pakai kuning brand', (tester) async {
    await _pump(tester, AnalyticsCombinedStatusBars(stats: _stats()));
    expect(_textColor(tester, 'Menunggu review'), brandYellow);
    expect(_rowValueColor(tester, 'Menunggu review'), brandYellow);
    expect(_textColor(tester, 'Draft (tidak tayang)'), isNot(brandYellow));

    await tester.tap(find.text('Masalah'));
    await tester.pumpAndSettle();
    expect(_textColor(tester, 'Perlu tindakan'), brandYellow);
    expect(_rowValueColor(tester, 'Perlu tindakan'), brandYellow);

    await tester.tap(find.text('Verifikator'));
    await tester.pumpAndSettle();
    expect(_textColor(tester, 'Menunggu'), brandYellow);
    expect(_rowValueColor(tester, 'Menunggu'), brandYellow);
  });

  testWidgets('status tanpa antrean tidak pakai warning', (tester) async {
    await _pump(
      tester,
      AnalyticsCombinedStatusBars(
        stats: _stats(pendingWords: 0, openProblems: 0, pendingVerifier: 0),
      ),
    );
    expect(_textColor(tester, 'Menunggu review'), isNot(brandYellow));
    expect(_rowValueColor(tester, 'Menunggu review'), isNot(brandYellow));
  });
}
