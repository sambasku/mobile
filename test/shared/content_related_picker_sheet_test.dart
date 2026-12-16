import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/content_related_picker_sheet.dart';

class _KaryaAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    // Meniru validator API: limit > 50 = 400 (#487).
    final limit = int.tryParse('${options.queryParameters['limit'] ?? 0}') ?? 0;
    final bad = limit > 50;
    return ResponseBody.fromString(
      jsonEncode(
        bad
            ? {'success': false}
            : {
                'success': true,
                'data': {
                  'items': [
                    {'id': 'k1', 'title': 'Lagu Sambas', 'slug': 'lagu-sambas'},
                  ],
                },
              },
      ),
      bad ? 400 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  testWidgets('cari karya tidak kirim limit > 50 dan hasil tampil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final adapter = _KaryaAdapter();
    final container = ProviderContainer(
      overrides: [
        dioProvider.overrideWithValue(Dio()..httpClientAdapter = adapter),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          builder: (context, child) => FTheme(
            data: foruiPalettes[defaultPalette]!.light.touch,
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    showContentRelatedPickerSheet(context, selected: const []),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karya'));
    await tester.pumpAndSettle();

    final req = adapter.requests.singleWhere(
      (r) => r.path == '/api/v1/karyas',
    );
    expect(req.queryParameters.containsKey('limit'), isFalse);
    expect(find.text('Lagu Sambas'), findsOneWidget);
  });
}
