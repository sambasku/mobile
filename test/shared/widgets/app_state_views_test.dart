import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/shared/widgets/app_state_views.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../helpers/l10n_delegates.dart';

Widget _app(
  Widget child, {
  double textScale = 1,
  bool disableAnimations = false,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => FScaffold(child: child),
      ),
      GoRoute(path: '/login', builder: (_, _) => const Text('halaman-login')),
    ],
  );
  return MaterialApp.router(
    locale: appTestLocale,
    supportedLocales: appTestSupportedLocales,
    localizationsDelegates: appLocalizationDelegates,
    routerConfig: router,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: FTheme(data: FTheme.neutral.light.touch, child: child!),
    ),
  );
}

void main() {
  testWidgets('LoginRequiredView membuka halaman masuk', (tester) async {
    await tester.pumpWidget(
      _app(
        const LoginRequiredView(icon: FLucideIcons.bell, title: 'Masuk dulu'),
      ),
    );
    expect(find.text('Masuk dulu'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('halaman-login'), findsOneWidget);
  });

  testWidgets('LoadErrorView scrollable: pesan tampil, tombol dan tarik memuat '
      'ulang', (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      _app(
        LoadErrorView(
          title: 'Gagal memuat usulan',
          message: 'Periksa koneksi.',
          scrollable: true,
          onRetry: () => retries++,
        ),
      ),
    );
    expect(find.text('Gagal memuat usulan'), findsOneWidget);
    expect(find.text('Periksa koneksi.'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(retries, 1);

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(retries, 2);
  });

  testWidgets('AppStateView aman di sliver dan teks besar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _app(
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppStateView(
                icon: FLucideIcons.users,
                title: 'Belum ada komunitas yang terdaftar di sini',
                message: 'Usulkan komunitas pertama supaya orang lain tahu.',
                actionLabel: 'Usulkan komunitas',
                onAction: () {},
              ),
            ),
          ],
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> openDrawer(WidgetTester tester, {bool still = false}) async {
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FButton(
            onPress: () => showAppSideDrawer<void>(
              context,
              barrierLabel: 'Tutup filter',
              builder: (_) => const Text('isi-panel'),
            ),
            child: const Text('Buka'),
          ),
        ),
        disableAnimations: still,
      ),
    );
    await tester.tap(find.text('Buka'));
  }

  testWidgets('showAppSideDrawer menempel di kanan dan bisa ditutup', (
    tester,
  ) async {
    await openDrawer(tester);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('isi-panel')).dx, 800 - 320);

    await tester.tapAt(const Offset(10, 300));
    await tester.pumpAndSettle();
    expect(find.text('isi-panel'), findsNothing);
  });

  testWidgets('showAppSideDrawer langsung tampil bila gerakan dikurangi', (
    tester,
  ) async {
    await openDrawer(tester, still: true);
    await tester.pump();
    await tester.pump();
    expect(tester.getTopLeft(find.text('isi-panel')).dx, 800 - 320);
    await tester.pumpAndSettle();
  });
}
