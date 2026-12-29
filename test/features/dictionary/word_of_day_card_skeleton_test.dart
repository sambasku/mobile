import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sambasku_mobile/core/services/analytics_service.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/card_images.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_detail.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_of_day.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/providers/card_images_providers.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/providers/word_of_day_providers.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/widgets/word_of_day_card.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/profile/profile_covers.dart';
import 'package:sambasku_mobile/shared/profile/profile_covers_provider.dart';

const _wotdCover = 'assets/images/wotd_cover.webp';

Finder get _wotdCoverFinder => find.byWidgetPredicate((widget) {
  if (widget is Image) {
    final image = widget.image;
    return image is AssetImage && image.assetName == _wotdCover;
  }
  if (widget is DecoratedBox) {
    final decoration = widget.decoration;
    if (decoration is BoxDecoration) {
      final image = decoration.image?.image;
      return image is AssetImage && image.assetName == _wotdCover;
    }
  }
  return false;
});

WordOfDay _wotd({
  String date = '2026-10-02',
  String? definition = 'cicada',
  List<WordTranslation> translations = const [],
}) {
  return WordOfDay(
    word: WordDetail(
      id: 'w1',
      lemma: 'lading',
      languageId: 'mly-smb',
      wordType: 'lemma',
      status: 'published',
      isVerified: true,
      isCorrected: false,
      meanings: [
        WordMeaning(
          id: 'm1',
          definition: definition,
          orderIndex: 0,
          translations: translations,
        ),
      ],
    ),
    date: date,
    isNewThisWeek: false,
  );
}

