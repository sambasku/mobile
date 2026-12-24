// Penjaga assert "Invisible SemanticsNodes should not be added to the tree"
// saat isi form berubah selagi field terjemahan fokus.
//
// Dulu terpicu saat ganti mode form. Sekarang jalurnya membuka panel info lain.

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/features/contribution/presentation/pages/contribute_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _ReferenceAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    final Object body;
    if (path.endsWith('/word-classes')) {
      body = {
        'data': [
          {'id': 'wc-umum', 'name': 'Umum', 'code': 'umum'},
        ],
      };
    } else if (path.endsWith('/languages')) {
      body = {
        'data': [
          {'id': 'lang-sbs', 'name': 'Sambas', 'code': 'SBS'},
          {'id': 'lang-idn', 'name': 'Indonesia', 'code': 'IDN'},
        ],
      };
    } else if (path.endsWith('/dialects')) {
      body = {
        'data': [
          {'id': 'd-umum', 'name': 'Umum', 'code': 'umum', 'is_default': true},
        ],
      };
    } else {
      body = {'data': []};
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {Headers.contentTypeHeader: ['application/json']},
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  testWidgets('buka panel makna tidak menambah semantics node kosong', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    // Viewport pendek melepas field terjemahan di ListView lazy.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final dio = Dio()..httpClientAdapter = _ReferenceAdapter();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(dio)],
        child: MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
          supportedLocales: const [Locale('id')],
      locale: const Locale('id'),
          // Seperti app.dart: tema di atas Navigator supaya panel ikut.
          builder: (_, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child!),
          ),
          home: const ContributePage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Isi terjemahan dulu supaya isi form menyerupai laporan user.
    // 0=lemma, 1=terjemahan.
    final fields = find.byType(EditableText);
    expect(fields, findsAtLeastNWidgets(2));
    await tester.enterText(fields.at(1), 'makan');
    await tester.pump();
    // Fokuskan field terjemahan seperti user asli (keyboard terbuka saat tap
    // baris).
    await tester.tap(find.text('Terjemahan Indonesia *').last, warnIfMissed: false);
    await tester.pump();

    await tester.tap(find.text('Makna'));
    await tester.pumpAndSettle();
    expect(find.text('Makna 1'), findsOneWidget);
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    // sendSemanticsUpdate melempar FlutterError via assert; takeException
    // menangkapnya bila repro sukses. Setelah fix, tidak ada error.
    final error = tester.takeException();
    expect(
      error,
      isNull,
      reason: 'Fix berfungsi - tidak ada Invisible SemanticsNodes assert',
    );
  });
}
