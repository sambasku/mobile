import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_strip.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _FakeAuthStatus extends AuthStatusNotifier {
  _FakeAuthStatus({required this.isAuth});

  final bool isAuth;

  @override
  Future<AuthStatusState> build() async => AuthStatusState(
    isAuth: isAuth,
    username: isAuth ? 'aku' : null,
    userId: isAuth ? 'u1' : null,
  );
}

Future<void> _pumpStrip(
  WidgetTester tester, {
  required JinyeCirclePage page,
  bool isAuth = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        jinyeCirclesProvider.overrideWith((ref) async => page),
        authStatusProvider.overrideWith(
          () => _FakeAuthStatus(isAuth: isAuth),
        ),
      ],
      child: MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Scaffold(body: JinyeCircleStrip()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'login tanpa Jinye aktif: strip tetap tampil ring sendiri (CTA buat)',
    (tester) async {
      await _pumpStrip(
        tester,
        isAuth: true,
        page: const JinyeCirclePage(
          me: JinyeCircleMe(
            userId: 'u1',
            username: 'aku',
            displayName: 'Aku',
            avatarUrl: null,
            jinyeId: null,
            createdAt: null,
            thumbUrl: null,
            seen: true,
          ),
          items: [],
        ),
      );

      expect(find.text('Jinye biak'), findsOneWidget);
      expect(find.text('Aku'), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    },
  );

  testWidgets('guest tanpa ring orang: strip disembunyikan', (tester) async {
    await _pumpStrip(
      tester,
      page: const JinyeCirclePage(me: null, items: []),
    );

    expect(find.text('Aku'), findsNothing);
    expect(find.byType(ListView), findsNothing);
  });
}
