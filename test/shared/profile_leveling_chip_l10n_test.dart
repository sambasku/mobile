import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, MaterialApp;
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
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

  const groups = {
    'Pemula': ['peninjau', 'pencatat', 'penyumbang'],
    'Penyumbang': ['pengumpul', 'penggiat', 'penjaga-jejak'],
    'Andalan': ['penghubung', 'pewaris', 'penjaga-warisan'],
    'Ahli': ['sesepuh', 'tetua', 'pengayom'],
    'Legenda': ['pelestari', 'empu', 'legenda'],
  };

  for (final locale in AppLocalizations.supportedLocales) {
    test('15 kode gelar terbagi ke 5 kelompok ($locale)', () {
      final l10n = lookupAppLocalizations(locale);
      final descriptions = <String?>{};
      groups.forEach((title, codes) {
        final perCode = codes
            .map((c) => ProfileLevelingChip.groupDescriptionForCode(l10n, c))
            .toSet();
        for (final code in codes) {
          expect(ProfileLevelingChip.titleForCode(l10n, code), title);
        }
        expect(perCode, hasLength(1));
        descriptions.addAll(perCode);
      });
      expect(descriptions, hasLength(5));
      expect(descriptions, isNot(contains(null)));
      expect(ProfileLevelingChip.groupDescriptionForCode(l10n, 'baru'), isNull);
    });
  }

  testWidgets('sheet leveling menampilkan deskripsi kelompok', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) =>
            FTheme(data: FTheme.neutral.light.touch, child: child!),
        home: const Center(child: ProfileLevelingChip(leveling: leveling)),
      ),
    );
    await tester.tap(find.byType(ProfileLevelingChip));
    await tester.pumpAndSettle();
    expect(find.text('Baru mulai berkontribusi di SambasKu.'), findsOneWidget);
    expect(find.textContaining('Bolong 1 hari masih aman'), findsOneWidget);
  });
}
