import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n_delegates.dart';

import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/cuisine.dart';
import 'package:sambasku_mobile/features/explore/explore_router.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/cuisine_list_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/cuisine_providers.dart';
import 'package:sambasku_mobile/features/usaha/usaha_router.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

Cuisine _cuisine(String name) => Cuisine(
  id: name,
  slug: name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  description: 'Deskripsi $name',
  images: const [],
  ingredients: '- Beras',
  region: 'Kota Sambas',
  tags: const [],
  servingSuggestion: null,
  sources: const [],
);

final _items = [_cuisine('Bubur Pedas'), _cuisine('Terubuk Asap')];

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [cuisineProvider.overrideWith((ref) async => _items)],
      child: MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        locale: appTestLocale,
        supportedLocales: appTestSupportedLocales,
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const FToaster(child: CuisineListPage()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('grid kuliner tampil 3 kolom lalu filter via search', (
    tester,
  ) async {
    await _pump(tester);

    // Konten pakai SliverGrid di CustomScrollView (GridView hanya skeleton).
    expect(find.byType(SliverGrid), findsOneWidget);
    final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      3,
    );
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(find.text('Terubuk Asap'), findsOneWidget);
    // Daerah asal tidak ditampilkan: promosi kuliner di level kabupaten.
    expect(find.text('Kota Sambas'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'terubuk');
    await tester.pumpAndSettle();
    expect(find.text('Terubuk Asap'), findsOneWidget);
    expect(find.text('Bubur Pedas'), findsNothing);
  });

  testWidgets('kembali dari overlay: daftar kuliner tetap tampil', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('Bubur Pedas'), findsOneWidget);

    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('overlay-usulan')),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('overlay-usulan'), findsOneWidget);

    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Bubur Pedas'), findsOneWidget);
  });

  testWidgets('gagal memuat menampilkan error + retry', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          cuisineProvider.overrideWith(
            (ref) async => throw Exception('offline'),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
  });

  testWidgets('kosong, cari tanpa hasil, loading gelap, aksi header', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [cuisineProvider.overrideWith((ref) async => const [])],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada kuliner'), findsOneWidget);

    await _pump(tester);
    await tester.enterText(find.byType(EditableText), 'tidak-ada');
    await tester.pumpAndSettle();
    expect(find.text('Belum ada kuliner yang cocok.'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          cuisineProvider.overrideWith((ref) async {
            await Completer<void>().future;
            return _items;
          }),
        ],
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.dark.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);

    final withCover = Cuisine(
      id: 'c1',
      slug: 'bubur-pedas',
      name: 'Bubur Pedas',
      description: 'Deskripsi',
      images: const [
        PlaceImage(url: 'https://example.com/c.jpg', isMain: true),
      ],
      ingredients: '- Beras',
      region: 'Kota Sambas',
      tags: const [],
      servingSuggestion: null,
      sources: const [],
    );
    final router = GoRouter(
      initialLocation: '/explore/cuisine',
      routes: [
        GoRoute(path: '/explore', builder: (_, _) => const Text('hub-explore')),
        GoRoute(
          path: '/explore/cuisine',
          builder: (_, _) => const CuisineListPage(),
        ),
        GoRoute(
          path: ExploreRouter.cuisineProposals.path,
          builder: (_, _) => const Text('usulan-kuliner'),
        ),
        GoRoute(
          path: ExploreRouter.cuisineContribute.path,
          builder: (_, _) => const Text('usul-kuliner'),
        ),
        GoRoute(
          path: '/explore/cuisine/:slug',
          builder: (_, state) => Text('detail-${state.pathParameters['slug']}'),
        ),
        GoRoute(
          path: UsahaRouter.list.path,
          builder: (_, _) => const Text('daftar-usaha'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          cuisineProvider.overrideWith((ref) async => [withCover]),
        ],
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          routerConfig: router,
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bubur Pedas'));
    await tester.pumpAndSettle();
    expect(find.text('detail-bubur-pedas'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Usaha'));
    await tester.pumpAndSettle();
    expect(find.text('daftar-usaha'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Usulan kuliner'));
    await tester.pumpAndSettle();
    expect(find.text('usulan-kuliner'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Usulkan kuliner'));
    await tester.pumpAndSettle();
    expect(find.text('usul-kuliner'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);
  });

  testWidgets('pull-to-refresh kuliner', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cuisineProvider.overrideWith((ref) async {
            calls++;
            return _items;
          }),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(calls, greaterThan(1));
  });
}

// Pastikan entity cuisine reuse tipe image dari place.
// ignore: unused_element
void _typeCheck(PlaceImage img) {
  Cuisine(
    id: 'x',
    name: 'x',
    slug: 'x',
    description: 'x',
    images: [img],
    ingredients: null,
    region: 'x',
    tags: const [],
    sources: const [],
  );

  testWidgets('refresh gagal: daftar lama tetap tampil + pesan, satu fetch', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          cuisineProvider.overrideWith((ref) async {
            if (++calls > 1) throw Exception('offline');
            return _items;
          }),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 200));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(calls, 2);
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(
      find.text('Gagal memperbarui. Coba lagi dalam beberapa saat.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });
}
