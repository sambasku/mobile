import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/image_preview.dart';
import 'package:sambasku_mobile/shared/widgets/cover_hero.dart';

import '../helpers/l10n_delegates.dart';

void main() {
  testWidgets('#601 tap CoverHero buka preview aset', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            home: const FScaffold(
              child: CoverHero(
                asset: 'assets/images/place/hero.webp',
                title: 'Wisata',
                subtitle: 'Daftar tempat',
                semanticLabel: 'Sampul wisata',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(CoverHero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ImagePreview), findsOneWidget);
  });

  testWidgets('#601 CoverHero gelap tetap preview', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: FTheme(
          data: foruiPalettes['zinc']!.dark.touch,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            home: const FScaffold(
              child: CoverHero(
                asset: 'assets/images/place/hero.webp',
                title: 'Wisata',
                subtitle: 'Daftar tempat',
                semanticLabel: 'Sampul wisata',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(CoverHero.mediaHeightOf(390, 16 / 10), greaterThan(0));
    await tester.tap(find.text('Wisata'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ImagePreview), findsOneWidget);
  });

  testWidgets('kaca CoverHero memblur salinan cover, bukan isi layar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            home: const FScaffold(
              child: Align(
                alignment: Alignment.topCenter,
                child: CoverHero(
                  asset: 'assets/images/place/hero.webp',
                  title: 'Wisata',
                  subtitle: 'Daftar tempat',
                  semanticLabel: 'Sampul wisata',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // BackdropFilter ikut memblur halaman/peta di bawahnya saat swipe back.
    expect(find.byType(BackdropFilter), findsNothing);
    final blurred = find.descendant(
      of: find.byType(ImageFiltered),
      matching: find.byType(Image),
    );
    final cover = find.byWidgetPredicate(
      (w) => w is Image && w.semanticLabel == 'Sampul wisata',
    );
    // Salinan harus jatuh tepat di atas gambar asli.
    expect(tester.getRect(blurred), tester.getRect(cover));
  });

  testWidgets('kaca tanpa salinan cover (peta) tidak memblur', (tester) async {
    await tester.pumpWidget(
      FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: const MaterialApp(home: CoverGlassBand(child: Text('Peta'))),
      ),
    );
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.text('Peta'), findsOneWidget);
  });
}
