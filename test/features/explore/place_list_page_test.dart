import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n_delegates.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/place.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/place_list_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/places_browse_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

Place _place(String name, PlaceCategory category, PlaceType? type) => Place(
  id: name,
  slug: name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  category: category,
  type: type,
  lat: 0,
  lng: 0,
  shortDescription: 'Deskripsi $name',
  images: const [],
  hours: null,
  contact: null,
  related: const [],
  sources: const [],
);

final _places = [
  _place('Pantai Temajuk', PlaceCategory.wisata, PlaceType.bahari),
  _place('Istana Alwatzikoebillah', PlaceCategory.wisata, PlaceType.sejarah),
  _place('Bubur Pedas', PlaceCategory.kuliner, null),
];

List<Place> _visible(PlacesBrowseQuery query) {
  final q = query.q.toLowerCase();
  return [
    for (final place in _places)
      if (place.category == query.category &&
          (query.type == null || place.type == query.type) &&
          (q.isEmpty || place.name.toLowerCase().contains(q)))
        place,
  ];
}

class _StaticBrowse extends PlacesBrowse {
  _StaticBrowse(super.query);

  @override
  Future<PlacesBrowseState> build() async =>
      PlacesBrowseState(items: _visible(query));
}

class _HangBrowse extends PlacesBrowse {
  _HangBrowse(super.query);

  @override
  Future<PlacesBrowseState> build() async {
    await Completer<void>().future;
    return const PlacesBrowseState();
  }
}

class _RefreshBrowse extends PlacesBrowse {
  _RefreshBrowse(super.query, this.onReload, this.gate);

  final void Function() onReload;
  final Future<void> gate;

  @override
  Future<PlacesBrowseState> build() async =>
      PlacesBrowseState(items: _visible(query));

  @override
  Future<bool> reload({bool keepItems = false}) async {
    onReload();
    await gate;
    return true;
  }
}

class _DelayedBrowse extends PlacesBrowse {
  _DelayedBrowse(super.query, this.delay, {this.onBuild});

  final Duration delay;
  final void Function()? onBuild;

  @override
  Future<PlacesBrowseState> build() async {
    onBuild?.call();
    await Future<void>.delayed(delay);
    return PlacesBrowseState(items: _visible(query));
  }
}

class _PageBrowse extends PlacesBrowse {
  _PageBrowse(super.query, this.onLoad);

  final void Function() onLoad;

  @override
  Future<PlacesBrowseState> build() async => PlacesBrowseState(
    items: [_places.first],
    nextCursor: 'cursor-1',
    hasMore: true,
  );

