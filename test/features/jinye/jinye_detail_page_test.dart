import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_repository.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/pages/jinye_detail_page.dart';
import 'package:sambasku_mobile/shared/widgets/cached_network_image_with_fallback.dart';

import '../../helpers/l10n_delegates.dart';

const _id = 'jinye-detail-test';
const _authorId = 'u-author';
_FakeRepo? _lastRepo;

class _AuthOverride extends AuthStatusNotifier {
  _AuthOverride(this._status);
  final AuthStatusState _status;
  @override
  Future<AuthStatusState> build() async => _status;
}

class _FakeRepo extends JinyeRepository {
  _FakeRepo({
    this.detail,
    this.pending,
    this.quoteError,
    this.repostError,
    this.resolveError,
  }) : super(Dio());
  JinyeItem? detail;
  Completer<JinyeItem>? pending;
  int calls = 0;

  @override
  Future<JinyeItem> getDetail(String id) async {
    calls++;
    final p = pending;
    if (p != null) return p.future;
    final d = detail;
    if (d == null) {
      throw DioException.connectionError(
        requestOptions: RequestOptions(path: '/x'),
        reason: 'mock',
      );
    }
    return d;
  }

  @override
  Future<void> recordView(String id) async {}

  @override
  Future<JinyeItem> pin(String id) => getDetail(id);

  @override
  Future<JinyeItem> archive(String id) => getDetail(id);

  @override
  Future<List<JinyeTranslation>> listTranslations(String jinyeId) async =>
      const [];

  Object? quoteError;
  Object? repostError;
  Object? resolveError;

  final unpinCalls = <String>[];
  final unarchiveCalls = <String>[];
  final updateBodyCalls = <(String, String)>[];
  final repostCalls = <String>[];
  final quoteCalls = <(String, String)>[];
  final createTranslationCalls = <(String, String)>[];
  final resolveTranslationCalls = <(String, String)>[];
  final promoteAskAnswerCalls = <(String, String, String?)>[];
  JinyeEditHistory? history;

  @override
  Future<void> promoteAskAnswer({
    required String jinyeId,
    required String commentId,
    String? body,
  }) async {
    promoteAskAnswerCalls.add((jinyeId, commentId, body));
  }

  @override
  Future<void> unpin(String id) async {
    unpinCalls.add(id);
  }

  @override
  Future<JinyeItem> unarchive(String id) async {
    unarchiveCalls.add(id);
    return getDetail(id);
  }

  @override
  Future<JinyeItem> updateBody({
    required String id,
    required String body,
  }) async {
    updateBodyCalls.add((id, body));
    return getDetail(id);
  }

  @override
  Future<JinyeItem> repost(String id) async {
    if (repostError != null) throw repostError!;
    repostCalls.add(id);
    return getDetail(id);
  }

  @override
  Future<JinyeItem> quote({
    required String id,
    required String quoteBody,
  }) async {
    if (quoteError != null) throw quoteError!;
    quoteCalls.add((id, quoteBody));
    return JinyeItem(
      id: 'q-$_id',
      userId: 'u-lain',
      body: quoteBody,
      status: 'published',
      createdAt: DateTime.utc(2026, 6, 2),
      username: 'sari',
      displayName: 'Sari',
    );
  }

  @override
  Future<JinyeTranslation> createTranslation({
    required String jinyeId,
    required String body,
  }) async {
    createTranslationCalls.add((jinyeId, body));
    return JinyeTranslation(
      id: 'tr-$_id',
      reff: 'jinye',
      reffId: jinyeId,
      body: body,
      status: 'pending',
      translatorId: 'u-lain',
    );
  }

  @override
  Future<JinyeTranslation> resolveTranslation({
    required String translationId,
    required String action,
  }) async {
    if (resolveError != null) throw resolveError!;
    resolveTranslationCalls.add((translationId, action));
    return JinyeTranslation(
      id: translationId,
      reff: 'jinye',
      reffId: _id,
      body: 'Terjemahan uji',
      status: action == 'approve' ? 'accepted' : 'rejected',
      translatorId: 'u-lain',
    );
  }

