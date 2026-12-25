import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/theme/icon_button_shapes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/back_to_top_button.dart';
import 'package:sambasku_mobile/shared/widgets/interaction_motion.dart';

Widget _host(Widget child, {bool reduced = false}) {
  final theme = foruiPalettes['zinc']!.light.touch;
  return MaterialApp(
    locale: const Locale('id'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    theme: theme.toApproximateMaterialTheme().copyWith(
      iconButtonTheme: IconButtonThemeData(style: baseIconButtonStyle()),
      textButtonTheme: TextButtonThemeData(style: baseTextButtonStyle()),
    ),
    home: FTheme(
      data: theme,
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
}

void main() {
  testWidgets('ikon dan tombol teks merespons tekan tanpa mengubah area tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            IconButton(onPressed: () => taps++, icon: const Icon(Icons.add)),
            TextButton(onPressed: () => taps++, child: const Text('Simpan')),
          ],
        ),
      ),
    );
    for (final button in [find.byType(IconButton), find.byType(TextButton)]) {
      final size = tester.getSize(button);
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 140));
      final press = find.descendant(
        of: button,
        matching: find.byType(PressScale),
      );
      expect(tester.widget<PressScale>(press).pressed, isTrue);
      expect(tester.getSize(button), size);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.widget<PressScale>(press).pressed, isFalse);
    }
    expect(taps, 2);
  });

  testWidgets('scroll membatalkan efek tekan dan tidak membuka kartu', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        ListView(
          children: [
            PressableRow(
              onTap: () => taps++,
              child: const SizedBox(height: 120),
            ),
            const SizedBox(height: 1600),
          ],
        ),
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(PressableRow)),
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(tester.widget<PressScale>(find.byType(PressScale)).pressed, isTrue);
    await gesture.moveBy(const Offset(0, -45));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.widget<PressScale>(find.byType(PressScale)).pressed, isFalse);
    expect(taps, 0);
  });

  testWidgets('ikon hanya memantul saat baru dipilih dan bisa dibatalkan', (
    tester,
  ) async {
    Future<void> select(bool selected, {bool reduced = false}) =>
        tester.pumpWidget(
          _host(
            SelectionPop(selected: selected, child: const Icon(Icons.favorite)),
            reduced: reduced,
          ),
        );
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(SelectionPop),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    await select(true);
    await tester.pump(const Duration(milliseconds: 90));
    expect(scale(), 1);
    await select(false);
    await select(true);
    await tester.pump(const Duration(milliseconds: 90));
    expect(scale(), greaterThan(1));
    await select(false);
    expect(scale(), 1);
    await select(true, reduced: true);
    await tester.pump(const Duration(milliseconds: 90));
    expect(scale(), 1);
  });

  testWidgets(
    'angka baru langsung terbaca, angka lama hilang saat animasi selesai',
    (tester) async {
      Future<void> count(String label, {bool reduced = false}) =>
          tester.pumpWidget(
            _host(
              AnimatedCount(label: label, style: const TextStyle()),
              reduced: reduced,
            ),
          );
      await count('');
      await count('1');
      await tester.pumpAndSettle();
      await count('2');
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.bySemanticsLabel('1'), findsNothing);
      expect(find.bySemanticsLabel('2'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('1'), findsNothing);
      await count('3', reduced: true);
      expect(find.text('2'), findsNothing);
      expect(find.text('3'), findsOneWidget);
      await count('', reduced: true);
      expect(find.text('3'), findsNothing);
    },
  );

  testWidgets(
    'transisi tab mempertahankan isi dan tidak berulang saat rebuild',
    (tester) async {
      final key = GlobalKey();
      Future<void> tab(int index) => tester.pumpWidget(
        _host(
          TabContentTransition(
            index: index,
            child: SizedBox(key: key),
          ),
        ),
      );
      double opacity() => tester
          .widget<FadeTransition>(
            find.descendant(
              of: find.byType(TabContentTransition),
              matching: find.byType(FadeTransition),
            ),
          )
          .opacity
          .value;
      await tab(0);
      final element = key.currentContext;
      expect(opacity(), 1);
      await tab(1);
      expect(opacity(), lessThan(1));
      expect(key.currentContext, same(element));
      await tester.pumpAndSettle();
      await tab(1);
      expect(opacity(), 1);
    },
  );

  testWidgets('kembali ke atas langsung saat animasi dikurangi', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      _host(
        ScrollWithBackToTop(
          controller: scroll,
          child: ListView(
            controller: scroll,
            children: const [SizedBox(height: 1800)],
          ),
        ),
        reduced: true,
      ),
    );
    scroll.jumpTo(600);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.arrowUp));
    expect(scroll.offset, 0);
    await tester.pumpAndSettle();
  });
}
