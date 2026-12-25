import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/features/auth/data/providers/auth_data_providers.dart';
import 'package:sambasku_mobile/features/auth/domain/ports/apple_sign_in_port.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';

final l10nId = AppLocalizationsId();

typedef FakeReply = (int status, Map<String, dynamic> body);

/// Menjawab permintaan berurutan dengan [replies], dan mencatat isinya.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.replies);

  final List<FakeReply> replies;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = replies[requests.length - 1];
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeAppleSignIn implements AppleSignInPort {
  FakeAppleSignIn({this.code});

  final String? code;

  @override
  Future<AppleSignInCredential?> authenticate() => throw UnimplementedError();

  @override
  Future<String?> requestAuthorizationCode() async => code;
}

class FakeAuthStatus extends AuthStatusNotifier {
  int logoutCalls = 0;

  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, username: 'budi');

  @override
  Future<void> logout() async {
    logoutCalls++;
    state = const AsyncData(AuthStatusState());
  }
}

/// Menutup sheet lewat area gelap di atasnya. Tes yang berakhir di sheet error
/// wajib menutupnya karena `showAppErrorSheet` hanya membuka satu sheet global.
Future<void> dismissSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(400, 10));
  await tester.pumpAndSettle();
}

/// Memasang [page] dengan rute `/` dan `/login` sebagai tujuan sesudahnya.
Future<FakeAuthStatus> pumpAccountPage(
  WidgetTester tester, {
  required Widget page,
  required FakeApi api,
  FakeAppleSignIn? apple,
}) async {
  final auth = FakeAuthStatus();
  final router = GoRouter(
    initialLocation: '/page',
    routes: [
      GoRoute(path: '/page', builder: (_, _) => page),
      GoRoute(path: '/', builder: (_, _) => const Text('BERANDA')),
      GoRoute(path: '/login', builder: (_, _) => const Text('LOGIN')),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        dioProvider.overrideWithValue(
          Dio(BaseOptions(baseUrl: 'https://api.test'))
            ..httpClientAdapter = api,
        ),
        authStatusProvider.overrideWith(() => auth),
        appleSignInPortProvider.overrideWithValue(apple ?? FakeAppleSignIn()),
      ],
      child: MaterialApp.router(
        locale: const Locale('id'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (_, child) =>
            FTheme(data: FTheme.neutral.light.touch, child: child!),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return auth;
}
