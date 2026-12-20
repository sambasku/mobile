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

import '../../helpers/l10n_delegates.dart';

const _id = 'jinye-detail-test';
const _authorId = 'u-author';

class _AuthOverride extends AuthStatusNotifier {
  _AuthOverride(this._status);
  final AuthStatusState _status;
  @override
  Future<AuthStatusState> build() async => _status;
}

class _FakeRepo extends JinyeRepository {
  _FakeRepo({this.detail, this.pending}) : super(Dio());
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
  Future<void> unpin(String id) async {}

  @override
  Future<JinyeItem> archive(String id) => getDetail(id);

  @override
  Future<List<JinyeTranslation>> listTranslations(String jinyeId) async =>
      const [];
}

Future<void> pump(
  WidgetTester tester, {
  JinyeItem? item,
  Completer<JinyeItem>? pending,
  AuthStatusState auth = const AuthStatusState(isAuth: false),
}) async {
  final repo = _FakeRepo(detail: item, pending: pending);
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(() => _AuthOverride(auth)),
      jinyeRepositoryProvider.overrideWithValue(repo),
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
  await tester.pump();
}

JinyeItem make({
  String body = 'Halo dari Jinye',
  String? repostOfId,
  String? quoteBody,
  String? askLemma,
  List<JinyeImage> images = const [],
  String status = 'published',
}) =>
    JinyeItem(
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
    );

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
    await pump(tester, item: make(body: '', repostOfId: 'jinye-asal'));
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
    await pump(tester, item: make(body: '', askLemma: 'apam'));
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
    expect(
      find.text('Foto masih dicek sebelum tayang publik'),
      findsOneWidget,
    );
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
}
