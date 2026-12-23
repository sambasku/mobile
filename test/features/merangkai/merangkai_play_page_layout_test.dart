import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/merangkai/domain/merangkai_models.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/pages/merangkai_play_page.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/providers/merangkai_session_provider.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/widgets/merangkai_hex_board.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';

import '../../helpers/l10n_delegates.dart';

class _StubSession extends MerangkaiSessionNotifier {
  _StubSession(this.lemmas) : super(MerangkaiPlayMode.free);

  final List<String> lemmas;

  @override
  MerangkaiSessionState build() => MerangkaiSessionState(
    mode: MerangkaiPlayMode.free,
    session: MerangkaiSession(
      sessionId: 's1',
      mode: MerangkaiPlayMode.free,
      grid: List.filled(36, 'A'),
      foundCount: lemmas.length,
      status: 'in_progress',
      found: [
        for (final l in lemmas)
          MerangkaiFoundWord(normalized: l, wordId: l, lemma: l),
      ],
    ),
  );
}

void main() {
  final l10n = AppLocalizationsId();

  Future<void> pump(
    WidgetTester tester, {
    required List<String> lemmas,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          merangkaiSessionProvider(
            MerangkaiPlayMode.free,
          ).overrideWith(() => _StubSession(lemmas)),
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
          home: const MerangkaiPlayPage(mode: MerangkaiPlayMode.free),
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
}
