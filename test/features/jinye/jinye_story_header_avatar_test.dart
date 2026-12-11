import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_ring_frame.dart';
import 'package:sambasku_mobile/features/presence/domain/online_presence.dart';
import 'package:sambasku_mobile/features/presence/presentation/online_presence_provider.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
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

void main() {
  testWidgets('story header: titik hijau saat orang lain online', (tester) async {
    const me = AuthStatusState(
      isAuth: true,
      userId: 'u-me',
      username: 'me',
    );
    final online = OnlinePresenceSnapshot(
      userIds: {'u-budi'},
      usernames: {'budi'},
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(() => _Auth(me)),
          onlinePresenceProvider.overrideWith(() => _Presence(online)),
        ],
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              ...FLocalizations.localizationsDelegates,
            ],
            supportedLocales: const [Locale('id')],
            home: const Scaffold(
              body: JinyeStoryHeaderAvatar(
                name: 'Budi',
                imageUrl: null,
                userId: 'u-budi',
                username: 'budi',
                showOnlinePresence: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(JinyeStoryHeaderAvatar.presenceDotKey), findsOneWidget);
    expect(find.byKey(UserAvatar.onlineDotKey), findsOneWidget);

    final dotLayout = JinyeCircleRingMetrics.cornerPresenceBadgeSize(
      JinyeStoryHeaderAvatar.avatarSize,
    );
    expect(dotLayout, 10);
    final expected = JinyeCircleRingMetrics.photoRimBadgeTopLeft(
      avatarSize: JinyeStoryHeaderAvatar.avatarSize,
      badgeLayoutSize: dotLayout,
    );
    final avatarRect = tester.getRect(find.byType(UserAvatar));
    final dotRect = tester.getRect(find.byKey(JinyeStoryHeaderAvatar.presenceDotKey));
    expect(dotRect.left, closeTo(avatarRect.left + expected.dx, 1.5));
    expect(dotRect.top, closeTo(avatarRect.top + expected.dy, 1.5));
  });

  testWidgets('story header: tanpa titik untuk diri sendiri', (tester) async {
    const me = AuthStatusState(
      isAuth: true,
      userId: 'u-me',
      username: 'me',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWith(() => _Auth(me)),
          onlinePresenceProvider.overrideWith(
            () => _Presence(
              const OnlinePresenceSnapshot(userIds: {'u-me'}),
            ),
          ),
        ],
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              ...FLocalizations.localizationsDelegates,
            ],
            supportedLocales: const [Locale('id')],
            home: const Scaffold(
              body: JinyeStoryHeaderAvatar(
                name: 'Me',
                imageUrl: null,
                userId: 'u-me',
                username: 'me',
                showOnlinePresence: false,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(JinyeStoryHeaderAvatar.presenceDotKey), findsNothing);
  });
}