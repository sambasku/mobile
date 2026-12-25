import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/karya/data/karya_api.dart';
import 'package:sambasku_mobile/features/karya/domain/karya.dart';
import 'package:sambasku_mobile/features/karya/presentation/karya_providers.dart';
import 'package:sambasku_mobile/features/karya/presentation/pages/karya_contribute_page.dart';
import 'package:sambasku_mobile/shared/state/form_draft_attachments.dart';
import 'package:sambasku_mobile/shared/state/local_form_draft_store.dart';

import '../../helpers/l10n_delegates.dart';

class _Auth extends AuthStatusNotifier {
  _Auth(this._status);
  final AuthStatusState _status;
  @override
  Future<AuthStatusState> build() async => _status;
}

class _FakeKaryaApi extends KaryaApi {
  _FakeKaryaApi() : super(Dio());
  final bodies = <Map<String, dynamic>>[];
  Object? failure;

  @override
  Future<void> submit(Map<String, dynamic> body) async {
    bodies.add(body);
    final f = failure;
    if (f != null) throw f;
  }

  @override
  Future<KaryaEntry?> bySlug(String slug) async => null;
}

Future<_FakeKaryaApi> _pump(
  WidgetTester tester, {
  KaryaContributePage? page,
  AuthStatusState auth = const AuthStatusState(isAuth: true, userId: 'u1'),
}) async {
  final api = _FakeKaryaApi();
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(() => _Auth(auth)),
      karyaApiProvider.overrideWithValue(api),
    ],
  );
  addTearDown(container.dispose);
  // Panaskan status auth: gate postFrame baca `.value` dan langsung redirect
  // ke /login kalau masih AsyncLoading.
  await container.read(authStatusProvider.future);
  tester.view.physicalSize = const Size(400, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/karya/kontribusi',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('awal'))),
      GoRoute(
        path: '/login',
        builder: (_, _) => const Scaffold(body: Text('halaman login')),
      ),
      GoRoute(
        path: '/karya/usulan',
        builder: (_, _) => const Scaffold(body: Text('daftar usulan')),
      ),
      GoRoute(
        path: '/karya/kontribusi',
        builder: (_, _) => page ?? const KaryaContributePage(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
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
  return api;
}

/// Isi field teks lewat label FTextField-nya.
Future<void> fill(WidgetTester tester, String label, String text) async {
  final field = find
      .ancestor(of: find.text(label), matching: find.byType(FTextField))
      .first;
  await tester.enterText(field, text);
  await tester.pump();
}

/// Kolom opsional tersembunyi sampai bagian ini diketuk.
Future<void> openMoreInfo(WidgetTester tester) async {
  await tester.tap(find.text('Tambah info lain'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('render form musik', (tester) async {
    await _pump(tester);
    expect(find.text('Usulkan lagu'), findsOneWidget);
    expect(find.text('Judul lagu'), findsOneWidget);
    expect(find.text('Pilih nama'), findsOneWidget);
    expect(find.text('Nama penyanyi'), findsOneWidget);
    expect(find.text('Tautan untuk mendengar (opsional)'), findsOneWidget);
    expect(find.text('Kirim usulan'), findsOneWidget);
    expect(find.text('Deskripsi'), findsNothing);
    await openMoreInfo(tester);
    expect(find.text('Deskripsi'), findsOneWidget);
  });

  testWidgets('render form film & buku', (tester) async {
    await _pump(tester, page: const KaryaContributePage(prefillKind: 'film'));
    expect(find.text('Usulkan film'), findsOneWidget);
    expect(find.text('Tautan untuk menonton (opsional)'), findsOneWidget);
    await openMoreInfo(tester);
    expect(find.text('Tautan trailer'), findsOneWidget);
    expect(find.text('Jenis film'), findsOneWidget);
  });

  testWidgets('render form buku', (tester) async {
    await _pump(tester, page: const KaryaContributePage(prefillKind: 'book'));
    expect(find.text('Usulkan buku'), findsOneWidget);
    expect(find.text('Tautan untuk membaca (opsional)'), findsOneWidget);
    expect(find.text('Nama penulis'), findsOneWidget);
    await openMoreInfo(tester);
    expect(find.text('Jenis buku'), findsOneWidget);
  });

  testWidgets('validasi: judul kosong', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Kirim usulan'));
    await tester.pumpAndSettle();
    expect(find.text('Isi judulnya dulu ya, minimal 2 huruf.'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('validasi: nama kreator kosong', (tester) async {
    await _pump(tester);
    await fill(tester, 'Judul lagu', 'Lagu Tua');
    await tester.tap(find.text('Kirim usulan'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih nama kreatornya dulu ya.'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('validasi: tautan dengar invalid', (tester) async {
    await _pump(
      tester,
      page: const KaryaContributePage(prefillCreditName: 'Dian'),
    );
    await fill(tester, 'Judul lagu', 'Lagu Tua');
    await fill(tester, 'Tautan untuk mendengar (opsional)', 'bukan-url');
    await tester.tap(find.text('Kirim usulan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tautannya belum benar. Contoh: youtube.com/...'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mengerti'));
    await tester.pumpAndSettle();
  });

  testWidgets('sukses kirim usulan lagu', (tester) async {
    final api = await _pump(
      tester,
      page: const KaryaContributePage(prefillCreditName: 'Dian'),
    );
    await fill(tester, 'Judul lagu', 'Lagu Baru');
    await fill(tester, 'Tautan untuk mendengar (opsional)', 'https://youtube.com/watch?v=x');
    await tester.tap(find.text('Kirim usulan'));
    await tester.pumpAndSettle();
    expect(api.bodies, hasLength(1));
    expect(api.bodies.single['kind'], 'new');
    expect(find.text('daftar usulan'), findsOneWidget);
  });

  testWidgets('gagal kirim: error sheet pesan API', (tester) async {
    final api = await _pump(
      tester,
      page: const KaryaContributePage(prefillCreditName: 'Dian'),
    );
    api.failure = KaryaException('Simpan usulan gagal, coba lagi');
    await fill(tester, 'Judul lagu', 'Lagu Baru');
    await fill(tester, 'Tautan untuk mendengar (opsional)', 'https://youtube.com/watch?v=x');
    await tester.tap(find.text('Kirim usulan'));
    // Busy spinner (kontinu) masih jalan selama sheet error terbuka, jadi
    // jangan pumpAndSettle di sini.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(api.bodies, hasLength(1));
    expect(find.text('Simpan usulan gagal, coba lagi'), findsOneWidget);
    await tester.tap(find.text('Mengerti'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Kirim usulan'), findsOneWidget);
  });

  testWidgets('mode edit: header usulkan perbaikan', (tester) async {
    await _pump(
      tester,
      page: const KaryaContributePage(karyaId: 'k1', slug: 'lagu-tua'),
    );
    expect(find.text('Usulkan perbaikan'), findsOneWidget);
    expect(find.text('Kirim usulan'), findsOneWidget);
  });

  testWidgets('mode sampul: header usulkan sampul', (tester) async {
    await _pump(
      tester,
      page: const KaryaContributePage(karyaId: 'k1', slug: 'lagu-tua', coverOnly: true),
    );
    expect(find.text('Usulkan sampul'), findsOneWidget);
    expect(find.textContaining('Pilih gambar, lalu kirim'), findsOneWidget);
  });

  testWidgets('draft lokal dipulihkan saat buka form', (tester) async {
    // path_provider tidak ada di widget test → arahkan root draft ke folder tmp.
    final dir = Directory.systemTemp.createTempSync('karya_draft_test');
    formDraftDocumentsRootOverride = dir;
    addTearDown(() {
      formDraftDocumentsRootOverride = null;
      dir.deleteSync(recursive: true);
    });
    // Cache sesi singleton bisa menyimpan draft dari test sebelumnya.
    await LocalFormDraftStore.instance.remove('karya:new');
    SharedPreferences.setMockInitialValues({
      'tmp_form_draft:v1:karya:new': jsonEncode({
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
        'payload': {
          'title': 'Lagu Tersimpan',
          'year': '2024',
          'kind': 'music',
          'primaryAccessUrl': 'https://youtube.com/watch?v=x',
          'credits': [
            {'name': 'Dian', 'role': 'vocal'},
          ],
        },
      }),
    });
    await _pump(tester);
    expect(find.text('Lagu Tersimpan'), findsOneWidget);
    expect(find.text('Dian'), findsOneWidget);
  });

  Future<void> pumpEdit(WidgetTester tester, KaryaEntry entry) async {
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWith(
          () => _Auth(const AuthStatusState(isAuth: true, userId: 'u1')),
        ),
        karyaApiProvider.overrideWithValue(_FakeKaryaApi()),
        karyaBySlugProvider.overrideWith((_, _) async => entry),
      ],
    );
    addTearDown(container.dispose);
    await container.read(authStatusProvider.future);
    tester.view.physicalSize = const Size(400, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/karya/kontribusi',
      routes: [
        GoRoute(
          path: '/karya/kontribusi',
          builder: (_, _) => KaryaContributePage(
            karyaId: entry.id,
            slug: entry.slug,
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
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
  }

  testWidgets('mode edit: form terisi dari karya yang diedit', (tester) async {
    final entry = KaryaEntry(
      id: 'k1',
      slug: 'lagu-edit',
      title: 'Lagu yang Diperbaiki',
      kind: 'music',
      sambasConnections: [],
      accessLinks: [
        KaryaAccessLink(
          kind: 'watch',
          label: 'Tonton di Sambas',
          url: 'https://youtube.com/watch?v=x',
          isPrimary: true,
        ),
      ],
      credits: [KaryaCredit(role: 'vocal', nameText: 'Udin')],
      excerpts: [],
      updatedAt: DateTime(2024, 1),
    );
    await pumpEdit(tester, entry);
    expect(find.text('Lagu yang Diperbaiki'), findsOneWidget);
    expect(find.text('Udin'), findsOneWidget);
    expect(find.text('Usulkan perbaikan'), findsOneWidget);
  });

  testWidgets('belum login: diarahkan ke halaman login', (tester) async {
    await _pump(
      tester,
      auth: const AuthStatusState(isAuth: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('halaman login'), findsOneWidget);
  });
}