  @override
  Future<JinyeEditHistory> editHistory(String id) async =>
      history ??
      JinyeEditHistory(
        currentBody: 'Teks baru',
        isEdited: true,
        revisions: [
          JinyeEditRevision(
            body: 'Teks lama',
            editorId: _authorId,
            createdAt: '2026-06-02T00:00:00Z',
          ),
        ],
      );
}

Future<void> pump(
  WidgetTester tester, {
  JinyeItem? item,
  Completer<JinyeItem>? pending,
  AuthStatusState auth = const AuthStatusState(isAuth: false),
  List<JinyeTranslation> translations = const [],
  JinyeEditHistory? history,
  Object? quoteError,
  Object? repostError,
  Object? resolveError,
}) async {
  final repo = _FakeRepo(
    detail: item,
    pending: pending,
    quoteError: quoteError,
    repostError: repostError,
    resolveError: resolveError,
  )..history = history;
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(() => _AuthOverride(auth)),
      jinyeRepositoryProvider.overrideWithValue(repo),
      jinyeTranslationsProvider(_id).overrideWith((ref) => translations),
    ],
  );
  addTearDown(container.dispose);
  final router = GoRouter(
    initialLocation: '/jinye/$_id',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('awal')),
      ),
      GoRoute(
        path: '/jinye/:id',
        builder: (_, state) => JinyeDetailPage(id: state.pathParameters['id']!),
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
  await tester.pump();
  _lastRepo = repo;
}

