import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/haptics/game_sfx.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/merangkai/domain/merangkai_models.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/pages/merangkai_play_page.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/providers/merangkai_session_provider.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/widgets/merangkai_hex_board.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_delegates.dart';

class _FailedSession extends MerangkaiSessionNotifier {
  _FailedSession() : super(MerangkaiPlayMode.free);

  int retries = 0;

  @override
  MerangkaiSessionState build() => const MerangkaiSessionState(
    mode: MerangkaiPlayMode.free,
    apiErrorCode: 'MERANGKAI_REQUEST_FAILED',
  );

  @override
  Future<void> retryStart() async => retries++;
}

class _StubSession extends MerangkaiSessionNotifier {
  _StubSession(this.lemmas, {this.status = 'in_progress'})
    : super(
        status == 'in_progress'
            ? MerangkaiPlayMode.free
            : MerangkaiPlayMode.challenge,
      );

  final List<String> lemmas;
  final String status;

  @override
  MerangkaiSessionState build() => MerangkaiSessionState(
    mode: mode,
    session: MerangkaiSession(
      sessionId: 's1',
      mode: mode,
      grid: List.filled(36, 'A'),
      foundCount: lemmas.length,
      status: status,
      target: 5,
      secondsRemaining: 23,
      found: [
        for (final l in lemmas)
          MerangkaiFoundWord(normalized: l, wordId: l, lemma: l),
      ],
    ),
  );
}

void main() {
  final l10n = AppLocalizationsId();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameSfx.debugOnPlay = (_) {};
    addTearDown(() => GameSfx.debugOnPlay = null);
  });

  Future<void> pump(
    WidgetTester tester, {
    required List<String> lemmas,
    Size size = const Size(390, 844),
    double textScale = 1,
    MerangkaiSessionNotifier? notifier,
  }) async {
    final session = notifier ?? _StubSession(lemmas);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          merangkaiSessionProvider(
            session.mode,
          ).overrideWith(() => session),
        ],
        child: MaterialApp(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: FTheme(
              data: foruiPalettes[defaultPalette]!.dark.touch,
              child: child!,
            ),
          ),
          home: MerangkaiPlayPage(mode: session.mode),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('blok petunjuk di tengah ruang antara header dan papan', (
    tester,
  ) async {
    await pump(tester, lemmas: ['nubbe', 'galok', 'kuis']);

    final top = tester.getRect(find.text(l10n.merangkaiProgressFree(3)));
    final title = tester.getRect(find.text(l10n.merangkaiPreviewEmpty));
    final chips = tester.getRect(find.text('galok'));
    final header = tester.getRect(
      find.byWidgetPredicate((w) => w is FHeader),
    );
    final board = tester.getRect(find.byType(MerangkaiHexBoard));

    expect(title.center.dx, closeTo(195, 1));
    expect(chips.center.dx, closeTo(195, 30));
    final gapAbove = top.top - header.bottom;
    final gapBelow = board.top - chips.bottom;
    expect(gapAbove, greaterThan(40));
    expect((gapAbove - gapBelow).abs(), lessThan(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('layar kecil, teks besar, banyak kata: tidak overflow', (
    tester,
  ) async {
    await pump(
      tester,
      lemmas: [for (var i = 0; i < 30; i++) 'kata$i'],
      size: const Size(320, 568),
      textScale: 1.6,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape tidak overflow', (tester) async {
    await pump(tester, lemmas: ['nubbe'], size: const Size(844, 390));
    expect(tester.takeException(), isNull);
  });

  for (final (status, size, scale) in [
    ('won', const Size(390, 844), 1.0),
    ('lost', const Size(390, 844), 1.0),
    ('won', const Size(320, 568), 1.6),
    ('lost', const Size(844, 390), 1.0),
  ]) {
    testWidgets('hasil tantangan $status di ${size.width}x${size.height}', (
      tester,
    ) async {
      await pump(
        tester,
        lemmas: ['nubbe', 'galok'],
        size: size,
        textScale: scale,
        notifier: _StubSession(['nubbe', 'galok'], status: status),
      );
      await tester.pump(const Duration(seconds: 2));

      final won = status == 'won';
      expect(
        find.text(won ? l10n.merangkaiWinTitle : l10n.merangkaiLoseTitle),
        findsOneWidget,
      );
      expect(
        find.text(
          won
              ? l10n.merangkaiWinSubtitle(2, 23)
              : l10n.merangkaiLoseSubtitle(2, 5),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.merangkaiPreviewHint), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('gagal membuka sesi: pesan koneksi dan tombol coba lagi', (
    tester,
  ) async {
    final failed = _FailedSession();
    await pump(tester, lemmas: const [], notifier: failed);

    expect(find.text(l10n.merangkaiErrorConnection), findsOneWidget);
    await tester.tap(find.text(l10n.commonRetry));
    await tester.pump(const Duration(milliseconds: 200));
    expect(failed.retries, 1);
  });
}
