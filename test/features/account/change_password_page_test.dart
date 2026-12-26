import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/change_password/presentation/pages/change_password_page.dart';

import 'account_page_harness.dart';

void main() {
  Future<void> fill(
    WidgetTester tester, {
    String old = 'Lama12345',
    String next = 'Baru12345',
    String? confirm,
  }) async {
    final fields = find.byType(EditableText);
    await tester.enterText(fields.at(0), old);
    await tester.enterText(fields.at(1), next);
    await tester.enterText(fields.at(2), confirm ?? next);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text(l10nId.passwordSave));
    await tester.pumpAndSettle();
  }

  FakeApi success() => FakeApi([
    (
      200,
      {
        'data': {'message': 'Password berhasil diubah.'},
      },
    ),
  ]);

  testWidgets('isian yang belum sah tidak terkirim', (tester) async {
    final api = success();
    await pumpAccountPage(tester, page: const ChangePasswordPage(), api: api);

    await fill(tester, old: '');
    await save(tester);
    await fill(tester, next: 'Ab1');
    await save(tester);
    await fill(tester, next: 'tanpaangka');
    await save(tester);
    await fill(tester, next: '1234567890');
    await save(tester);
    await fill(tester, next: 'Lama12345');
    await save(tester);
    await fill(tester, confirm: 'Beda12345');
    await save(tester);

    expect(find.text(l10nId.authPasswordMismatch), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('berhasil: kirim ketiga isian, lalu keluar ke login', (
    tester,
  ) async {
    final api = success();
    final auth = await pumpAccountPage(
      tester,
      page: const ChangePasswordPage(),
      api: api,
    );

    await fill(tester);
    await save(tester);

    final request = api.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/auth/change-password');
    expect(request.data, {
      'old_password': 'Lama12345',
      'new_password': 'Baru12345',
      'confirm_password': 'Baru12345',
    });
    expect(auth.logoutCalls, 0);

    await tester.tap(find.text(l10nId.passwordRelogin));
    await tester.pumpAndSettle();
    expect(auth.logoutCalls, 1);
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('sheet sukses ditutup tanpa tombol tetap mengeluarkan sesi', (
    tester,
  ) async {
    final auth = await pumpAccountPage(
      tester,
      page: const ChangePasswordPage(),
      api: success(),
    );

    await fill(tester);
    await save(tester);
    await dismissSheet(tester);

    expect(auth.logoutCalls, 1);
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('ditolak server: tampilkan pesannya, sesi tetap', (tester) async {
    final auth = await pumpAccountPage(
      tester,
      page: const ChangePasswordPage(),
      api: FakeApi([
        (
          400,
          {
            'success': false,
            'error_code': 'INVALID_PASSWORD',
            'message': 'Password lama salah',
          },
        ),
      ]),
    );

    await fill(tester);
    await save(tester);

    expect(find.text('Password lama salah'), findsOneWidget);
    expect(auth.logoutCalls, 0);
    await dismissSheet(tester);
  });
}
