import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/region.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/regions_providers.dart';
import 'package:sambasku_mobile/features/usaha/domain/entities/usaha.dart';
import 'package:sambasku_mobile/features/usaha/presentation/pages/usaha_list_page.dart';
import 'package:sambasku_mobile/features/usaha/presentation/providers/usaha_browse_providers.dart';
import 'package:sambasku_mobile/features/usaha/presentation/providers/usaha_providers.dart';
import 'package:sambasku_mobile/features/usaha/usaha_router.dart';

import '../../helpers/l10n_delegates.dart';

const _usaha = Usaha(
  id: 'u1',
  slug: 'warung-mak-jam',
  name: 'Warung Mak Jam',
  kind: UsahaKind.product,
  publishStatus: UsahaPublishStatus.published,
  operationalStatus: UsahaOperationalStatus.open,
);

class _StaticBrowse extends UsahaBrowse {
  _StaticBrowse(super.query);

  @override
  Future<UsahaBrowseState> build() async =>
      const UsahaBrowseState(items: [_usaha]);
}

class _RefreshBrowse extends UsahaBrowse {
  _RefreshBrowse(super.query, this.onReload, this.gate);

  final void Function() onReload;
  final Future<void> gate;

  @override
  Future<UsahaBrowseState> build() async =>
      const UsahaBrowseState(items: [_usaha]);

  @override
  Future<bool> reload({bool keepItems = false}) async {
    onReload();
    await gate;
    return true;
  }
}