  @override
  Future<void> loadMore() async {
    onLoad();
    final current = state.value!;
    state = AsyncData(
      current.copyWith(
        items: [...current.items, _places[1]],
        hasMore: false,
        clearCursor: true,
        isLoadingMore: false,
      ),
    );
  }
}

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        placesBrowseProvider.overrideWith2((query) => _StaticBrowse(query)),
      ],
      child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const FToaster(
            child: PlaceListPage(mode: PlacePageMode.wisata),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mode wisata loading memakai grid 3 kolom', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesBrowseProvider.overrideWith2((query) => _HangBrowse(query)),
        ],
        child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: PlaceListPage(mode: PlacePageMode.wisata),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap bookmark shows coming-soon toast', (tester) async {
    await _pump(tester);

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(
      tester.getTopLeft(find.byIcon(FLucideIcons.bookmark).first).dy,
      lessThan(tester.getTopLeft(find.text('Pantai Temajuk')).dy),
      reason: 'ikon bookmark menempel di foto, di atas nama',
    );

    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Bookmark tempat belum bisa dipakai'), findsOneWidget);
  });

  testWidgets('chip and search filter the list', (tester) async {
    await _pump(tester);

    await tester.enterText(find.byType(EditableText), 'istana');
    await tester.pumpAndSettle();
    expect(find.text('Istana Alwatzikoebillah'), findsOneWidget);
    expect(find.text('Pantai Temajuk'), findsNothing);

    await tester.enterText(find.byType(EditableText), '');
    await tester.pumpAndSettle();
    final kulinerChip = find
        .descendant(of: find.byType(FBadge), matching: find.text('Kuliner'))
        .first;
    await tester.ensureVisible(kulinerChip);
    await tester.pumpAndSettle();
    await tester.tap(kulinerChip);
    await tester.pumpAndSettle();
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(find.text('Pantai Temajuk'), findsNothing);
  });

  testWidgets('mode kuliner: tanpa chip, hanya entri kuliner', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesBrowseProvider.overrideWith2((query) => _StaticBrowse(query)),
        ],
        child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: PlaceListPage(mode: PlacePageMode.kuliner),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kuliner'), findsWidgets);
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(find.text('Pantai Temajuk'), findsNothing);
    expect(find.text('Istana Alwatzikoebillah'), findsNothing);
    expect(find.text('Semua'), findsNothing);
  });

  testWidgets('scroll dekat bawah memuat halaman cursor berikutnya', (
    tester,
  ) async {
    var loads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesBrowseProvider.overrideWith2(
            (query) => _PageBrowse(query, () => loads++),
          ),
        ],
        child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: PlaceListPage(mode: PlacePageMode.wisata),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Halaman 1 = item pertama; loadMore menambah Istana.
    expect(find.text('Pantai Temajuk'), findsOneWidget);
    // Tinggi cover di-cap lebar 480 (#373): konten bisa sudah pendek, jadi
    // autoload boleh terjadi sebelum drag. Yang dijaga: tepat sekali.
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(loads, 1);
    expect(find.text('Istana Alwatzikoebillah'), findsOneWidget);
  });

  testWidgets('pull-to-refresh memuat ulang halaman pertama', (tester) async {
    var refreshCalls = 0;
    final refreshCompleter = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesBrowseProvider.overrideWith2(
            (query) => _RefreshBrowse(
              query,
              () => refreshCalls++,
              refreshCompleter.future,
            ),
          ),
        ],
        child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: PlaceListPage(mode: PlacePageMode.wisata),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(refreshCalls, 0, reason: 'refresh tidak dipanggil sebelum pull');

    await tester.drag(find.byType(RefreshIndicator), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(refreshCalls, 1, reason: 'pull-to-refresh memuat ulang halaman');
    expect(find.byType(RefreshIndicator), findsOneWidget);
    refreshCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.text('Pantai Temajuk'), findsOneWidget);
  });

  testWidgets('kembali dari overlay: daftar wisata tetap tampil, bukan skeleton', (
    tester,
  ) async {
    var builds = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesBrowseProvider.overrideWith2(
            (query) => _DelayedBrowse(
              query,
              const Duration(milliseconds: 40),
              onBuild: () => builds++,
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: PlaceListPage(mode: PlacePageMode.wisata),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Pantai Temajuk'), findsOneWidget);
    expect(builds, 1);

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
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('overlay-usulan'), findsNothing);
    expect(
      find.text('Pantai Temajuk'),
      findsOneWidget,
      reason: 'builds=$builds setelah pop; skeleton tidak boleh tertahan',
    );
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('push overlay saat masih loading: data tampil setelah pop', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          placesBrowseProvider.overrideWith2(
            (query) => _DelayedBrowse(query, const Duration(milliseconds: 80)),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: PlaceListPage(mode: PlacePageMode.wisata),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);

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
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Pantai Temajuk'), findsOneWidget);
    expect(find.byType(GridView), findsNothing);
  });

  testWidgets(
    'TickerMode pause saat loading: resume tampilkan data tanpa rebuild paksa',
    (tester) async {
      final ticker = ValueNotifier(true);
      addTearDown(ticker.dispose);
      final container = ProviderContainer(
        overrides: [
          placesBrowseProvider.overrideWith2(
            (query) => _DelayedBrowse(query, const Duration(milliseconds: 80)),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            locale: appTestLocale,
            supportedLocales: appTestSupportedLocales,
            home: FTheme(
              data: foruiPalettes['zinc']!.light.touch,
              child: FToaster(
                child: ValueListenableBuilder<bool>(
                  valueListenable: ticker,
                  child: const PlaceListPage(mode: PlacePageMode.wisata),
                  builder: (_, enabled, child) =>
                      TickerMode(enabled: enabled, child: child!),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(GridView), findsOneWidget);

      ticker.value = false;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      const query = PlacesBrowseQuery(category: PlaceCategory.wisata);
      final paused = container.read(placesBrowseProvider(query));

      ticker.value = true;
      await tester.pump();

      final resumed = container.read(placesBrowseProvider(query));
      expect(
        find.text('Pantai Temajuk'),
        findsOneWidget,
        reason: 'paused=$paused resumed=$resumed',
      );
      expect(find.byType(GridView), findsNothing);
    },
  );
}
