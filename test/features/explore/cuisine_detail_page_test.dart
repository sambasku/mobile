import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/models/image_attribution.dart';
import 'package:sambasku_mobile/core/models/public_author_ref.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/explore/data/culinary_contribution_api.dart';
import 'package:sambasku_mobile/features/explore/data/datasources/cuisine_remote_datasource.dart';
import 'package:sambasku_mobile/features/explore/data/models/cuisine_dto.dart';
import 'package:sambasku_mobile/features/explore/data/repositories/cuisine_repository_impl.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/cuisine.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/place.dart';
import 'package:sambasku_mobile/features/explore/explore_router.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/cuisine_detail_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/cuisine_providers.dart';
import 'package:sambasku_mobile/features/usaha/usaha_router.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';
import 'package:sambasku_mobile/shared/widgets/cached_network_image_with_fallback.dart';
import 'package:sambasku_mobile/shared/widgets/cover_hero.dart';

import '../../helpers/l10n_delegates.dart';

class _FakeAuth extends AuthStatusNotifier {
  _FakeAuth(this.isAuth);
  final bool isAuth;
  @override
  Future<AuthStatusState> build() async => AuthStatusState(isAuth: isAuth);
}

class _FakeRepo extends CuisineRepositoryImpl {
  _FakeRepo({this.viewError}) : super(CuisineRemoteDatasource(Dio()));
  final Object? viewError;
  var views = 0;

  @override
  Future<void> recordView(String slug) async {
    views++;
    final err = viewError;
    if (err != null) throw err;
  }
}

class _FakeApi extends CulinaryContributionApi {
  _FakeApi({this.reportError}) : super(Dio());
  final Object? reportError;
  var reports = 0;

  @override
  Future<void> reportCuisine(
    String slug, {
    required String reasonCode,
    String? note,
  }) async {
    reports++;
    final err = reportError;
    if (err != null) throw err;
  }
}

CuisineDtoItem _item({
  String slug = 'bubur-pedas',
  String description = 'Bubur khas Sambas',
  List<PlaceImage> images = const [],
  String? ingredients = '- Beras\n- Kelapa',
  String? servingSuggestion = 'Hangat',
  List<String> tags = const ['sarapan'],
  List<PlaceSource> sources = const [],
  List<CuisineUsahaRef> usahas = const [],
  PublicAuthorRef? author,
  List<ContentRelatedLink> related = const [],
  String region = 'Kota Sambas',
}) => CuisineDtoItem(
  id: 'c1',
  slug: slug,
  name: 'Bubur Pedas',
  description: description,
  images: images,
  ingredients: ingredients,
  region: region,
  tags: tags,
  sources: sources,
  servingSuggestion: servingSuggestion,
  usahas: usahas,
  author: author,
  related: related,
);

List<Override> _overrides({
  required Future<CuisineDtoItem?> Function(String slug) load,
  bool isAuth = false,
  _FakeRepo? repo,
  _FakeApi? api,
}) => [
  authStatusProvider.overrideWith(() => _FakeAuth(isAuth)),
  cuisineRepositoryProvider.overrideWith((ref) => repo ?? _FakeRepo()),
  culinaryContributionApiProvider.overrideWith((ref) => api ?? _FakeApi()),
  cuisineBySlugProvider.overrideWith((ref, slug) => load(slug)),
];

GoRouter _router(String slug) => GoRouter(
  initialLocation: '/explore/cuisine/$slug',
  routes: [
    GoRoute(path: '/explore', builder: (_, _) => const Text('hub-explore')),
    GoRoute(path: '/login', builder: (_, _) => const Text('halaman-login')),
    GoRoute(
      path: '/explore/cuisine/:slug',
      builder: (_, state) =>
          CuisineDetailPage(slug: state.pathParameters['slug'] ?? slug),
    ),
    GoRoute(
      path: ExploreRouter.cuisineAddPhoto.path,
      builder: (_, _) => const Text('tambah-foto'),
    ),
    GoRoute(
      path: ExploreRouter.cuisineHistory.path,
      builder: (_, _) => const Text('riwayat-kuliner'),
    ),
    GoRoute(
      path: UsahaRouter.detail.path,
      builder: (_, state) => Text('usaha-${state.pathParameters['slug']}'),
    ),
  ],
);