void main() {
  testWidgets('pull-to-refresh memuat ulang halaman pertama', (tester) async {
    var refreshCalls = 0;
    final refreshCompleter = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2(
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
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Warung Mak Jam'), findsOneWidget);
    expect(refreshCalls, 0, reason: 'refresh tidak dipanggil sebelum pull');

    await tester.drag(find.byType(RefreshIndicator), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(refreshCalls, 1, reason: 'pull-to-refresh memuat ulang halaman');
    expect(find.byType(RefreshIndicator), findsOneWidget);
    refreshCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.text('Warung Mak Jam'), findsOneWidget);
  });

  testWidgets('reload keepItems tidak unmount grid', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2((query) => _StaticBrowse(query)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets('kembali dari overlay: daftar usaha tetap tampil', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2((query) => _StaticBrowse(query)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Warung Mak Jam'), findsOneWidget);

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

    expect(find.text('Warung Mak Jam'), findsOneWidget);
  });

  testWidgets('error, kosong, cari, kategori, load more, retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        retry: (_, _) => null,
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2((query) => _ErrorBrowse(query)),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat usaha'), findsOneWidget);
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2(
            (query) => _FixedBrowse(query, const UsahaBrowseState()),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada usaha terdaftar'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith(
            (ref) async => const [UsahaCategoryRef(id: 'c1', name: 'Kuliner')],
          ),
          usahaBrowseProvider.overrideWith2(
            (query) => _FixedBrowse(
              query,
              UsahaBrowseState(
                items: query.q.isEmpty && query.categoryId == null
                    ? const [_usaha]
                    : const [],
                hasMore: query.q.isEmpty && query.categoryId == null,
                nextCursor: query.q.isEmpty && query.categoryId == null
                    ? 'c1'
                    : null,
              ),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Warung Mak Jam'), findsOneWidget);
    await tester.tap(find.text('Kuliner'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada usaha yang cocok'), findsOneWidget);
    await tester.tap(find.text('Semua'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'xyz');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada usaha yang cocok'), findsOneWidget);

    var loads = 0;
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2(
            (query) => _MoreBrowse(query, () => loads++),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads, greaterThan(0));

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2(
            (query) => _FixedBrowse(
              query,
              const UsahaBrowseState(
                items: [_usaha],
                isLoadingMore: true,
                hasMore: true,
                nextCursor: 'c1',
              ),
            ),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FCircularProgress), findsOneWidget);

    var retried = 0;
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2(
            (query) => _RetryMoreBrowse(query, () => retried++),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Coba lagi'));
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(retried, 1);
  });

  testWidgets('filter kecamatan, hapus filter, aksi header, back', (
    tester,
  ) async {
    const region = Region(
      id: 'r1',
      slug: 'sambas',
      name: 'Sambas',
      type: RegionType.kecamatan,
    );
    final router = GoRouter(
      initialLocation: '/usaha',
      routes: [
        GoRoute(path: '/explore', builder: (_, _) => const Text('hub-explore')),
        GoRoute(path: '/usaha', builder: (_, _) => const UsahaListPage()),
        GoRoute(
          path: UsahaRouter.proposals.path,
          builder: (_, _) => const Text('usulan-usaha'),
        ),
        GoRoute(
          path: UsahaRouter.contribute.path,
          builder: (_, _) => const Text('usul-usaha'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          regionsProvider.overrideWith((ref) async => const [region]),
          regionsKecamatanProvider.overrideWith((ref) async => const [region]),
          usahaBrowseProvider.overrideWith2(
            (query) => _FixedBrowse(
              query,
              UsahaBrowseState(
                items: query.regionId == null ? const [_usaha] : const [],
              ),
            ),
          ),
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

    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kecamatan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sambas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus filter'), findsOneWidget);
    await tester.tap(find.text('Hapus filter'));
    await tester.pumpAndSettle();
    expect(find.text('Warung Mak Jam'), findsOneWidget);

    await tester.tap(find.byTooltip('Usulan usaha'));
    await tester.pumpAndSettle();
    expect(find.text('usulan-usaha'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Usulkan usaha'));
    await tester.pumpAndSettle();
    expect(find.text('usul-usaha'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);
  });

  testWidgets('daftar kosong: tombol usul buka form', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/usaha',
      routes: [
        GoRoute(path: '/usaha', builder: (_, _) => const UsahaListPage()),
        GoRoute(
          path: UsahaRouter.contribute.path,
          builder: (_, _) => const Text('usul-usaha'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2(
            (query) => _FixedBrowse(query, const UsahaBrowseState()),
          ),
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
    expect(find.text('Belum ada usaha terdaftar'), findsOneWidget);
    await tester.tap(find.text('Usulkan usaha').last);
    await tester.pumpAndSettle();
    expect(find.text('usul-usaha'), findsOneWidget);
  });

  testWidgets('skeleton gelap', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          usahaCategoriesProvider.overrideWith((ref) async => const []),
          usahaBrowseProvider.overrideWith2((query) => _HangBrowse(query)),
        ],
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.dark.touch,
            child: const FToaster(child: UsahaListPage()),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);
  });
}

class _FixedBrowse extends UsahaBrowse {
  _FixedBrowse(super.query, this.page);

  final UsahaBrowseState page;

  @override
  Future<UsahaBrowseState> build() async => page;

  @override
  Future<bool> reload({bool keepItems = false}) async => true;
}

class _ErrorBrowse extends UsahaBrowse {
  _ErrorBrowse(super.query);

  @override
  Future<UsahaBrowseState> build() async => throw Exception('offline');

  @override
  Future<bool> reload({bool keepItems = false}) async => false;
}

class _HangBrowse extends UsahaBrowse {
  _HangBrowse(super.query);

  @override
  Future<UsahaBrowseState> build() async {
    await Completer<void>().future;
    return const UsahaBrowseState();
  }
}

class _MoreBrowse extends UsahaBrowse {
  _MoreBrowse(super.query, this.onLoad);

  final void Function() onLoad;

  @override
  Future<UsahaBrowseState> build() async =>
      const UsahaBrowseState(items: [_usaha], hasMore: true, nextCursor: 'c1');

  @override
  Future<void> loadMore() async => onLoad();
}

class _RetryMoreBrowse extends UsahaBrowse {
  _RetryMoreBrowse(super.query, this.onLoad);

  final void Function() onLoad;

  @override
  Future<UsahaBrowseState> build() async => const UsahaBrowseState(
    items: [_usaha],
    hasMore: true,
    nextCursor: 'c1',
    loadMoreFailed: true,
  );

  @override
  Future<void> loadMore() async => onLoad();
}
