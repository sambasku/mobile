import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/region.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/regions_providers.dart';
import 'package:sambasku_mobile/features/explore/presentation/widgets/region_villages_section.dart';

import '../../helpers/l10n_delegates.dart';

const _kec = Region(
  id: 'kec1',
  slug: 'sambas',
  name: 'Sambas',
  type: RegionType.kecamatan,
);

Region _desa(String name, String code, {String parent = 'kec1'}) => Region(
  id: 'id/$code',
  slug: name.toLowerCase(),
  name: name,
  type: RegionType.desa,
  parentId: parent,
  code: code,
);

void main() {
  Future<GoRouter> pump(WidgetTester tester, List<Region> regions) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const Scaffold(body: RegionVillagesSection(region: _kec)),
        ),
        GoRoute(
          path: '/explore/desa/:slug',
          builder: (_, state) =>
              Scaffold(body: Text('detail ${state.pathParameters['slug']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [regionsProvider.overrideWith((ref) async => regions)],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('desa kecamatan ini saja, urut A-Z', (tester) async {
    await pump(tester, [
      _kec,
      _desa('Tebas Kuala', '6101010002'),
      _desa('Antibar', '6101010001'),
      _desa('Desa Lain', '6101020001', parent: 'kec2'),
    ]);

    expect(find.text('Desa Lain'), findsNothing);
    final antibar = tester.getTopLeft(find.text('Antibar')).dy;
    final tebas = tester.getTopLeft(find.text('Tebas Kuala')).dy;
    expect(antibar, lessThan(tebas));
  });

  testWidgets('tap baris: push detail desa dengan kode BPS', (tester) async {
    await pump(tester, [_kec, _desa('Antibar', '6101010001')]);

    await tester.tap(find.text('Antibar'));
    await tester.pumpAndSettle();

    expect(find.text('detail 6101010001'), findsOneWidget);
  });

  testWidgets('kecamatan tanpa desa: empty state', (tester) async {
    await pump(tester, [_kec]);

    expect(
      find.text('Belum ada data desa untuk kecamatan ini.'),
      findsOneWidget,
    );
  });
}
