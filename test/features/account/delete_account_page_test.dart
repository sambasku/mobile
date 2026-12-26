import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/features/delete_account/presentation/pages/delete_account_page.dart';

import 'account_page_harness.dart';

void main() {
  Future<void> fill(
    WidgetTester tester, {
    String password = '',
    String confirmation = 'HAPUS',
  }) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), password);
    await tester.enterText(fields.at(1), confirmation);
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FButton, l10nId.deleteAccountTitle));
    await tester.pumpAndSettle();
  }

  FakeApi success() => FakeApi([
    (
      200,
      {
        'data': {'message': 'Data pribadi dihapus.'},
      },
    ),
  ]);

  testWidgets('tidak terkirim sebelum HAPUS diketik persis', (tester) async {
    final api = success();
    await pumpAccountPage(tester, page: const DeleteAccountPage(), api: api);

    for (final text in ['', 'hapus', 'HAPU', 'HAPUS ']) {
      await fill(tester, password: 'Rahasia123', confirmation: text);
      await submit(tester);
    }

    expect(api.requests, isEmpty);
  });

  testWidgets('akun tanpa kata sandi: password tidak ikut dikirim', (
    tester,
  ) async {
    final api = success();
    final auth = await pumpAccountPage(
      tester,
      page: const DeleteAccountPage(),
      api: api,
    );

    await fill(tester);
    await submit(tester);

    final request = api.requests.single;
    expect(request.method, 'DELETE');
    expect(request.path, '/api/v1/auth/account');
    expect(request.data, {'confirmation': 'HAPUS'});

    await tester.tap(find.text(l10nId.commonClose));
    await tester.pumpAndSettle();
    expect(auth.logoutCalls, 1);
    expect(find.text('BERANDA'), findsOneWidget);
  });

  const appleReauth = (
    400,
    {
      'success': false,
      'error_code': 'APPLE_REAUTH_REQUIRED',
      'message': 'Konfirmasi dulu',
    },
  );

  testWidgets('akun Apple: konfirmasi ulang, lalu kirim lagi dengan kodenya', (
    tester,
  ) async {
    final api = FakeApi([
      appleReauth,
      (
        200,
        {
          'data': {'message': 'Data pribadi dihapus.'},
        },
      ),
    ]);
    await pumpAccountPage(
      tester,
      page: const DeleteAccountPage(),
      api: api,
      apple: FakeAppleSignIn(code: 'kode-apple'),
    );

    await fill(tester, password: 'Rahasia123');
    await submit(tester);

    expect(api.requests.map((r) => r.data), [
      {'password': 'Rahasia123', 'confirmation': 'HAPUS'},
      {
        'password': 'Rahasia123',
        'confirmation': 'HAPUS',
        'apple_authorization_code': 'kode-apple',
      },
    ]);
    expect(find.text(l10nId.deleteAccountDone), findsOneWidget);
  });

  testWidgets('akun Apple: konfirmasi dibatalkan, akun tidak dihapus', (
    tester,
  ) async {
    final api = FakeApi([appleReauth]);
    final auth = await pumpAccountPage(
      tester,
      page: const DeleteAccountPage(),
      api: api,
    );

    await fill(tester);
    await submit(tester);

    expect(api.requests, hasLength(1));
    expect(find.text(l10nId.deleteAccountAppleReauthCanceled), findsOneWidget);
    expect(auth.logoutCalls, 0);
    await dismissSheet(tester);
  });

  testWidgets('sheet sukses ditutup tanpa tombol tetap mengeluarkan sesi', (
    tester,
  ) async {
    final auth = await pumpAccountPage(
      tester,
      page: const DeleteAccountPage(),
      api: success(),
    );

    await fill(tester);
    await submit(tester);
    await dismissSheet(tester);

    expect(auth.logoutCalls, 1);
    expect(find.text('BERANDA'), findsOneWidget);
  });

  testWidgets('ditolak server: tampilkan pesannya, sesi tetap', (tester) async {
    final auth = await pumpAccountPage(
      tester,
      page: const DeleteAccountPage(),
      api: FakeApi([
        (
          401,
          {
            'success': false,
            'error_code': 'INVALID_CREDENTIALS',
            'message': 'Kata sandi salah',
          },
        ),
      ]),
    );

    await fill(tester, password: 'Salah123');
    await submit(tester);

    expect(find.text('Kata sandi salah'), findsOneWidget);
    expect(auth.logoutCalls, 0);
    await dismissSheet(tester);
  });
}
