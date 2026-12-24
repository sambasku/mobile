import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/image_preview.dart';

import '../../helpers/l10n_delegates.dart';

void main() {
  test('previewableMediaSrc pilih url lalu aset', () {
    expect(
      previewableMediaSrc(url: ' https://a ', asset: 'assets/x.webp'),
      'https://a',
    );
    expect(
      previewableMediaSrc(url: '  ', asset: ' assets/x.webp '),
      'assets/x.webp',
    );
    expect(previewableMediaSrc(url: null, asset: null), isNull);
    expect(isLocalAssetImagePath('assets/images/place/hero.webp'), isTrue);
    expect(isLocalAssetImagePath('https://example.com/a.jpg'), isFalse);
  });

  testWidgets('#601 showImagePreview terima path aset lokal', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            home: Builder(
              builder: (context) => FScaffold(
                child: FButton(
                  onPress: () => showImagePreview(
                    context,
                    urls: const ['assets/images/place/hero.webp'],
                  ),
                  child: const Text('buka'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(ImagePreview), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName ==
                'assets/images/place/hero.webp',
      ),
      findsWidgets,
    );
  });
}
