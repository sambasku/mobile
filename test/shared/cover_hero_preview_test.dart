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
}
