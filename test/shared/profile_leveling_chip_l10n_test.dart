import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/shared/widgets/profile_leveling_chip.dart';

void main() {
  const leveling = PublicProfileLeveling(
    points: 100,
    level: 3,
    nextLevelPoints: 200,
    titleCode: 'pencatat',
    exploration: 0,
    accuracy: 0,
    depth: 0,
    streakDays: 5,
  );

  testWidgets('ProfileLevelingChip resolves l10n via locale lookup', (
    tester,
  ) async {
    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: Localizations(
          locale: const Locale('id'),
          // No AppLocalizations.delegate: reproduces Crashlytics race where
          // typed l10n is not mounted yet but locale is known.
          delegates: const [GlobalWidgetsLocalizations.delegate],
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: ProfileLevelingChip(leveling: leveling),
          ),
        ),
      ),
    );
    expect(find.textContaining('Level'), findsOneWidget);
    expect(find.textContaining('5'), findsOneWidget);
  });
}