void main() {
  setUp(() {
    AnalyticsService.debugReset();
    PackageInfo.setMockInitialValues(
      appName: 'SambasKu',
      packageName: 'com.sambasku.app',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
  });
  tearDown(AnalyticsService.debugReset);

  Future<void> pumpCard(
    WidgetTester tester, {
    required dynamic wotd,
    ProfileCovers? covers,
    CardImagesConfig? images,
    bool disableAnimations = false,
    bool dark = false,
    GoRouter? router,
  }) async {
    final palette = foruiPalettes['zinc']!;
    final theme = dark ? palette.dark.touch : palette.light.touch;
    final home = FTheme(
      data: theme,
      child: const Scaffold(body: WordOfDayCard()),
    );
    final delegates = <LocalizationsDelegate<dynamic>>[
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ];
    Widget mediaBuilder(BuildContext context, Widget? child) {
      final content = child ?? const SizedBox.shrink();
      if (!disableAnimations) return content;
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: content,
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          wotd,
          profileCoversProvider.overrideWith((ref) async => covers),
          cardImagesProvider.overrideWith((ref) async => images),
        ],
        child: router == null
            ? MaterialApp(
                theme: dark ? ThemeData.dark() : ThemeData.light(),
                localizationsDelegates: delegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('id'),
                builder: disableAnimations ? mediaBuilder : null,
                home: home,
              )
            : MaterialApp.router(
                theme: dark ? ThemeData.dark() : ThemeData.light(),
                localizationsDelegates: delegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: const Locale('id'),
                builder: (context, child) {
                  return mediaBuilder(
                    context,
                    FTheme(data: theme, child: child!),
                  );
                },
                routerConfig: router,
              ),
      ),
    );
    await tester.pump();
  }

  testWidgets('loading WOTD: skeleton tanpa cover fallback', (tester) async {
    await pumpCard(
      tester,
      wotd: wordOfDayProvider.overrideWith(
        (ref) => Completer<WordOfDay?>().future,
      ),
    );

    expect(find.byWidgetPredicate((w) => w is Skeletonizer), findsOneWidget);
    expect(_wotdCoverFinder, findsNothing);
  });

  testWidgets('loading WOTD dark: skeleton tanpa cover fallback', (
    tester,
  ) async {
    await pumpCard(
      tester,
      dark: true,
      wotd: wordOfDayProvider.overrideWith(
        (ref) => Completer<WordOfDay?>().future,
      ),
    );

    expect(find.byWidgetPredicate((w) => w is Skeletonizer), findsOneWidget);
    expect(_wotdCoverFinder, findsNothing);
  });

  testWidgets('loading WOTD tanpa animasi: skeleton tampil', (tester) async {
    await pumpCard(
      tester,
      disableAnimations: true,
      wotd: wordOfDayProvider.overrideWith(
        (ref) => Completer<WordOfDay?>().future,
      ),
    );

    expect(find.byType(AnimatedSwitcher), findsNothing);
    expect(find.byWidgetPredicate((w) => w is Skeletonizer), findsOneWidget);
    expect(_wotdCoverFinder, findsNothing);
  });

  testWidgets('error WOTD: kartu hilang', (tester) async {
    await pumpCard(
      tester,
      wotd: wordOfDayProvider.overrideWith((ref) async {
        throw Exception('wotd');
      }),
    );
    await tester.pump();

    expect(find.byType(WordOfDayCard), findsOneWidget);
    expect(find.byWidgetPredicate((w) => w is Skeletonizer), findsNothing);
    expect(find.text('lading'), findsNothing);
  });

  testWidgets('WOTD null: kartu hilang', (tester) async {
    await pumpCard(
      tester,
      wotd: wordOfDayProvider.overrideWith((ref) async => null),
    );
    await tester.pump();

    expect(find.text('lading'), findsNothing);
    expect(_wotdCoverFinder, findsNothing);
  });

  testWidgets('WOTD siap: fallback cover, terjemahan, definisi, tanggal', (
    tester,
  ) async {
    await pumpCard(
      tester,
      wotd: wordOfDayProvider.overrideWith(
        (ref) async => _wotd(
          translations: const [
            WordTranslation(text: 'belalang', type: 'direct'),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.text('lading'), findsOneWidget);
    expect(find.text('belalang'), findsOneWidget);
    expect(find.text('cicada'), findsOneWidget);
    expect(find.text('2 Okt 2026'), findsOneWidget);
    expect(_wotdCoverFinder, findsOneWidget);
    expect(find.text('v1.2.3'), findsOneWidget);
  });

  testWidgets('WOTD siap dark: kartu tampil', (tester) async {
    await pumpCard(
      tester,
      dark: true,
      wotd: wordOfDayProvider.overrideWith((ref) async => _wotd()),
    );
    await tester.pump();

    expect(find.text('lading'), findsOneWidget);
    expect(_wotdCoverFinder, findsOneWidget);
  });

  testWidgets('WOTD tanpa terjemahan dan definisi: fallback strip', (
    tester,
  ) async {
    await pumpCard(
      tester,
      wotd: wordOfDayProvider.overrideWith(
        (ref) async => _wotd(definition: '', translations: const []),
      ),
    );
    await tester.pump();

    expect(find.text('lading'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.text('belalang'), findsNothing);
  });

  testWidgets('WOTD tanggal kosong: chip tanggal hilang', (tester) async {
    await pumpCard(
      tester,
      wotd: wordOfDayProvider.overrideWith((ref) async => _wotd(date: '')),
    );
    await tester.pump();

    expect(find.text('lading'), findsOneWidget);
    expect(find.text('2 Okt 2026'), findsNothing);
  });

  testWidgets('WOTD cover jaringan: Image.network, error jatuh ke fallback', (
    tester,
  ) async {
    await pumpCard(
      tester,
      covers: const ProfileCovers(wotdUrl: 'https://example.invalid/wotd.webp'),
      images: const CardImagesConfig(
        cards: {
          'wotd': CardImageEntry(
            imageUrl: 'https://example.invalid/wotd.webp',
            alignmentValue: Alignment.topCenter,
          ),
        },
      ),
      wotd: wordOfDayProvider.overrideWith((ref) async => _wotd()),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(Image), findsWidgets);
    expect(_wotdCoverFinder, findsOneWidget);
  });

  testWidgets('tap WOTD: buka detail kata', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: WordOfDayCard()),
        ),
        GoRoute(
          path: '/words/:id',
          builder: (_, state) => Text('detail ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await pumpCard(
      tester,
      router: router,
      wotd: wordOfDayProvider.overrideWith((ref) async => _wotd()),
    );
    await tester.pump();

    await tester.tap(find.text('lading'));
    await tester.pumpAndSettle();

    expect(find.text('detail w1'), findsOneWidget);
  });
}
