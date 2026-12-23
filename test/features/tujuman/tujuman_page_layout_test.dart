import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/haptics/game_sfx.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/tujuman/data/tujuman_streak_prefs.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/pages/tujuman_page.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/providers/tujuman_session_provider.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';

import '../../helpers/l10n_delegates.dart';

class _PracticeStubSession extends TujumanSessionNotifier {
  _PracticeStubSession() : super(TujumanMode.practice);

  @override
  TujumanSessionState build() {
    return TujumanSessionState(
      mode: TujumanMode.practice,
      puzzle: TujumanPuzzle(
        mode: TujumanMode.practice,
        puzzleId: 'practice-test',
        letterCount: 4,
        clue: 'Makanan',
        clueKind: 'translation',
        play: const TujumanPlay(
          status: TujumanPlayStatus.inProgress,
          remaining: 6,
          guesses: [],
        ),
      ),
    );
  }

  @override
  Future<TujumanGuessResult?> submitGuess(String rawGuess) async {
    const tiles = [
      TujumanTileState.correct,
      TujumanTileState.correct,
      TujumanTileState.correct,
      TujumanTileState.correct,
    ];
    final puzzle = state.puzzle!;
    state = state.copyWith(
      puzzle: puzzle.copyWith(
        play: puzzle.play.copyWith(
          status: TujumanPlayStatus.won,
          guesses: [TujumanGuess(guess: rawGuess, tiles: tiles)],
          solution: rawGuess,
        ),
      ),
    );
    return const TujumanGuessResult(
      status: 'ok',
      remaining: 6,
      playStatus: TujumanPlayStatus.won,
      tiles: tiles,
    );
  }
}

class _EmptySession extends TujumanSessionNotifier {
  _EmptySession(super.mode, {this.errorCode});

  final String? errorCode;
  int reloads = 0;

  @override
  TujumanSessionState build() =>
      TujumanSessionState(mode: mode, errorCode: errorCode);

  @override
  Future<void> reload() async => reloads++;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameSfx.debugOnPlay = (_) {};
    addTearDown(() => GameSfx.debugOnPlay = null);
  });

  testWidgets('latihan: cari + cara main di header, pad hanya kirim tebakan', (
    tester,
  ) async {
    final l10n = AppLocalizationsId();
    await TujumanHowToPrefs.markSeen();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tujumanSessionProvider(TujumanMode.practice).overrideWith(
            _PracticeStubSession.new,
          ),
        ],
        child: MaterialApp(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: const TujumanPage(mode: TujumanMode.practice),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byIcon(FLucideIcons.search), findsOneWidget);
    expect(find.byIcon(FLucideIcons.circleHelp), findsOneWidget);
    expect(find.text(l10n.tujumanSubmitCta), findsOneWidget);
    expect(find.text(l10n.tujumanHowToCta), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menang: hasil baru muncul setelah semua ubin terbuka', (
    tester,
  ) async {
    final l10n = AppLocalizationsId();
    await TujumanHowToPrefs.markSeen();

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tujumanSessionProvider(TujumanMode.practice).overrideWith(
            _PracticeStubSession.new,
          ),
        ],
        child: MaterialApp(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: const TujumanPage(mode: TujumanMode.practice),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    for (final ch in 'BUKU'.split('')) {
      await tester.tap(find.text(ch).last, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.tap(find.text(l10n.tujumanSubmitCta));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(l10n.tujumanWinTitlePractice), findsNothing);

    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(l10n.tujumanWinTitlePractice), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (mode, errorCode, message) in [
    (
      TujumanMode.daily,
      'NETWORK_ERROR',
      AppLocalizationsId().tujumanErrorConnection,
    ),
    (TujumanMode.daily, null, AppLocalizationsId().tujumanEmptyToday),
    (TujumanMode.practice, null, AppLocalizationsId().tujumanEmptyPractice),
  ]) {
    testWidgets('puzzle kosong ${mode.name} ($errorCode): pesan dan coba lagi', (
      tester,
    ) async {
      final session = _EmptySession(mode, errorCode: errorCode);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tujumanSessionProvider(mode).overrideWith(() => session),
          ],
          child: MaterialApp(
            locale: appTestLocale,
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            builder: (context, child) => FTheme(
              data: foruiPalettes[defaultPalette]!.light.touch,
              child: child!,
            ),
            home: TujumanPage(mode: mode),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(message), findsOneWidget);
      await tester.tap(find.text(AppLocalizationsId().commonRetry));
      await tester.pump(const Duration(milliseconds: 200));
      expect(session.reloads, 1);
    });
  }

  testWidgets('layar kecil: tombol suara muat di header dan bisa dimatikan', (
    tester,
  ) async {
    await TujumanHowToPrefs.markSeen();
    addTearDown(() => GameSfx.setSoundOn(true));
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tujumanSessionProvider(
            TujumanMode.practice,
          ).overrideWith(_PracticeStubSession.new),
        ],
        child: MaterialApp(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: const TujumanPage(mode: TujumanMode.practice),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(FLucideIcons.volume2));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(FLucideIcons.volumeX), findsOneWidget);
    expect(GameSfx.soundOn.value, isFalse);
  });
}
