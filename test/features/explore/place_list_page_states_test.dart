import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/place.dart';
import 'package:sambasku_mobile/features/explore/explore_router.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/place_list_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/places_browse_providers.dart';

import '../../helpers/l10n_delegates.dart';

Place _place(
  String name, {
  PlaceCategory category = PlaceCategory.wisata,
  PlaceType? type = PlaceType.bahari,
  List<PlaceImage> images = const [],
}) => Place(
  id: name,
  slug: name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  category: category,
  type: type,
  lat: 0,
  lng: 0,
  shortDescription: 'Deskripsi $name',
  images: images,
  hours: null,
  contact: null,
  related: const [],
  sources: const [],
);

class _FixedBrowse extends PlacesBrowse {
  _FixedBrowse(super.query, this.page);

  final PlacesBrowseState page;

  @override
  Future<PlacesBrowseState> build() async => page;

  @override
  Future<bool> reload({bool keepItems = false}) async => true;

  @override
  Future<void> loadMore() async {}
}

class _ErrorBrowse extends PlacesBrowse {
  _ErrorBrowse(super.query);

  @override
  Future<PlacesBrowseState> build() async => throw Exception('offline');

  @override
  Future<bool> reload({bool keepItems = false}) async => false;
}

class _HangBrowse extends PlacesBrowse {
  _HangBrowse(super.query);

  @override
  Future<PlacesBrowseState> build() async {
    await Completer<void>().future;
    return const PlacesBrowseState();
  }
}

