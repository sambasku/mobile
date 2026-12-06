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
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_strip.dart';
import 'package:sambasku_mobile/features/presence/domain/online_presence.dart';
import 'package:sambasku_mobile/features/presence/presentation/online_presence_provider.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/avatar_online_ring.dart';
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

  testWidgets('profil publik: cincin online tanpa titik', (tester) async {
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
    expect(find.byKey(AvatarOnlineRing.onlineRingKey), findsOneWidget);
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

    final ring = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byType(UserAvatar),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    final border = (ring.decoration as BoxDecoration).border! as Border;
    expect(border.top.width, 2.5);
    final avatar = tester.getRect(find.byType(UserAvatar));
    final dot = tester.getRect(find.byKey(UserAvatar.onlineDotKey));
    expect(dot.center.dy, greaterThan(avatar.center.dy));
  });
}
