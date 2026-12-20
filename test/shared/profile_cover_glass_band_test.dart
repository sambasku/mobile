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

const _leveling = PublicProfileLeveling(
  points: 100,
  level: 3,
  nextLevelPoints: 200,
  titleCode: 'pencatat',
  exploration: 0,
  accuracy: 0,
  depth: 0,
  streakDays: 5,
);

const _profile = PublicProfile(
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
  leveling: _leveling,
);

Future<void> _pumpBand(WidgetTester tester) async {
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
          child: const FScaffold(
            child: ProfileCoverGlassBand(
              profile: _profile,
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
}