Widget _app({
  required Widget home,
  required PlacesBrowse Function(PlacesBrowseQuery) browse,
  Brightness brightness = Brightness.light,
}) {
  return ProviderScope(
    key: UniqueKey(),
    retry: (_, _) => null,
    overrides: [placesBrowseProvider.overrideWith2(browse)],
    child: MaterialApp(
      theme: ThemeData(brightness: brightness),
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
      home: FTheme(
        data: brightness == Brightness.dark
            ? foruiPalettes['zinc']!.dark.touch
            : foruiPalettes['zinc']!.light.touch,
        child: FToaster(child: home),
      ),
    ),
  );
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required PlacesBrowse Function(PlacesBrowseQuery) browse,
  PlacePageMode mode = PlacePageMode.wisata,
  String initial = '/list',
}) async {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/explore', builder: (_, _) => const Text('hub-explore')),
      GoRoute(
        path: '/list',
        builder: (_, _) => PlaceListPage(mode: mode),
      ),
      GoRoute(
        path: ExploreRouter.placeProposals.path,
        builder: (_, _) => const Text('usulan-wisata'),
      ),
      GoRoute(
        path: ExploreRouter.placeContribute.path,
        builder: (_, _) => const Text('usul-wisata'),
      ),
      GoRoute(
        path: ExploreRouter.place.path,
        builder: (_, state) => Text('detail-${state.pathParameters['slug']}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      retry: (_, _) => null,
      overrides: [placesBrowseProvider.overrideWith2(browse)],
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
  return router;
}

void main() {
  testWidgets('chip Sejarah memakai type wisata', (tester) async {
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: (query) => _FixedBrowse(
          query,
          PlacesBrowseState(
            items: [
              if (query.type == null || query.type == PlaceType.sejarah)
                _place('Istana', type: PlaceType.sejarah),
              if (query.type == null || query.type == PlaceType.bahari)
                _place('Pantai Temajuk'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sejarah'));
    await tester.pumpAndSettle();
    expect(find.text('Istana'), findsOneWidget);
    expect(find.text('Pantai Temajuk'), findsNothing);
  });

  testWidgets('wisata error, kosong, loading-more, retry muat lagi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: _ErrorBrowse.new,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat'), findsOneWidget);
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: (query) => _FixedBrowse(query, const PlacesBrowseState()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada destinasi yang cocok.'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: (query) => _FixedBrowse(
          query,
          PlacesBrowseState(
            items: [_place('Pantai Temajuk')],
            isLoadingMore: true,
            hasMore: true,
            nextCursor: 'c1',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FCircularProgress), findsOneWidget);

    var retried = 0;
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: (query) => _RetryMoreBrowse(query, () => retried++),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(retried, 1);
  });

  testWidgets('kuliner error, kosong, cari kosong, loading-more, retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: _ErrorBrowse.new,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat'), findsOneWidget);
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: (query) => _FixedBrowse(query, const PlacesBrowseState()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada destinasi'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: (query) => _FixedBrowse(
          query,
          PlacesBrowseState(
            items: [
              if (query.q.isEmpty)
                _place(
                  'Bubur Pedas',
                  category: PlaceCategory.kuliner,
                  type: null,
                ),
              if (query.q.isEmpty)
                _place('Terubuk', category: PlaceCategory.kuliner, type: null),
            ],
            hasMore: true,
            nextCursor: 'c1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bubur Pedas'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'tidak-ada');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada destinasi yang cocok.'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: (query) => _FixedBrowse(
          query,
          PlacesBrowseState(
            items: [
              _place(
                'Bubur Pedas',
                category: PlaceCategory.kuliner,
                type: null,
              ),
              _place('Terubuk', category: PlaceCategory.kuliner, type: null),
            ],
            isLoadingMore: true,
            hasMore: true,
            nextCursor: 'c1',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FCircularProgress), findsOneWidget);

    var retried = 0;
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: (query) => _RetryMoreBrowse(query, () => retried++),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(RefreshIndicator), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(retried, 1);

    await tester.tap(find.byTooltip('Bookmark').first);
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('kuliner loading skeleton mode gelap', (tester) async {
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: _HangBrowse.new,
        brightness: Brightness.dark,
      ),
    );
    await tester.pump();
    expect(find.byType(ListView), findsWidgets);
  });

  testWidgets('wisata loading skeleton mode gelap', (tester) async {
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: _HangBrowse.new,
        brightness: Brightness.dark,
      ),
    );
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('router: back, usulan, usul, tap tile dan kartu', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final withCover = _place(
      'Pantai Temajuk',
      images: const [
        PlaceImage(url: 'https://example.com/p.jpg', isMain: true),
      ],
    );
    await _pumpRouter(
      tester,
      browse: (query) =>
          _FixedBrowse(query, PlacesBrowseState(items: [withCover])),
    );
    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);

    await _pumpRouter(
      tester,
      browse: (query) =>
          _FixedBrowse(query, PlacesBrowseState(items: [withCover])),
    );
    await tester.tap(find.byTooltip('Usulan wisata'));
    await tester.pumpAndSettle();
    expect(find.text('usulan-wisata'), findsOneWidget);

    await _pumpRouter(
      tester,
      browse: (query) =>
          _FixedBrowse(query, PlacesBrowseState(items: [withCover])),
    );
    await tester.tap(find.byTooltip('Usulkan wisata'));
    await tester.pumpAndSettle();
    expect(find.text('usul-wisata'), findsOneWidget);

    await _pumpRouter(
      tester,
      browse: (query) =>
          _FixedBrowse(query, PlacesBrowseState(items: [withCover])),
    );
    await tester.ensureVisible(find.text('Pantai Temajuk'));
    await tester.tap(find.text('Pantai Temajuk'));
    await tester.pumpAndSettle();
    expect(find.text('detail-pantai-temajuk'), findsOneWidget);

    await _pumpRouter(
      tester,
      mode: PlacePageMode.kuliner,
      browse: (query) => _FixedBrowse(
        query,
        PlacesBrowseState(
          items: [
            _place(
              'Bubur Pedas',
              category: PlaceCategory.kuliner,
              type: null,
              images: const [
                PlaceImage(url: 'https://example.com/k.jpg', isMain: true),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);

    final router = await _pumpRouter(
      tester,
      mode: PlacePageMode.kuliner,
      browse: (query) => _FixedBrowse(
        query,
        PlacesBrowseState(
          items: [
            _place(
              'Bubur Pedas',
              category: PlaceCategory.kuliner,
              type: null,
              images: const [
                PlaceImage(url: 'https://example.com/k.jpg', isMain: true),
              ],
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Bubur Pedas'));
    await tester.pumpAndSettle();
    expect(find.text('detail-bubur-pedas'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
  });

  testWidgets('cover URL kosong memakai fallback cover.url', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.wisata),
        browse: (query) => _FixedBrowse(
          query,
          PlacesBrowseState(
            items: [
              _place(
                'Pantai Temajuk',
                images: const [PlaceImage(url: '', isMain: true)],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pantai Temajuk'), findsOneWidget);

    await tester.pumpWidget(
      _app(
        home: const PlaceListPage(mode: PlacePageMode.kuliner),
        browse: (query) => _FixedBrowse(
          query,
          PlacesBrowseState(
            items: [
              _place(
                'Bubur Pedas',
                category: PlaceCategory.kuliner,
                type: null,
                images: const [PlaceImage(url: '', isMain: true)],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bubur Pedas'), findsOneWidget);
  });

  testWidgets('system back wisata dan kuliner tanpa stack ke hub', (
    tester,
  ) async {
    await _pumpRouter(
      tester,
      browse: (query) =>
          _FixedBrowse(query, PlacesBrowseState(items: [_place('Pantai')])),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);

    await _pumpRouter(
      tester,
      mode: PlacePageMode.kuliner,
      browse: (query) => _FixedBrowse(
        query,
        PlacesBrowseState(
          items: [
            _place('Bubur Pedas', category: PlaceCategory.kuliner, type: null),
          ],
        ),
      ),
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);
  });
}

class _RetryMoreBrowse extends PlacesBrowse {
  _RetryMoreBrowse(super.query, this.onLoad);

  final void Function() onLoad;

  @override
  Future<PlacesBrowseState> build() async => PlacesBrowseState(
    items: [
      _place(
        query.category == PlaceCategory.kuliner
            ? 'Bubur Pedas'
            : 'Pantai Temajuk',
        category: query.category,
        type: query.category == PlaceCategory.kuliner ? null : PlaceType.bahari,
      ),
    ],
    hasMore: true,
    nextCursor: 'c1',
    loadMoreFailed: true,
  );

  @override
  Future<void> loadMore() async => onLoad();
}
