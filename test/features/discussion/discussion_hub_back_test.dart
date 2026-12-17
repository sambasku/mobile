import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/discussion/presentation/pages/discussion_hub_shell.dart';

import '../../helpers/l10n_delegates.dart';

class _GuestAuth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(isAuth: false);
}

void main() {
  final rootKey = GlobalKey<NavigatorState>();

  Future<GoRouter> pumpHub(WidgetTester tester, {required String start}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: start,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        StatefulShellRoute.indexedStack(
          parentNavigatorKey: rootKey,
          builder: (_, _, shell) => DiscussionHubShell(navigationShell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/discussions',
                  builder: (_, _) => const Text('chat-tab'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/discussions/rooms',
                  builder: (_, _) => const Text('rooms-tab'),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/discussions/:id',
          parentNavigatorKey: rootKey,
          builder: (_, _) => const Text('detail'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authStatusProvider.overrideWith(_GuestAuth.new)],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('hub dibuka lewat go: back di Ruang Diskusi ke Chat, lalu Home', (
    tester,
  ) async {
    final router = await pumpHub(tester, start: '/discussions');
    router.go('/discussions/rooms');
    await tester.pumpAndSettle();
    expect(find.text('rooms-tab'), findsOneWidget);

    await systemBack(tester);
    expect(find.text('chat-tab'), findsOneWidget);

    await systemBack(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('hub di-push dari Home: back dari Ruang Diskusi keluar hub', (
    tester,
  ) async {
    final router = await pumpHub(tester, start: '/');
    router.push('/discussions/rooms');
    await tester.pumpAndSettle();
    expect(find.text('rooms-tab'), findsOneWidget);

    await systemBack(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('iOS: swipe-back dari tepi kiri di Ruang Diskusi keluar hub', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final router = await pumpHub(tester, start: '/');
    router.push('/discussions/rooms');
    await tester.pumpAndSettle();
    expect(find.text('rooms-tab'), findsOneWidget);

    await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('iOS: tanpa stack, swipe tepi kiri di Ruang Diskusi ke Chat', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await pumpHub(tester, start: '/discussions/rooms');
    expect(find.text('rooms-tab'), findsOneWidget);

    await tester.flingFrom(const Offset(2, 400), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('chat-tab'), findsOneWidget);
  });

  testWidgets('back dari detail kembali ke Ruang Diskusi, back lagi bekerja', (
    tester,
  ) async {
    final router = await pumpHub(tester, start: '/discussions/rooms');
    router.push('/discussions/abc');
    await tester.pumpAndSettle();
    expect(find.text('detail'), findsOneWidget);

    await systemBack(tester);
    expect(find.text('rooms-tab'), findsOneWidget);

    await systemBack(tester);
    expect(find.text('chat-tab'), findsOneWidget);
  });
}
