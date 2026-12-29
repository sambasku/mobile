import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/theme/f_colors_x.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/activity/domain/entities/feed_activity_item.dart';
import 'package:sambasku_mobile/features/activity/presentation/widgets/activity_kind_avatar.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_ring_frame.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_strip.dart';
import 'package:sambasku_mobile/features/presence/domain/online_presence.dart';
import 'package:sambasku_mobile/features/presence/presentation/online_presence_provider.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/profile_identity_header.dart';
import 'package:sambasku_mobile/shared/widgets/user_avatar.dart';

class _Auth extends AuthStatusNotifier {
  _Auth(this.status);

  final AuthStatusState status;

  @override
  Future<AuthStatusState> build() async => status;
}

class _Presence extends OnlinePresenceController {
  _Presence(this.snapshot);

  final OnlinePresenceSnapshot snapshot;

  @override
  OnlinePresenceSnapshot build() => snapshot;
}

const _budi = OnlinePresenceSnapshot(userIds: {'u-budi'}, usernames: {'budi'});

const _me = AuthStatusState(isAuth: true, userId: 'me', username: 'saya');

Future<void> _pump(WidgetTester tester, Widget child) async {
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(() => _Auth(_me)),
      onlinePresenceProvider.overrideWith(() => _Presence(_budi)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(data: foruiPalettes['zinc']!.light.touch, child: child),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('titik tampil untuk orang lain, tidak untuk diri sendiri', (
    tester,
  ) async {
    await _pump(
      tester,
      const Column(
        children: [
          UserAvatar(name: 'Budi', username: 'budi', size: 40),
          UserAvatar(name: 'Saya', userId: 'me', username: 'saya', size: 40),
          UserAvatar(name: 'Tanpa id', size: 40),
        ],
      ),
    );

    expect(find.byKey(UserAvatar.onlineDotKey), findsOneWidget);
    expect(find.text('Sedang online'), findsNothing);
    expect(find.bySemanticsLabel('Sedang online'), findsOneWidget);
  });

  testWidgets('feed: badge hijau saat online, tanpa titik', (tester) async {
    final theme = foruiPalettes['zinc']!.light.touch;
    await _pump(
      tester,
      const Center(
        child: ActivityKindAvatar(
          kind: FeedActivityKind.word,
          name: 'Budi',
          username: 'budi',
          size: 40,
        ),
      ),
    );

    expect(find.byKey(UserAvatar.onlineDotKey), findsNothing);
    expect(find.byKey(ActivityKindAvatar.onlineBadgeKey), findsOneWidget);
    final badge = tester.widget<DecoratedBox>(
      find.byKey(ActivityKindAvatar.onlineBadgeKey),
    );
    expect(
      (badge.decoration as BoxDecoration).color,
      theme.colors.success,
    );
  });

  testWidgets('avatar umum: titik selaras offset badge feed', (tester) async {
    await _pump(
      tester,
      const UserAvatar(name: 'Budi', username: 'budi', size: 40),
    );

    final avatar = tester.getRect(find.byType(UserAvatar));
    final dot = tester.getRect(find.byKey(UserAvatar.onlineDotKey));
    expect(dot.right, closeTo(avatar.right + 1, 1.5));
    expect(dot.bottom, closeTo(avatar.bottom + 1, 1.5));
  });

  testWidgets('profil publik: dot berdenyut di kanan bawah cover', (
    tester,
  ) async {
    const width = 400.0;
    await tester.binding.setSurfaceSize(const Size(width, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(
      tester,
      const ProfileIdentityHeader(
        variant: ProfileHeaderVariant.compact,
        displayName: 'Budi',
        username: 'budi',
        userId: 'u-budi',
        onlinePresenceRing: true,
      ),
    );

    expect(find.byKey(UserAvatar.onlineDotKey), findsNothing);
    expect(find.byKey(ProfileIdentityHeader.onlinePresenceKey), findsOneWidget);
    expect(find.text('Sedang online'), findsNothing);
    expect(find.bySemanticsLabel('Sedang online'), findsOneWidget);

    final dot = tester.getRect(find.byKey(ProfileIdentityHeader.onlinePresenceKey));
    final avatar = tester.getRect(find.byType(UserAvatar));
    expect(
      dot.center.dy - avatar.center.dy,
      closeTo(ProfileIdentityHeader.onlinePresenceBelowCoverGap, 4),
    );
    expect(dot.center.dy, greaterThan(avatar.center.dy));
    expect(dot.right, lessThan(width));
    expect(dot.right, greaterThan(avatar.right));
  });

  testWidgets('cincin Jinye tetap ada saat titik online di kanan bawah', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWith(() => _Auth(_me)),
        onlinePresenceProvider.overrideWith(() => _Presence(_budi)),
        jinyeCirclesProvider.overrideWith(
          (ref) async => JinyeCirclePage(
            me: null,
            items: [
              JinyeCircleItem(
                userId: 'u-budi',
                username: 'budi',
                displayName: 'Budi',
                avatarUrl: null,
                jinyeId: 'j1',
                createdAt: DateTime.utc(2026),
                thumbUrl: null,
                seen: false,
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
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
    await tester.pump();

    final ring = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byKey(JinyeCircleRingFrame.frameKey),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.painter)
        .whereType<JinyeCircleRingPainter>()
        .single;
    expect(ring.strokeWidth, 2.5);
    expect(
      find.byKey(JinyeCircleStrip.onlinePresenceBadgeKey),
      findsOneWidget,
    );
    final frame = JinyeCircleStrip.frameDiameterForTest(52);
    final dotLayout = JinyeCircleRingFrame.addBadgeSize;
    final expected = JinyeCircleStrip.onlineDotTopLeftForTest(
      frameDiameter: frame,
      dotLayoutSize: dotLayout,
    );
    final ringFrame = tester.getRect(
      find.byKey(JinyeCircleRingFrame.frameKey),
    );
    final badge = tester.getRect(
      find.byKey(JinyeCircleStrip.onlinePresenceBadgeKey),
    );
    expect(find.byIcon(FLucideIcons.messageCircle), findsNothing);
    expect(find.byKey(UserAvatar.onlineDotKey), findsOneWidget);
    final onlineDot = tester.widget<DecoratedBox>(
      find.byKey(UserAvatar.onlineDotKey),
    );
    expect(
      (onlineDot.decoration as BoxDecoration).color,
      foruiPalettes['zinc']!.light.touch.colors.success,
    );
    expect(badge.width, closeTo(dotLayout, 1.5));
    expect(badge.left, closeTo(ringFrame.left + expected.dx, 1.5));
    expect(badge.top, closeTo(ringFrame.top + expected.dy, 1.5));
  });
}
