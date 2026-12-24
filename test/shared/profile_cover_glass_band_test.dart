import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/achievement/domain/entities/achievement.dart';
import 'package:sambasku_mobile/features/achievement/presentation/providers/achievement_providers.dart';
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/features/user_profile/presentation/widgets/profile_cover_glass_band.dart';

import '../helpers/l10n_delegates.dart';

Achievement _ownedBadge(int i) => Achievement(
  id: 'id$i',
  code: 'code$i',
  title: 'Badge $i',
  description: 'd',
  category: 'kontribusi',
  rewardType: 'badge',
  isActive: true,
  userAchievementId: 'ua$i',
);

PublicProfileLeveling _leveling({int days = 5, bool? activeToday}) =>
    PublicProfileLeveling(
      points: 100,
      level: 3,
      nextLevelPoints: 200,
      titleCode: 'pencatat',
      exploration: 0,
      accuracy: 0,
      depth: 0,
      streakDays: days,
      streakActiveToday: activeToday,
    );

PublicProfile _profile(PublicProfileLeveling leveling) => PublicProfile(
  username: 'budi',
  displayName: 'Budi',
  role: 'user',
  isVerifier: false,
  joinedAt: '2024-01-01T00:00:00Z',
  contributionsApproved: 1,
  wordsApproved: 1,
  correctionsApproved: 0,
  verificationsDone: 0,
  commentsPublished: 0,
  leveling: leveling,
);

Future<void> _pumpBand(
  WidgetTester tester, {
  PublicProfileLeveling? leveling,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        myAchievementsProvider().overrideWith(
          (ref) async => [_ownedBadge(1), _ownedBadge(2)],
        ),
      ],
      child: MaterialApp(
        locale: appTestLocale,
        supportedLocales: appTestSupportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: FScaffold(
            child: ProfileCoverGlassBand(
              profile: _profile(leveling ?? _leveling()),
              isOwnProfile: true,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('band menampilkan Level, streak, dan jumlah lencana', (
    tester,
  ) async {
    await _pumpBand(tester);

    expect(find.text('Level'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.byIcon(FLucideIcons.flame), findsOneWidget);
    expect(find.byIcon(FLucideIcons.medal), findsOneWidget);
  });

  final colors = foruiPalettes['zinc']!.light.touch.colors;
  for (final (name, leveling, color) in [
    ('aktif hari ini: merah', _leveling(activeToday: true), colors.destructive),
    (
      'belum aktif hari ini: abu-abu',
      _leveling(activeToday: false),
      colors.mutedForeground,
    ),
    ('streak 0: abu-abu', _leveling(days: 0), colors.mutedForeground),
    ('API lama tanpa status: merah', _leveling(), colors.destructive),
  ]) {
    testWidgets('warna streak $name', (tester) async {
      await _pumpBand(tester, leveling: leveling);
      expect(tester.widget<Icon>(find.byIcon(FLucideIcons.flame)).color, color);
    });
  }
}
