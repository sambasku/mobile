import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/entity_comments/comments_sheet_scroll.dart';
import 'package:sambasku_mobile/shared/entity_comments/entity_comments_section.dart';

import '../../helpers/l10n_delegates.dart';

void main() {
  testWidgets('swipe turun di isi list menutup showCommentsSheet', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: appTestSupportedLocales,
        locale: appTestLocale,
        builder: (context, child) => FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FButton(
                onPress: () => showCommentsSheet(
                  context,
                  builder: (ctx, scrollController) {
                    final bg = ctx.theme.colors.background;
                    return Column(
                      children: [
                        Expanded(
                          child: CustomScrollView(
                            controller: scrollController,
                            physics: commentsSheetScrollPhysics,
                            slivers: [
                              SliverPersistentHeader(
                                pinned: true,
                                delegate: CommentsSheetPinnedHeaderDelegate(
                                  title: 'Komentar (1)',
                                  backgroundColor: bg,
                                ),
                              ),
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('isi thread komentar'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.tap(find.text('Buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('isi thread komentar'), findsOneWidget);

    await tester.fling(
      find.text('isi thread komentar'),
      const Offset(0, 600),
      2500,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.text('isi thread komentar'), findsNothing);
  });
}