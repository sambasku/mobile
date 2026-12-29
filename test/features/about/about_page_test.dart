import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/widgets/brand_logo.dart';
import 'package:sambasku_mobile/features/about/presentation/pages/about_page.dart';
import 'package:sambasku_mobile/flavors.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Widget _wrap(Widget child) => ProviderScope(
  child: MaterialApp(
    theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    supportedLocales: const [Locale('id')],
    locale: const Locale('id'),
    home: FTheme(data: foruiPalettes['zinc']!.light.touch, child: child),
  ),
);

void main() {
  setUpAll(() => F.appFlavor = Flavor.production);

  testWidgets('blok ringkas: Apa itu + GitHub (Sponsor di halaman lain)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const AboutPage()));
    await tester.pump();
    await tester.pump();

    expect(find.text('Pengembang'), findsNothing);
    expect(find.text('Ibnul Mutaki'), findsNothing);
    expect(find.text('Tentang'), findsWidgets);
    expect(
      find.text('Platform digital bahasa dan budaya Sambas'),
      findsOneWidget,
    );
    expect(find.text('Apa itu SambasKu?'), findsOneWidget);
    expect(
      find.textContaining('belajar bahasa dan budaya Sambas'),
      findsOneWidget,
    );
    expect(find.text('Sponsor & Tim Kami'), findsNothing);
    expect(find.text('Kode Sumber & Organisasi'), findsOneWidget);
    expect(find.text('Buka di GitHub'), findsOneWidget);
    expect(find.text('Pustaka sumber terbuka'), findsOneWidget);
    expect(find.text('Lihat daftar pustaka'), findsOneWidget);

    final clip = tester.getSize(
      find.descendant(
        of: find.byType(BrandMark),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(clip.width, kBrandMarkHeroInnerSize);
    expect(clip.height, kBrandMarkHeroInnerSize);

    expect(find.text('Cari kosakata'), findsNothing);
    expect(find.text('Bagikan kartu'), findsNothing);
    expect(find.text('Organisasi di GitHub'), findsNothing);

    expect(find.text('Sponsor & Mitra'), findsNothing);
    expect(find.text('Pengusul'), findsNothing);

    double y(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(y('Apa itu SambasKu?'), lessThan(y('Kode Sumber & Organisasi')));
    expect(
      y('Kode Sumber & Organisasi'),
      lessThan(y('Pustaka sumber terbuka')),
    );
  });

  testWidgets('halaman Tim Kami: entry kontribusi + CTA verifikator', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_wrap(const SponsorshipTeamPage(showTeam: true)));
    await tester.pumpAndSettle();

    expect(find.text('Tim Kami'), findsWidgets);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Tim'), findsOneWidget);
    expect(find.text('Verifikator'), findsOneWidget);
    expect(find.text('Warga'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('Anggota yang merawat SambasKu'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Anggota yang merawat SambasKu'),
      findsOneWidget,
    );
    expect(find.text('Tertarik untuk ikut berkontribusi?'), findsOneWidget);
    expect(
      find.textContaining('Ceritakan sedikit tentang dirimu'),
      findsOneWidget,
    );
    expect(find.text('Lihat peluang'), findsOneWidget);
    expect(find.text('Kirim email'), findsNothing);

    await tester.tap(find.text('Verifikator'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Memberi persetujuan pada usulan warga'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Memberi persetujuan pada usulan warga'),
      findsOneWidget,
    );
    expect(find.text('Mau jadi verifikator?'), findsOneWidget);
    expect(
      find.textContaining('Bantu beri persetujuan pada usulan warga'),
      findsOneWidget,
    );
    expect(find.text('Ajukan diri'), findsOneWidget);
    expect(find.text('Kirim email'), findsNothing);

    await tester.tap(find.text('Warga'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Mengusulkan kata, perbaikan, dan rekaman'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Mengusulkan kata, perbaikan, dan rekaman'),
      findsOneWidget,
    );
    expect(find.text('Ajukan diri'), findsNothing);
    expect(find.text('Tertarik untuk ikut berkontribusi?'), findsNothing);
  });
}
