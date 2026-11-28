import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/vote/domain/entities/vote_target.dart';
import 'package:sambasku_mobile/features/vote/presentation/widgets/vote_buttons.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  const target = VoteTarget(type: 'meaning', id: '01MEANING00000000000000001');

  Future<int> pump(
    WidgetTester tester, {
    required int upvotes,
    required int downvotes,
    VoteTarget? voteTarget,
    bool upvoteOnly = false,
  }) async {
    var votes = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: Scaffold(
            body: SizedBox(
              width: 320,
              child: VoteButtons(
                upvotes: upvotes,
                downvotes: downvotes,
                myVote: null,
                upvoteOnly: upvoteOnly,
                target: voteTarget,
                onVote: (value) async {
                  votes += 1;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return votes;
  }

  testWidgets('lihat di kanan panah atas, tap panah tetap menilai', (tester) async {
    var votes = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: Scaffold(
            body: SizedBox(
              width: 320,
              child: VoteButtons(
                upvotes: 2,
                downvotes: 1,
                myVote: null,
                target: target,
                onVote: (_) async {
                  votes += 1;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final up = tester.getCenter(find.byIcon(FLucideIcons.arrowBigUp));
    final lihat = tester.getCenter(find.text('Lihat'));
    expect(lihat.dx, greaterThan(up.dx));

    await tester.tap(find.byIcon(FLucideIcons.arrowBigDown));
    await tester.pump();
    expect(votes, 1);

    expect(find.byIcon(FLucideIcons.chevronRight), findsOneWidget);
  });

  testWidgets('count 0 menyembunyikan lihat', (tester) async {
    await pump(tester, upvotes: 0, downvotes: 0, voteTarget: target);
    expect(find.text('Lihat'), findsNothing);
  });

  testWidgets('tanpa target tidak ada lihat walau ada count', (tester) async {
    await pump(tester, upvotes: 3, downvotes: 1);
    expect(find.text('Lihat'), findsNothing);
  });
}
