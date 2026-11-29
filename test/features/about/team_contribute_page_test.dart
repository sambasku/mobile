import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/features/about/presentation/pages/team_contribute_page.dart';
import 'package:sambasku_mobile/flavors.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Widget _wrap(Widget child) => MaterialApp(
  theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
  localizationsDelegates: [
    ...AppLocalizations.localizationsDelegates,
    ...FLocalizations.localizationsDelegates,
  ],
  supportedLocales: const [Locale('id')],
  locale: const Locale('id'),
  home: FTheme(data: foruiPalettes['zinc']!.light.touch, child: child),
);

void main() {
  setUpAll(() => F.appFlavor = Flavor.production);

  testWidgets('halaman sektor: CTA email di atas + alamat', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const TeamContributePage()));
    await tester.pump();

    expect(find.text('Siapa yang bisa terlibat'), findsWidgets);
    expect(find.text('Penggiat budaya'), findsOneWidget);
    expect(find.text('Bahasa'), findsOneWidget);
    expect(find.text('Programmer'), findsOneWidget);
    expect(find.text('Data analis'), findsOneWidget);
    expect(find.text('Designer'), findsOneWidget);
    expect(find.text('Penulis & editorial'), findsOneWidget);
    expect(find.text('Foto, audio & dokumentasi'), findsOneWidget);
    expect(find.text('Komunitas & relawan'), findsOneWidget);
    expect(find.text('Pemetaan & tempat'), findsOneWidget);

    expect(find.text('Tertarik untuk ikut berkontribusi?'), findsOneWidget);
    expect(
      find.textContaining('Ceritakan sedikit tentang dirimu'),
      findsOneWidget,
    );
    expect(find.text('mail@sambasku.com'), findsOneWidget);
    expect(find.text('Kirim email'), findsOneWidget);

    double y(String t) => tester.getTopLeft(find.text(t).first).dy;
    expect(
      y('Tertarik untuk ikut berkontribusi?'),
      lessThan(y('Penggiat budaya')),
    );
    expect(
      y('Tertarik untuk ikut berkontribusi?'),
      lessThan(y('Pemetaan & tempat')),
    );
  });
}