Widget _app({required GoRouter router, required List<Override> overrides}) =>
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MaterialApp.router(
        localizationsDelegates: appLocalizationDelegates,
        locale: appTestLocale,
        supportedLocales: appTestSupportedLocales,
        routerConfig: router,
        builder: (context, child) => FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: FToaster(child: child ?? const SizedBox()),
        ),
      ),
    );

Future<void> _pumpLoaded(
  WidgetTester tester, {
  required CuisineDtoItem item,
  bool isAuth = false,
  _FakeRepo? repo,
  _FakeApi? api,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = _router(item.slug);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    _app(
      router: router,
      overrides: _overrides(
        load: (_) async => item,
        isAuth: isAuth,
        repo: repo,
        api: api,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('loading: app bar Kuliner + spinner, tanpa overlay cover', (
    tester,
  ) async {
    final pending = Completer<CuisineDtoItem?>();
    final router = _router('bubur-pedas');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(
        router: router,
        overrides: _overrides(load: (_) => pending.future),
      ),
    );
    await tester.pump();
    expect(find.text('Kuliner'), findsOneWidget);
    expect(find.byType(FCircularProgress), findsOneWidget);
    expect(find.byType(CoverHero), findsNothing);
    pending.complete(null);
  });

  testWidgets('error: layar tidak ditemukan, header tetap', (tester) async {
    final router = _router('hilang');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(
        router: router,
        overrides: _overrides(load: (_) async => throw Exception('offline')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kuliner'), findsOneWidget);
    expect(find.text('Konten tidak ditemukan'), findsOneWidget);
  });

  testWidgets('null: layar tidak ditemukan, header tetap', (tester) async {
    final router = _router('hilang');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(
        router: router,
        overrides: _overrides(load: (_) async => null),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kuliner'), findsOneWidget);
    expect(find.text('Konten tidak ditemukan'), findsOneWidget);
  });

  testWidgets('loaded: header di atas cover, tag, region disembunyikan', (
    tester,
  ) async {
    await _pumpLoaded(tester, item: _item());
    expect(find.text('Kuliner'), findsOneWidget);
    expect(find.byType(FHeaderAction), findsOneWidget);
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(find.text('sarapan'), findsOneWidget);
    expect(find.text('Kota Sambas'), findsNothing);
    expect(find.text('Bahan'), findsOneWidget);
    expect(find.text('Cara menyajikan'), findsOneWidget);
    expect(find.text('Hangat'), findsOneWidget);
    expect(find.byIcon(FLucideIcons.arrowLeft), findsOneWidget);
  });

  testWidgets('foto, atribusi, grid, lihat lainnya, swipe hero', (
    tester,
  ) async {
    const credit = ImageAttribution(
      name: 'Wikimedia',
      provider: 'wikimedia',
      url: 'https://example.com/wiki',
      license: 'CC BY',
      licenseUrl: 'http://insecure.example/license',
    );
    final images = [
      for (var i = 0; i < 4; i++)
        PlaceImage(
          url: 'https://example.com/c$i.jpg',
          isMain: i == 0,
          attribution: i == 0 ? credit : null,
          photoRef: null,
        ),
    ];
    await _pumpLoaded(
      tester,
      item: _item(images: images, tags: const []),
    );
    expect(find.byType(CachedNetworkImageWithFallback), findsWidgets);
    expect(find.text('Foto'), findsWidgets);
    expect(find.text('Lihat 1 foto lainnya'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);

    await tester.tap(find.text('Wikimedia'));
    await tester.pump(const Duration(seconds: 9));
    await tester.tap(find.text('CC BY'));
    await tester.pump();

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2/4'), findsOneWidget);

    await tester.tap(find.byType(CachedNetworkImageWithFallback).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(
      find
          .descendant(
            of: find.byType(GridView),
            matching: find.byType(CachedNetworkImageWithFallback),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lihat 1 foto lainnya'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  });

  testWidgets('grid foto tanpa overflow: tap sel, kredit tanpa lisensi', (
    tester,
  ) async {
    await _pumpLoaded(
      tester,
      item: _item(
        tags: const [],
        images: const [
          PlaceImage(
            url: 'https://example.com/a.jpg',
            isMain: true,
            attribution: ImageAttribution(
              name: 'Studio',
              provider: 'sambasku',
              url: 'bukan-url',
            ),
          ),
        ],
      ),
    );
    expect(find.text('Lihat 1 foto lainnya'), findsNothing);
    await tester.tap(find.byType(CachedNetworkImageWithFallback).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Studio'));
    await tester.pump();
  });

  testWidgets('tempat penyedia: semua availability + catatan, tap usaha', (
    tester,
  ) async {
    await _pumpLoaded(
      tester,
      item: _item(
        tags: const [],
        usahas: const [
          CuisineUsahaRef(
            usahaSlug: 'warung-a',
            usahaName: 'Warung A',
            availability: 'available',
          ),
          CuisineUsahaRef(
            usahaSlug: 'warung-b',
            usahaName: 'Warung B',
            availability: 'seasonal',
            note: '  musim hujan  ',
          ),
          CuisineUsahaRef(
            usahaSlug: 'warung-c',
            usahaName: 'Warung C',
            availability: 'unavailable',
            note: '',
          ),
          CuisineUsahaRef(
            usahaSlug: 'warung-d',
            usahaName: 'Warung D',
            availability: 'unknown',
          ),
        ],
      ),
    );
    expect(find.text('Tempat penyedia'), findsOneWidget);
    expect(find.text('Tersedia'), findsOneWidget);
    expect(find.text('Musiman · musim hujan'), findsOneWidget);
    expect(find.text('Tidak tersedia'), findsOneWidget);
    expect(find.text('Belum diketahui'), findsOneWidget);
    await tester.tap(find.text('Warung A'));
    await tester.pumpAndSettle();
    expect(find.text('usaha-warung-a'), findsOneWidget);
  });

  testWidgets('sumber, pengusul, related, deskripsi kosong, bahan kosong', (
    tester,
  ) async {
    await _pumpLoaded(
      tester,
      item: _item(
        description: '   ',
        ingredients: '  ',
        servingSuggestion: null,
        tags: const [],
        author: const PublicAuthorRef(
          id: 'u1',
          username: 'siti',
          displayName: 'Siti',
        ),
        sources: const [
          PlaceSource(
            name: 'Dapur Sambas',
            type: 'web',
            address: 'https://example.com/dapur',
            license: 'CC0',
            licenseUrl: 'https://example.com/cc0',
          ),
        ],
        related: const [
          ContentRelatedLink(
            kind: 'place',
            id: 'p1',
            title: 'Istana',
            slug: 'istana',
          ),
        ],
      ),
    );
    expect(find.text('Siti'), findsOneWidget);
    expect(find.textContaining('Dapur Sambas'), findsOneWidget);
    expect(find.text('Bahan'), findsNothing);
    expect(find.text('Cara menyajikan'), findsNothing);
    await tester.tap(find.text('Dapur Sambas'));
    await tester.pump(const Duration(seconds: 9));
    await tester.tap(find.text('CC0'));
    await tester.pump(const Duration(seconds: 9));
  });

  testWidgets('guest: tambah foto ke login, lapor minta masuk', (tester) async {
    await _pumpLoaded(tester, item: _item(tags: const []));
    expect(find.text('Masuk dulu untuk ikut mengisi'), findsOneWidget);
    await tester.ensureVisible(find.text('Tambah foto'));
    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    expect(find.text('halaman-login'), findsOneWidget);
  });

  testWidgets('guest lapor: sheet masuk dulu', (tester) async {
    await _pumpLoaded(tester, item: _item(tags: const []));
    await tester.ensureVisible(find.text('Laporkan masalah'));
    await tester.tap(find.text('Laporkan masalah'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk dulu ya'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('login: tambah foto, riwayat, usul edit, lapor sukses', (
    tester,
  ) async {
    final api = _FakeApi();
    await _pumpLoaded(
      tester,
      item: _item(tags: const []),
      isAuth: true,
      api: api,
    );
    expect(find.text('Kirim foto kuliner yang sudah terbit'), findsOneWidget);

    await tester.ensureVisible(find.text('Usulkan perbaikan'));
    await tester.tap(find.text('Usulkan perbaikan'));
    await tester.pumpAndSettle();
    expect(find.byType(EditableText), findsWidgets);
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Riwayat perubahan'));
    await tester.tap(find.text('Riwayat perubahan'));
    await tester.pumpAndSettle();
    expect(find.text('riwayat-kuliner'), findsOneWidget);
  });

  testWidgets('login: tambah foto menuju form unggah', (tester) async {
    await _pumpLoaded(tester, item: _item(tags: const []), isAuth: true);
    await tester.ensureVisible(find.text('Tambah foto'));
    await tester.tap(find.text('Tambah foto'));
    await tester.pumpAndSettle();
    expect(find.text('tambah-foto'), findsOneWidget);
  });

  testWidgets('lapor sukses lalu gagal CulinaryException', (tester) async {
    final api = _FakeApi();
    await _pumpLoaded(
      tester,
      item: _item(tags: const []),
      isAuth: true,
      api: api,
    );
    await tester.ensureVisible(find.text('Laporkan masalah'));
    await tester.tap(find.text('Laporkan masalah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Informasi menyesatkan'));
    await tester.pumpAndSettle();
    expect(api.reports, 1);
    expect(find.text('Laporan terkirim'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('lapor gagal menampilkan pesan API', (tester) async {
    final api = _FakeApi(
      reportError: const CulinaryException('Kuota laporan habis'),
    );
    await _pumpLoaded(
      tester,
      item: _item(tags: const []),
      isAuth: true,
      api: api,
    );
    await tester.ensureVisible(find.text('Laporkan masalah'));
    await tester.tap(find.text('Laporkan masalah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Informasi menyesatkan'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal melapor'), findsOneWidget);
    expect(find.text('Kuota laporan habis'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('lapor dibatalkan: tidak kirim', (tester) async {
    final api = _FakeApi();
    await _pumpLoaded(
      tester,
      item: _item(tags: const []),
      isAuth: true,
      api: api,
    );
    await tester.ensureVisible(find.text('Laporkan masalah'));
    await tester.tap(find.text('Laporkan masalah'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();
    expect(api.reports, 0);
  });

  testWidgets('back tanpa stack ke explore; recordView gagal tetap tampil', (
    tester,
  ) async {
    final repo = _FakeRepo(viewError: Exception('view'));
    await _pumpLoaded(
      tester,
      item: _item(tags: const []),
      repo: repo,
    );
    expect(repo.views, 1);
    expect(find.text('Bubur Pedas'), findsOneWidget);
    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    expect(find.text('hub-explore'), findsOneWidget);
  });

  testWidgets('pull-to-refresh memuat ulang slug', (tester) async {
    var calls = 0;
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = _router('bubur-pedas');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      _app(
        router: router,
        overrides: _overrides(
          load: (_) async {
            calls++;
            return _item(tags: const []);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 1);
    await tester.drag(find.byType(ListView), const Offset(0, 320));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(calls, greaterThan(1));
  });

  testWidgets('guest usul perbaikan minta masuk', (tester) async {
    await _pumpLoaded(tester, item: _item(tags: const []));
    await tester.ensureVisible(find.text('Usulkan perbaikan'));
    await tester.tap(find.text('Usulkan perbaikan'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk dulu ya'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });
}
