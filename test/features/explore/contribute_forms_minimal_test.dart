import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/community/presentation/pages/community_contribute_page.dart';
import 'package:sambasku_mobile/features/encyclopedia/presentation/pages/encyclopedia_contribution_page.dart';
import 'package:sambasku_mobile/features/event/presentation/pages/event_contribute_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/culinary_contribute_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/place_contribute_page.dart';
import 'package:sambasku_mobile/features/karya/presentation/pages/karya_contribute_page.dart';
import 'package:sambasku_mobile/features/layanan/data/layanan_api.dart';
import 'package:sambasku_mobile/features/layanan/domain/layanan.dart';
import 'package:sambasku_mobile/features/layanan/presentation/layanan_contribute_page.dart';
import 'package:sambasku_mobile/features/layanan/presentation/layanan_providers.dart';
import 'package:sambasku_mobile/features/tutur_adat/presentation/pages/tutur_adat_contribution_page.dart';
import 'package:sambasku_mobile/features/usaha/presentation/pages/usaha_contribute_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_delegates.dart';

class _Auth extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, userId: 'u1');
}

/// Semua GET dijawab kosong; POST dicatat.
class RecordingInterceptor extends Interceptor {
  final posts = <(String, Map<String, dynamic>)>[];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final data = options.data;
    if (options.method == 'POST' && data is Map<String, dynamic>) {
      posts.add((options.path, data));
    }
    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        data: {
          'data': {'items': <Object>[]},
        },
      ),
    );
  }
}

class _FakeLayananApi extends LayananApi {
  _FakeLayananApi() : super(Dio());
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<void> submit(Map<String, dynamic> body) async => bodies.add(body);

  @override
  Future<LayananEntry?> bySlug(String slug) async => LayananEntry(
    id: 'l1',
    slug: slug,
    category: 'ambulans',
    name: 'RSUD Sambas',
    phones: const [LayananPhone(phone: '081234567890', note: 'IGD')],
    regionId: 'sambas',
    villageId: 'durian',
    addressText: 'Jl. Raya Sambas',
    lat: 1.36,
    lng: 109.3,
    updatedAt: DateTime(2026),
  );
}

