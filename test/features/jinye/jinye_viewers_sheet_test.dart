import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_viewers_sheet.dart';
import 'package:sambasku_mobile/features/user_profile/user_profile_router.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

JinyeViewer _viewer(String id, String? username) => JinyeViewer(
  userId: id,
  username: username,
  displayName: username == null ? 'Tanpa Handle' : 'Nama $username',
  avatarUrl: null,
  seenAt: DateTime(2026, 12, 16),
);

Future<void> _pump(WidgetTester tester, List<JinyeViewer> items) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showJinyeViewersSheet(context, jinyeId: 'j1'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: UserProfileRouter.profile.path,
        name: UserProfileRouter.profile.name,
        builder: (_, state) =>
            Text('profil:${state.pathParameters['username']}'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        jinyeViewersProvider.overrideWith(
          (ref, id) async => JinyeViewerPage(
            items: items,
            nextCursor: null,
            hasMore: false,
          ),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        builder: (_, child) =>
            FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tap penonton ber-username membuka profil publik', (
    tester,
  ) async {
    await _pump(tester, [_viewer('u1', 'Budi')]);

    await tester.tap(find.text('Nama Budi'));
    await tester.pumpAndSettle();

    // username dinormalisasi lowercase oleh UserProfileRouter.open
    expect(find.text('profil:budi'), findsOneWidget);
  });

  testWidgets('penonton tanpa username tidak bisa di-tap', (tester) async {
    await _pump(tester, [_viewer('u2', null)]);

    await tester.tap(find.text('Tanpa Handle'));
    await tester.pumpAndSettle();

    expect(find.textContaining('profil:'), findsNothing);
    expect(find.text('Tanpa Handle'), findsOneWidget);
  });
}
