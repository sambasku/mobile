import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/vote_voter_list_tile.dart';
import 'package:sambasku_mobile/shared/widgets/user_avatar.dart';

void main() {
  Future<void> pumpTiles(WidgetTester tester) async {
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
            body: FTileGroup(
              children: [
                VoteVoterListTile(
                  displayLabel: 'Tanpa foto',
                  subtitle: 'Sudah pas',
                  userId: 'u1',
                ),
                VoteVoterListTile(
                  displayLabel: 'Ada foto',
                  subtitle: 'Sudah pas',
                  userId: 'u2',
                  imageUrl: 'https://example.com/a.jpg',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('avatar prefix sama diameter foto dan placeholder', (tester) async {
    await pumpTiles(tester);

    expect(find.byType(UserAvatar), findsNWidgets(2));
    final boxes = tester
        .widgetList<SizedBox>(
          find.descendant(
            of: find.byType(UserAvatar),
            matching: find.byWidgetPredicate(
              (w) => w is SizedBox && w.width == kVoteVoterListAvatarSize,
            ),
          ),
        )
        .toList();
    expect(boxes.length, 2);
    for (final box in boxes) {
      expect(box.height, kVoteVoterListAvatarSize);
    }
  });
}