JinyeItem make({
  String body = 'Halo dari Jinye',
  String? repostOfId,
  String? quoteBody,
  String? askLemma,
  List<JinyeImage> images = const [],
  String status = 'published',
  bool isEdited = false,
  bool isPinned = false,
  List<JinyeAskAnswer> answers = const [],
}) => JinyeItem(
  id: _id,
  userId: _authorId,
  body: body,
  status: status,
  createdAt: DateTime.utc(2026, 6, 1),
  username: 'budi',
  displayName: 'Budi',
  images: images,
  repostOfId: repostOfId,
  quoteBody: quoteBody,
  askLemma: askLemma,
  answers: answers,
  isEdited: isEdited,
  isPinned: isPinned,
);

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _dismissErrorSheet(WidgetTester tester) async {
  final ok = find.text('Mengerti');
  await tester.ensureVisible(ok);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(ok);
  // Jangan pumpAndSettle: busy spinner bisa hidup sampai sheet selesai.
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  testWidgets('loading -> data', (tester) async {
    final completer = Completer<JinyeItem>();
    await pump(tester, pending: completer);
    await tester.pump();
    // Loading state: teks skeleton placeholder (Skeletonizer pakai bone
    // replacement, tipe aslinya tak selalu terlihat).
    expect(find.text('xxxxxxxx'), findsOneWidget);
    completer.complete(make());
    await tester.pumpAndSettle();
    expect(find.text('xxxxxxxx'), findsNothing);
    expect(find.text('Halo dari Jinye'), findsOneWidget);
    expect(find.text('Budi'), findsOneWidget);
    expect(find.text('@budi'), findsOneWidget);
  });

  testWidgets('error + retry', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat Jinye'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat Jinye'), findsOneWidget);
  });

  testWidgets('header owner: label Jiku + menu', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jiku'), findsOneWidget);
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('header pengunjung login: menu aksi', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jinye'), findsOneWidget);
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('repost polos: label tampil', (tester) async {
    await pump(
      tester,
      item: make(body: '', repostOfId: 'jinye-asal'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Membagikan ulang'), findsOneWidget);
  });

  testWidgets('quote: caption tampil', (tester) async {
    await pump(
      tester,
      item: make(quoteBody: 'kutipan jinye asal', repostOfId: 'jinye-asal'),
    );
    await tester.pumpAndSettle();
    expect(find.text('kutipan jinye asal'), findsOneWidget);
    expect(find.text('Membagikan ulang'), findsNothing);
  });

  testWidgets('ask: lemma pertanyaan tampil', (tester) async {
    await pump(
      tester,
      item: make(body: '', askLemma: 'apam'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('apam'), findsWidgets);
  });

  testWidgets('foto pending: banner review', (tester) async {
    await pump(
      tester,
      item: make(
        images: [const JinyeImage(publicUrl: '', status: 'pending_review')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Foto masih dicek sebelum tayang publik'), findsOneWidget);
  });

  testWidgets('draft kosong: strip', (tester) async {
    await pump(tester, item: make(body: ''));
    await tester.pumpAndSettle();
    expect(find.text('-'), findsOneWidget);
  });

  testWidgets('owner: menu sematkan -> pin sukses', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Sematkan di profil'), findsOneWidget);
    await tester.tap(find.text('Sematkan di profil'));
    await tester.pumpAndSettle();
    expect(find.text('Jinye disematkan di profil'), findsOneWidget);
  });

  testWidgets('owner: menu arsipkan -> arsip sukses', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arsipkan'));
    await tester.pumpAndSettle();
    expect(find.text('Jinye diarsipkan'), findsOneWidget);
  });

  testWidgets('pengunjung: menu repost/kutip + batal', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Bagikan ulang'), findsOneWidget);
    expect(find.text('Kutip'), findsOneWidget);
    expect(find.text('Sematkan di profil'), findsNothing);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Bagikan ulang'), findsNothing);
  });

  testWidgets('owner arsip: menu pulihkan tampil', (tester) async {
    await pump(
      tester,
      item: make(status: 'archived'),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Pulihkan'), findsOneWidget);
    expect(find.text('Sematkan di profil'), findsNothing);
  });

  testWidgets('owner arsip: pulihkan sukses', (tester) async {
    await pump(
      tester,
      item: make(status: 'archived'),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pulihkan'));
    await tester.pumpAndSettle();
    expect(find.text('Jinye dipulihkan'), findsOneWidget);
  });

  testWidgets('owner pinned: menu lepas sematan -> unpin', (tester) async {
    await pump(
      tester,
      item: make(isPinned: true),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Lepas dari profil'), findsOneWidget);
    await tester.tap(find.text('Lepas dari profil'));
    await tester.pumpAndSettle();
    expect(find.text('Pin Jinye dilepas'), findsOneWidget);
  });

  testWidgets('owner: sunting teks via menu', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Sunting'), findsOneWidget);
    await tester.tap(find.text('Sunting'));
    await tester.pumpAndSettle();
    expect(find.text('Sunting Jinye'), findsOneWidget);

    final field = find.byType(FTextField).first;
    await tester.enterText(field, 'Halo sudah disunting');
    await tester.pump();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Jinye diperbarui'), findsOneWidget);
  });

  testWidgets('owner edited: riwayat sunting tampil revisi lama', (
    tester,
  ) async {
    await pump(
      tester,
      item: make(isEdited: true),
      auth: const AuthStatusState(isAuth: true, userId: _authorId),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat sunting'), findsOneWidget);
    await tester.tap(find.text('Riwayat sunting'));
    await tester.pumpAndSettle();
    expect(find.text('Teks lama'), findsOneWidget);
  });

  testWidgets('pengunjung: bagikan ulang sukses', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagikan ulang'));
    await tester.pumpAndSettle();
    expect(find.text('Jinye dibagikan ulang'), findsOneWidget);
  });

  testWidgets('pengunjung: kutip -> kirim kutipan sukses', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kutip'));
    await tester.pumpAndSettle();
    expect(find.text('Kutip Jinye'), findsOneWidget);
    expect(find.text('Kirim kutipan'), findsOneWidget);

    final field = find.byType(FTextField).first;
    await tester.enterText(field, 'Setuju banget');
    await tester.pump();
    await tester.tap(find.text('Kirim kutipan'));
    await tester.pumpAndSettle();
    expect(find.text('Kutipan terkirim'), findsOneWidget);
  });

  testWidgets('pengunjung: usul terjemahan sukses', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    expect(find.text('Usul terjemahan'), findsOneWidget);
    await tester.tap(find.text('Usul terjemahan'));
    await tester.pumpAndSettle();
    expect(find.text('Terjemahan Indonesia'), findsOneWidget);

    final field = find.byType(FTextField).first;
    await tester.enterText(field, 'Halo dari Jinye artinya salam');
    await tester.pump();
    await tester.tap(find.text('Kirim usulan'));
    await tester.pumpAndSettle();
    expect(find.text('Usulan terjemahan terkirim'), findsOneWidget);
  });

  testWidgets('verifier: blok terjemahan pending bisa diterima', (
    tester,
  ) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain', role: 'root'),
      translations: [
        const JinyeTranslation(
          id: 'tr-1',
          reff: 'jinye',
          reffId: _id,
          body: 'Terjemahan diterima sudah',
          status: 'accepted',
          translatorId: 'u-sarjono',
        ),
        const JinyeTranslation(
          id: 'tr-2',
          reff: 'jinye',
          reffId: _id,
          body: 'Salam dari Jinye',
          status: 'pending',
          translatorId: 'u-lain',
          sourceBody: 'Halo dari Jinye',
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Terjemahan diterima sudah'), findsOneWidget);
    expect(find.text('Menunggu persetujuan'), findsOneWidget);
    expect(find.text('Teks sumber'), findsOneWidget);
    expect(find.text('Terima'), findsOneWidget);
    expect(find.text('Tolak'), findsOneWidget);

    await tester.tap(find.text('Terima'));
    await tester.pumpAndSettle();
    expect(find.text('Terjemahan diterima'), findsOneWidget);
  });

  testWidgets('bukan verifier: pending tersembunyi, accepted tampil', (
    tester,
  ) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
      translations: [
        const JinyeTranslation(
          id: 'tr-1',
          reff: 'jinye',
          reffId: _id,
          body: 'Terjemahan diterima sudah',
          status: 'accepted',
          translatorId: 'u-sarjono',
        ),
        const JinyeTranslation(
          id: 'tr-2',
          reff: 'jinye',
          reffId: _id,
          body: 'Salam dari Jinye',
          status: 'pending',
          translatorId: 'u-lain',
        ),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Terjemahan diterima sudah'), findsOneWidget);
    expect(find.text('Menunggu persetujuan'), findsNothing);
    expect(find.text('Terima'), findsNothing);
  });

  testWidgets('pengunjung: kutip gagal -> sheet error', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
      quoteError: Exception('boom'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kutip'));
    await tester.pumpAndSettle();

    final field = find.byType(FTextField).first;
    await tester.enterText(field, 'Setuju banget');
    await tester.pump();
    await tester.tap(find.text('Kirim kutipan'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal mengutip Jinye'), findsOneWidget);
    await _dismissErrorSheet(tester);
  });

  testWidgets('pengunjung: repost gagal -> sheet error', (tester) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
      repostError: Exception('boom'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(FLucideIcons.ellipsisVertical));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagikan ulang'));
    await tester.pumpAndSettle();
    expect(find.text('Gagal membagikan ulang'), findsOneWidget);
    await _dismissErrorSheet(tester);
  });

  testWidgets('verifier: terima terjemahan gagal -> sheet error', (
    tester,
  ) async {
    await pump(
      tester,
      item: make(),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain', role: 'root'),
      resolveError: Exception('boom'),
      translations: const [
        JinyeTranslation(
          id: 'tr-2',
          reff: 'jinye',
          reffId: _id,
          body: 'Salam dari Jinye',
          status: 'pending',
          translatorId: 'u-lain',
        ),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terima'));
    final errorText = find.text('Gagal memproses terjemahan');
    await _pumpUntilFound(tester, errorText);
    expect(errorText, findsOneWidget);
    await _dismissErrorSheet(tester);
  });

  testWidgets('foto terbit: baris foto tampil', (tester) async {
    await pump(
      tester,
      item: make(
        images: [
          const JinyeImage(
            publicUrl: 'https://contoh.invalid/foto-a.jpg',
            status: 'published',
          ),
          const JinyeImage(
            publicUrl: 'https://contoh.invalid/foto-b.jpg',
            status: 'published',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CachedNetworkImageWithFallback), findsNWidgets(2));
  });

  testWidgets('swipe kanan pop ke halaman awal', (tester) async {
    await pump(tester, item: make());
    await tester.pumpAndSettle();
    expect(find.text('Halo dari Jinye'), findsOneWidget);
    await tester.fling(
      find.text('Halo dari Jinye'),
      const Offset(300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('awal'), findsOneWidget);
    expect(find.text('Halo dari Jinye'), findsNothing);
  });

  testWidgets('swipe kiri tidak pop detail', (tester) async {
    await pump(tester, item: make());
    await tester.pumpAndSettle();
    await tester.fling(
      find.text('Halo dari Jinye'),
      const Offset(-300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Halo dari Jinye'), findsOneWidget);
    expect(find.text('awal'), findsNothing);
  });

  testWidgets('drag vertikal tidak pop detail', (tester) async {
    await pump(tester, item: make());
    await tester.pumpAndSettle();
    await tester.drag(find.text('Halo dari Jinye'), const Offset(6, -220));
    await tester.pumpAndSettle();
    expect(find.text('Halo dari Jinye'), findsOneWidget);
  });

  testWidgets('swipe kanan dari stack circle kembali ke circle', (
    tester,
  ) async {
    final repo = _FakeRepo(detail: make());
    final container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWith(
          () => _AuthOverride(const AuthStatusState(isAuth: false)),
        ),
        jinyeRepositoryProvider.overrideWithValue(repo),
        jinyeTranslationsProvider(_id).overrideWith((ref) => const []),
      ],
    );
    addTearDown(container.dispose);
    final router = GoRouter(
      initialLocation: '/circle',
      routes: [
        GoRoute(
          path: '/circle',
          builder: (_, _) => const Scaffold(body: Text('circle-bawah')),
        ),
        GoRoute(
          path: '/jinye/:id',
          builder: (_, state) =>
              JinyeDetailPage(id: state.pathParameters['id']!),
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
    router.push('/jinye/$_id');
    await tester.pumpAndSettle();
    expect(find.text('Halo dari Jinye'), findsOneWidget);
    await tester.fling(
      find.text('Halo dari Jinye'),
      const Offset(300, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('circle-bawah'), findsOneWidget);
    expect(find.text('Halo dari Jinye'), findsNothing);
  });

  testWidgets('verifikator promote jawaban pending setelah sunting', (
    tester,
  ) async {
    await pump(
      tester,
      item: make(
        body: '',
        askLemma: 'apam',
        answers: const [
          JinyeAskAnswer(
            commentId: 'c-ask',
            body: 'kue',
            wordId: 'w1',
            meaningId: 'm1',
            verified: false,
            rejected: false,
            displayName: 'Siti',
          ),
        ],
      ),
      auth: const AuthStatusState(
        isAuth: true,
        userId: 'u-lain',
        role: 'editor',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi'), findsOneWidget);
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(FTextField), 'kue basah');
    await tester.pump();
    await tester.tap(find.text('Jadikan terverifikasi'));
    await tester.pumpAndSettle();
    expect(_lastRepo!.promoteAskAnswerCalls, [
      ('jinye-detail-test', 'c-ask', 'kue basah'),
    ]);
  });

  testWidgets('bukan verifikator tidak melihat tombol promote', (tester) async {
    await pump(
      tester,
      item: make(
        body: '',
        askLemma: 'apam',
        answers: const [
          JinyeAskAnswer(
            commentId: 'c-ask',
            body: 'kue',
            wordId: 'w1',
            meaningId: 'm1',
            verified: false,
            rejected: false,
            displayName: 'Siti',
          ),
        ],
      ),
      auth: const AuthStatusState(isAuth: true, userId: 'u-lain'),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Siti: kue'), findsOneWidget);
    expect(find.text('Verifikasi'), findsNothing);
  });
}
