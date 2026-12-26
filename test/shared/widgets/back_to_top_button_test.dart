import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/widgets/back_to_top_button.dart';

import '../../helpers/l10n_delegates.dart';

Widget _app({required Widget home, bool disableAnimations = false}) =>
    MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: child ?? const SizedBox(),
        ),
      ),
      home: home,
    );

void main() {
  testWidgets('tombol emas circle muncul setelah scroll, tap kembali ke atas', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _app(
        home: Scaffold(
          body: ScrollWithBackToTop(
            controller: scroll,
            threshold: 80,
            child: ListView.builder(
              controller: scroll,
              itemCount: 40,
              itemBuilder: (_, i) =>
                  SizedBox(height: 48, child: Text('item $i')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final hidden = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(hidden.opacity, 0);

    scroll.jumpTo(200);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final shown = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(shown.opacity, 1);

    final button = tester.widget<IconButton>(find.byType(IconButton));
    expect(button.style?.backgroundColor?.resolve({}), const Color(0xFFF59E0B));
    expect(button.style?.foregroundColor?.resolve({}), const Color(0xFF18181B));
    expect(button.style?.shape?.resolve({}), const CircleBorder());
    final icon = tester.widget<Icon>(find.byIcon(FLucideIcons.arrowUp));
    expect(icon.size, 20);

    await tester.tap(find.byTooltip('Kembali ke atas'));
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
  });

  testWidgets('reduce motion: tap langsung jump ke atas', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _app(
        disableAnimations: true,
        home: Scaffold(
          body: ScrollWithBackToTop(
            controller: scroll,
            threshold: 80,
            child: ListView.builder(
              controller: scroll,
              itemCount: 40,
              itemBuilder: (_, i) =>
                  SizedBox(height: 48, child: Text('item $i')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    scroll.jumpTo(200);
    await tester.pump();
    await tester.tap(find.byTooltip('Kembali ke atas'));
    await tester.pump();
    expect(scroll.offset, 0);
  });

  testWidgets('tap tanpa klien scroll tidak melempar', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _app(
        home: Scaffold(
          body: Stack(
            children: [BackToTopButton(controller: scroll, threshold: 0)],
          ),
        ),
      ),
    );
    await tester.pump();
    tester.widget<IconButton>(find.byType(IconButton)).onPressed!();
    await tester.pump();
  });
}
