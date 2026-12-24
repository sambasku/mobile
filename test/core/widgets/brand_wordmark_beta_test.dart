import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/beta_badge.dart';
import 'package:sambasku_mobile/core/widgets/brand_logo.dart';
import 'package:sambasku_mobile/flavors.dart';

void main() {
  Future<void> pumpWordmark(WidgetTester tester, Flavor flavor) {
    F.appFlavor = flavor;
    return tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Center(child: BrandWordmark()),
        ),
      ),
    );
  }

  testWidgets(
    'produksi: BETA tampil di iOS, tidak di Android',
    (tester) async {
      await pumpWordmark(tester, Flavor.production);
      expect(
        find.byType(BetaBadge),
        defaultTargetPlatform == TargetPlatform.iOS
            ? findsOneWidget
            : findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('staging: BETA tetap tampil di Android', (tester) async {
    await pumpWordmark(tester, Flavor.staging);
    expect(find.byType(BetaBadge), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