Future<RecordingInterceptor> pumpForm(
  WidgetTester tester,
  Widget page, {
  LayananApi? layanan,
}) async {
  final adapter = RecordingInterceptor();
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(_Auth.new),
      dioProvider.overrideWithValue(Dio()..interceptors.add(adapter)),
      if (layanan != null) layananApiProvider.overrideWithValue(layanan),
    ],
  );
  addTearDown(container.dispose);
  await container.read(authStatusProvider.future);
  tester.view.physicalSize = const Size(400, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/form',
    routes: [
      GoRoute(path: '/form', builder: (_, _) => page),
      GoRoute(
        path: '/explore/place/usulan',
        builder: (_, _) => const Scaffold(body: Text('daftar usulan')),
      ),
      GoRoute(
        path: '/layanan/usulan',
        builder: (_, _) => const Scaffold(body: Text('daftar usulan')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        locale: appTestLocale,
        localizationsDelegates: appLocalizationDelegates,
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
  return adapter;
}

const _more = 'Tambah info lain';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // (form, yang tampil langsung, yang baru tampil setelah "Tambah info lain")
  final forms = <String, (Widget, List<String>, List<String>)>{
    'wisata': (
      const PlaceContributePage(mode: PlaceContributeMode.create),
      ['Nama wisata', 'Kecamatan (opsional)', 'Foto (opsional)'],
      ['Titik di peta', 'Kategori', 'Desa', 'Jam buka', 'Kontak'],
    ),
    'usaha': (
      const UsahaContributePage(mode: UsahaContributeMode.create),
      ['Nama usaha', 'Kecamatan', 'Foto (opsional)'],
      ['Nomor HP', 'Kategori', 'Yang dijual', 'Website', 'Ini usaha saya'],
    ),
    'kuliner': (
      const CulinaryContributePage(mode: CulinaryContributeMode.cuisine),
      ['Nama kuliner', 'Foto (opsional)'],
      ['Deskripsi', 'Bahan'],
    ),
    'acara': (
      const EventContributePage(),
      ['Nama acara', 'Kategori', 'Tanggal mulai', 'Poster (opsional)'],
      ['Tanggal selesai', 'Penyelenggara', 'Tautan info acara'],
    ),
    'layanan': (
      const LayananContributePage(),
      ['Nama layanan', 'Kategori', 'Kecamatan', 'Nomor telepon'],
      ['Logo', 'Alamat', 'Catatan'],
    ),
    'komunitas': (
      const CommunityContributePage(),
      ['Nama komunitas', 'Kategori', 'Deskripsi'],
      ['Pilih logo'],
    ),
    'lagu': (
      const KaryaContributePage(),
      ['Judul lagu', 'Nama penyanyi', 'Cover (opsional)'],
      ['Album', 'Deskripsi'],
    ),
    'artikel': (
      const EncyclopediaContributionPage(),
      ['Judul artikel', 'Kategori', 'Isi artikel'],
      ['Tag', 'Tautan sumber', 'Gambar sampul'],
    ),
    'tutur adat': (
      const TuturAdatContributionPage(),
      ['Judul', 'Kategori', 'Isi'],
      ['Tag'],
    ),
  };

  for (final MapEntry(key: name, value: (page, shown, hidden))
      in forms.entries) {
    testWidgets('$name: hanya yang perlu tampil di awal', (tester) async {
      await pumpForm(tester, page);
      expect(find.textContaining('Cukup isi '), findsOneWidget);
      expect(find.text('Kirim usulan'), findsOneWidget);
      for (final label in shown) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      for (final label in hidden) {
        expect(find.text(label), findsNothing, reason: label);
      }

      await tester.tap(find.text(_more));
      await tester.pumpAndSettle();
      for (final label in [...shown, ...hidden]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
    });
  }

  for (final MapEntry(key: name, value: (page, _, _)) in forms.entries) {
    testWidgets('$name: kirim form kosong memberi tahu isian pertama', (
      tester,
    ) async {
      final requests = await pumpForm(tester, page);
      await tester.tap(find.text('Kirim usulan'));
      await tester.pumpAndSettle();
      expect(find.text('Lengkapi dulu ya'), findsOneWidget);
      expect(find.textContaining(' dulu ya'), findsNWidgets(2));
      expect(requests.posts, isEmpty);
      // Hanya satu sheet error yang boleh aktif: tutup sebelum tes berikutnya.
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();
      expect(find.text('Lengkapi dulu ya'), findsNothing);
    });
  }

  testWidgets('wisata: cukup nama lalu kirim', (tester) async {
    final adapter = await pumpForm(
      tester,
      const PlaceContributePage(mode: PlaceContributeMode.create),
    );
    await tester.enterText(find.byType(EditableText).first, 'Pantai Temajuk');
    await tester.pump();
    await tester.tap(find.byType(FButton).last);
    await tester.pumpAndSettle();
    final (_, body) = adapter.posts.single;
    expect(body, {
      'slug': 'pantai-temajuk',
      'name': 'Pantai Temajuk',
      'category': 'wisata',
      'short_description': '',
    });
    expect(find.text('daftar usulan'), findsOneWidget);
    expect(
      find.text('Usulan terkirim. Usulanmu akan tayang setelah disetujui.'),
      findsOneWidget,
    );
  });

  testWidgets('layanan edit: terisi dari data tayang dan tidak menghapusnya', (
    tester,
  ) async {
    final api = _FakeLayananApi();
    await pumpForm(
      tester,
      const LayananContributePage(
        layananId: 'l1',
        layananSlug: 'rsud-sambas',
        category: 'ambulans',
        regionId: 'sambas',
      ),
      layanan: api,
    );
    expect(find.text('RSUD Sambas'), findsOneWidget);
    expect(find.text('Jl. Raya Sambas'), findsOneWidget);

    await tester.tap(find.text('Kirim usulan'));
    await tester.pumpAndSettle();
    expect(api.bodies.single, {
      'kind': 'edit',
      'layanan_id': 'l1',
      'category': 'ambulans',
      'name': 'RSUD Sambas',
      'phones': [
        {'phone': '081234567890', 'note': 'IGD'},
      ],
      'region_id': 'sambas',
      'address_text': 'Jl. Raya Sambas',
      'lat': 1.36,
      'lng': 109.3,
      'village_id': 'durian',
    });
  });
}
