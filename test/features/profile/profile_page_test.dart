import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:forui/forui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sambasku_mobile/core/network/auth_token_storage.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_providers.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/core/network/failover/api_host_resolver.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/services/analytics_service.dart';
import 'package:sambasku_mobile/features/auth/data/providers/auth_data_providers.dart';
import 'package:sambasku_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:sambasku_mobile/features/auth/domain/failures/auth_failure.dart';
import 'package:sambasku_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:sambasku_mobile/features/notification/data/providers/notification_data_providers.dart';
import 'package:sambasku_mobile/features/notification/domain/entities/inbox_notification_page.dart';
import 'package:sambasku_mobile/features/notification/domain/failures/notification_failure.dart';
import 'package:sambasku_mobile/features/notification/domain/repositories/notification_repository.dart';
import 'package:sambasku_mobile/core/widgets/shell_orientation.dart';
import 'package:sambasku_mobile/features/jinye/jinye_router.dart';
import 'package:sambasku_mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/features/user_profile/presentation/providers/user_profile_providers.dart';
import 'package:sambasku_mobile/shared/widgets/profile_identity_header.dart';
import 'package:sambasku_mobile/shared/widgets/user_avatar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

const _profile = PublicProfile(
  username: 'budi',
  displayName: 'Budi',
  role: 'reviewer',
  isVerifier: true,
  bio: 'Bio percobaan',
  joinedAt: '2026-08-01T00:00:00.000Z',
  contributionsApproved: 2,
  wordsApproved: 1,
  correctionsApproved: 1,
  verificationsDone: 5,
  commentsPublished: 1,
);

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<Either<AuthFailure, AuthSession>> login({
    required String email,
    required String password,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithGoogle({
    required String idToken,
    List<({String documentType, String documentVersion})>? consents,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithGithub({
    required String code,
    required String redirectUri,
    String? codeVerifier,
    List<({String documentType, String documentVersion})>? consents,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithApple({
    required String identityToken,
    String? givenName,
    String? familyName,
    List<({String documentType, String documentVersion})>? consents,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, void>> register({
    required String name,
    required String email,
    String? phone,
    required String password,
    required String confirmPassword,
    required List<({String documentType, String documentVersion})> consents,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, void>> logout() async => Either.right(null);

  @override
  Future<Either<AuthFailure, AuthSession>> verifyEmail({
    required String email,
    required String code,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, void>> resendOtp({required String email}) async =>
      Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, String>> forgotPassword({
    required String email,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));

  @override
  Future<Either<AuthFailure, String>> resetPassword({
    String? token,
    String? email,
    String? code,
    required String newPassword,
  }) async => Either.left(const AuthFailure('tidak dipakai pada test ini'));
}

class _FakeNotificationRepository implements NotificationRepository {
  @override
  Future<Either<NotificationFailure, InboxNotificationPage>> listMine({
    int limit = 20,
    String? cursor,
  }) async => Either.right(const InboxNotificationPage(items: []));

  @override
  Future<Either<NotificationFailure, int>> unreadCount() async =>
      Either.right(0);

  @override
  Future<Either<NotificationFailure, bool>> markRead(String id) async =>
      Either.right(false);

  @override
  Future<Either<NotificationFailure, int>> markAllRead() async =>
      Either.right(0);
}

/// Repository Bejelujor palsu: tes profil tidak membuka sqflite.
class _FakeBejelujorRepository implements BejelujorRepository {
  _FakeBejelujorRepository(this.pending);

  final int pending;

  @override
  Future<int> countPendingOps({String? treeId}) async => pending;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

/// Jangan biarkan Dio menjadwalkan connectTimeout (pending Timer di tes).
class _ThrowingAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => throw DioException.connectionError(
    requestOptions: options,
    reason: 'mock offline',
  );

  @override
  void close({bool force = false}) {}
}

/// Widget test Profile (mobile-base-stack Section 10): status login vs
/// tamu menentukan tombol "Keluar" / "Masuk / Login", dan logout berfungsi.
void main() {
  setUp(AnalyticsService.debugReset);
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'SambasKu',
      packageName: 'id.sambasku.mobile',
      version: '0.1.0',
      buildNumber: '42',
      buildSignature: '',
    );
  });
  tearDown(AnalyticsService.debugReset);

  Future<void> pumpProfile(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    Map<String, String> secure = const {},
    // ponytail: List<Object> + cast dynamic karena Override tidak diekspor
    // publik dari package:flutter_riverpod (hanya lewat riverpod/misc.dart).
    List<Object> extraOverrides = const [],
    int pendingBejelujorOps = 0,
  }) async {
    // Viewport default 800x600: tile Notifikasi + menu tema mendorong
    // Keluar ke luar cacheExtent. Scrollable.first lalu kena nested
    // FSelectMenuTile, bukan ListView halaman.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(prefs);
    FlutterSecureStorage.setMockInitialValues(secure);
    final throwingDio = Dio()..httpClientAdapter = _ThrowingAdapter();
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const ProfilePage()),
        GoRoute(
          path: '/login',
          builder: (context, state) => const Text('halaman login'),
        ),
        GoRoute(
          name: 'UserProfileRouter.profile',
          path: '/u/:username',
          builder: (context, state) =>
              Text('profil publik ${state.pathParameters['username']}'),
        ),
        GoRoute(
          path: JinyeRouter.create.path,
          builder: (context, state) => const Text('halaman buat jinye'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(throwingDio),
          authTokenStorageProvider.overrideWithValue(AuthTokenStorage()),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          notificationRepositoryProvider.overrideWithValue(
            _FakeNotificationRepository(),
          ),
          bejelujorRepositoryProvider.overrideWith(
            (ref) async => _FakeBejelujorRepository(pendingBejelujorOps),
          ),
          ...extraOverrides.cast<dynamic>(),
        ],
        child: MaterialApp.router(
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...FLocalizations.localizationsDelegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          routerConfig: router,
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
    // authStatus sync lewat Dio (timer 0) - butuh pump berdurasi.
    // Jangan pumpAndSettle: FSelectMenuTile tema menyimpan timer/animation.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets(
    'tamu - menampilkan ajakan masuk dan daftar tanpa tombol Keluar',
    (tester) async {
      await pumpProfile(tester);

      expect(find.text('Belum masuk'), findsOneWidget);
      expect(find.text('Masuk / Login'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Keluar'), findsNothing);
    },
  );

  testWidgets(
    'sudah login - header ringkas: avatar, nama (buka profil publik), tanpa bio/stat/edit',
    (tester) async {
      await pumpProfile(
        tester,
        prefs: {
          'isAuth': true,
          'sessionUsername': 'budi',
          'sessionRole': 'reviewer',
        },
        secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
        extraOverrides: [
          publicProfileProvider('budi').overrideWith((ref) async => _profile),
        ],
      );

      // Nama di header identitas + judul bar ProfileHeroShell (Opacity).
      final name = find.descendant(
        of: find.byType(ProfileIdentityHeader),
        matching: find.text('budi'),
      );
      expect(name, findsOneWidget);
      expect(find.text('budi'), findsOneWidget);
      expect(find.text('@budi'), findsNothing);
      expect(find.text('Bio percobaan'), findsNothing);
      expect(find.textContaining('usul kata'), findsNothing);
      expect(find.text('Lihat profil publik'), findsNothing);
      expect(find.byTooltip('Edit profil'), findsNothing);
      expect(find.byIcon(FLucideIcons.messageCircle), findsNothing);
      expect(find.byIcon(FLucideIcons.archive), findsNothing);
      expect(find.byIcon(FLucideIcons.pencil), findsNothing);

      // Layout center: avatar hero tepat di tengah lebar layar,
      // nama rata tengah di bawahnya.
      final avatar = find.byType(UserAvatar);
      expect(
        tester.getSize(avatar).width,
        ProfileIdentityHeader.avatarSizeHero,
      );
      final screenCenter = tester.view.physicalSize.width / 2;
      expect(tester.getCenter(avatar).dx, closeTo(screenCenter, 1));
      expect(
        tester.getTopLeft(name).dy,
        greaterThan(tester.getBottomLeft(avatar).dy),
        reason: 'nama ada di bawah avatar, bukan di sampingnya',
      );

      // Tap nama -> buka halaman profil publik.
      await tester.tap(name);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('profil publik budi'), findsOneWidget);
    },
  );

  testWidgets('sudah login - tombol Keluar tampil dan logout ke /login', (
    tester,
  ) async {
    // getIsAuth() = prefs isAuth + access token di secure storage.
    await pumpProfile(
      tester,
      prefs: {
        'isAuth': true,
        'sessionUsername': 'budi',
        'sessionRole': 'contributor',
      },
      secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
    );

    expect(
      find.descendant(
        of: find.byType(ProfileIdentityHeader),
        matching: find.text('budi'),
      ),
      findsOneWidget,
    );
    expect(find.text('Area Verifikator'), findsNothing);
    expect(find.text('Masuk / Login'), findsNothing);
    expect(find.text('Daftar'), findsNothing);
    expect(find.text('Keluar'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pump();
    // Forui FTappable: pressedEnter/Exit = Future.delayed 100ms.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('halaman login'), findsOneWidget);
    expect(find.text('Keluar'), findsNothing);
  });

  testWidgets(
    'sudah login - logout dengan perubahan belum terkirim minta konfirmasi dulu',
    (tester) async {
      await pumpProfile(
        tester,
        prefs: {
          'isAuth': true,
          'sessionUsername': 'budi',
          'sessionRole': 'contributor',
        },
        secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
        pendingBejelujorOps: 2,
      );

      await tester.tap(find.text('Keluar'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Ada perubahan belum terkirim'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('halaman login'), findsNothing);
      expect(find.text('Keluar'), findsOneWidget);
    },
  );

  testWidgets(
    'sudah login - Tetap logout di konfirmasi tetap keluar ke /login',
    (tester) async {
      await pumpProfile(
        tester,
        prefs: {
          'isAuth': true,
          'sessionUsername': 'budi',
          'sessionRole': 'contributor',
        },
        secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
        pendingBejelujorOps: 2,
      );

      await tester.tap(find.text('Keluar'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Tetap logout'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('halaman login'), findsOneWidget);
    },
  );

  testWidgets('sudah login - verifikator hanya punya satu centang (di nama)', (
    tester,
  ) async {
    await pumpProfile(
      tester,
      prefs: {
        'isAuth': true,
        'sessionUsername': 'budi',
        'sessionRole': 'reviewer',
      },
      secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
      extraOverrides: [
        publicProfileProvider('budi').overrideWith((ref) async => _profile),
      ],
    );

    // Nama dapat centang via PublicAccountName; baris "Bergabung" tidak tampil di tab.
    expect(find.byIcon(FLucideIcons.badgeCheck), findsOneWidget);
    expect(find.textContaining('Bergabung'), findsNothing);
  });

  testWidgets('sudah login - tile Vote dan Komentar membuka route', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      'isAuth': true,
      'sessionUsername': 'budi',
      'sessionRole': 'contributor',
    });
    FlutterSecureStorage.setMockInitialValues({
      'accessToken': 'test-access',
      'refreshToken': 'test-refresh',
    });

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const ProfilePage()),
        GoRoute(
          path: '/votes',
          builder: (context, state) => const Text('halaman vote'),
        ),
        GoRoute(
          path: '/comments',
          builder: (context, state) => const Text('halaman komentar'),
        ),
        GoRoute(path: '/login', builder: (context, state) => const SizedBox()),
        GoRoute(
          path: '/contributions',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/bookmarks',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/report-bug',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/notifications',
          builder: (context, state) => const SizedBox(),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(
            Dio()..httpClientAdapter = _ThrowingAdapter(),
          ),
          authTokenStorageProvider.overrideWithValue(AuthTokenStorage()),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          notificationRepositoryProvider.overrideWithValue(
            _FakeNotificationRepository(),
          ),
        ],
        child: MaterialApp.router(
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...FLocalizations.localizationsDelegates,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          routerConfig: router,
          builder: (context, child) =>
              FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Vote'), findsOneWidget);
    await tester.ensureVisible(find.text('Vote'));
    await tester.tap(find.text('Vote'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('halaman vote'), findsOneWidget);
    expect(find.textContaining('segera hadir'), findsNothing);

    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.ensureVisible(find.text('Komentar'));
    await tester.tap(find.text('Komentar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('halaman komentar'), findsOneWidget);
  });

  testWidgets('scroll tidak memicu fetch ulang header profil', (tester) async {
    // Regresi: header dulu anak ListView lazy. Begitu tergulir keluar
    // cacheExtent, widget di-dispose, provider autoDispose mati, dan API
    // dipanggil lagi tiap balik scroll. Sekarang header harus tetap
    // mounted - jumlah fetch tidak bertambah setelah scroll.
    //
    // Viewport sengaja pendek: dengan layar tinggi semua konten muat dan
    // ListView lama pun tidak pernah men-dispose header, jadi bug tidak
    // terdeteksi.
    var fetches = 0;
    await pumpProfile(
      tester,
      prefs: {
        'isAuth': true,
        'sessionUsername': 'budi',
        'sessionRole': 'contributor',
      },
      secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
      extraOverrides: [
        publicProfileProvider('budi').overrideWith((ref) async {
          fetches++;
          return _profile;
        }),
      ],
    );
    final afterFirstLoad = fetches;

    // Pendekkan viewport SETELAH pump: `pumpProfile` menyetel 800x2400, dan
    // dengan layar tinggi semua konten muat sehingga sliver tidak pernah
    // men-dispose header - bug tidak terdeteksi.
    tester.view.physicalSize = const Size(800, 700);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // jumpTo, bukan drag: drag ke atas lalu balik melewati tepi atas
    // memicu RefreshIndicator sungguhan, jadi yang terukur bukan bug ini.
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 300));
    position.jumpTo(0);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));

    expect(fetches, afterFirstLoad, reason: 'header tetap mounted saat scroll');
  });

  testWidgets('landscape: header profil di panel kiri, menu simple di panel kanan', (
    tester,
  ) async {
    await pumpProfile(tester);
    // pumpProfile mengunci surface portrait; putar setelahnya.
    tester.view.physicalSize = const Size(1024, 768);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();

    final header = tester.getRect(find.byType(ProfileIdentityHeader));
    final menu = tester.getRect(find.text('Pengaturan').first);
    expect(menu.left, greaterThan(header.right));
    // Cover mengikuti lebar panel, bukan lebar layar (1024).
    expect(header.width, lessThan(600));
    expect(find.byType(FullHeightSideLine), findsOneWidget);
  });

  testWidgets('label versi tampil paling bawah profil', (tester) async {
    await pumpProfile(tester);

    await tester.ensureVisible(find.text('v0.1.0(42)'));
    expect(find.text('v0.1.0(42)'), findsOneWidget);
  });

  testWidgets('tile Server tampil & membuka sheet saat ada host cadangan', (
    tester,
  ) async {
    ApiHostResolver.instance.configure(
      primaryHost: 'https://api.sambasku.com',
      fallbackHosts: const [
        'https://deno.sambasku.com',
        'https://render.sambasku.com',
      ],
    );
    addTearDown(
      () => ApiHostResolver.instance.configure(
        primaryHost: 'https://only.test',
        fallbackHosts: const [],
      ),
    );

    await pumpProfile(tester);
    await tester.ensureVisible(find.text('Server'));

    await tester.tap(find.text('Server'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih Server'), findsOneWidget);
    expect(find.text('Ping'), findsOneWidget);
  });

  testWidgets('tamu - shortcut buat Jinye tidak tampil', (tester) async {
    await pumpProfile(tester);

    expect(find.text('Agek mikerkan ape insanak'), findsNothing);
  });

  testWidgets(
    'sudah login - shortcut buat Jinye tampil dan membuka halaman buat Jinye',
    (tester) async {
      await pumpProfile(
        tester,
        prefs: {
          'isAuth': true,
          'sessionUsername': 'budi',
          'sessionRole': 'reviewer',
        },
        secure: {'accessToken': 'test-access', 'refreshToken': 'test-refresh'},
        extraOverrides: [
          publicProfileProvider('budi').overrideWith((ref) async => _profile),
        ],
      );

      final cta = find.text('Agek mikerkan ape insanak');
      expect(cta, findsOneWidget);

      await tester.tap(cta);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('halaman buat jinye'), findsOneWidget);
    },
  );
}
