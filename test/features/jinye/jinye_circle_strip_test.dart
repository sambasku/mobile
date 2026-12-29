import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_ring_frame.dart';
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
  bool dark = false,
}) async {
  final palette = foruiPalettes['zinc']!;
  final theme = (dark ? palette.dark : palette.light).touch;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        jinyeCirclesProvider.overrideWith((ref) async => page),
        authStatusProvider.overrideWith(
          () => _FakeAuthStatus(isAuth: isAuth),
        ),
      ],
      child: MaterialApp(
        theme: theme.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: theme,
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

      const yellow = Color(0xFFF5C435);
      final plus = find.byIcon(FLucideIcons.plus);
      expect(plus, findsOneWidget);
      final badge = tester.widget<DecoratedBox>(
        find.ancestor(of: plus, matching: find.byType(DecoratedBox)).first,
      );
      expect((badge.decoration as BoxDecoration).color, yellow);
      expect(
        (badge.decoration as BoxDecoration).color,
        isNot(const Color(0xFF16A34A)),
      );
      expect(tester.widget<Icon>(plus).color, const Color(0xFF18181B));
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

  const unseenColor = Color(0xFFF5C435);
  for (final dark in const [false, true]) {
    testWidgets(
      'cincin belum dilihat pakai kuning (${dark ? 'gelap' : 'terang'})',
      (tester) async {
        JinyeCircleItem item(String name, {required bool seen}) =>
            JinyeCircleItem(
              userId: 'u-$name',
              username: name,
              displayName: name,
              avatarUrl: null,
              jinyeId: 'j-$name',
              createdAt: DateTime.utc(2026),
              thumbUrl: null,
              seen: seen,
            );
        await _pumpStrip(
          tester,
          dark: dark,
          page: JinyeCirclePage(
            me: null,
            items: [item('budi', seen: false), item('siti', seen: true)],
          ),
        );

        final rings = tester
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((paint) => paint.painter)
            .whereType<JinyeCircleRingPainter>()
            .toList();
        expect(rings, hasLength(2));
        expect(rings.first.ringColor, unseenColor);
        expect(rings.first.unseenColor, unseenColor);
        expect(rings.last.ringColor, isNot(unseenColor));
      },
    );
  }
}
