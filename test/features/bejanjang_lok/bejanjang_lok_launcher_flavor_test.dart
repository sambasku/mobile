import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/constants/env.dart';
import 'package:sambasku_mobile/core/network/failover/api_host_resolver.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejanjang_lok/bejanjang_lok_launcher.dart';
import 'package:sambasku_mobile/features/entertainment/presentation/pages/permainan_list_page.dart';
import 'package:sambasku_mobile/flavors.dart';

import '../../helpers/l10n_delegates.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Flavor previous;

  setUp(() => previous = F.appFlavor);
  tearDown(() => F.appFlavor = previous);

  for (final (flavor, shown) in [
    (Flavor.production, false),
    (Flavor.staging, true),
  ]) {
    testWidgets(
      'halaman Permainan ${flavor.name}: Bejanjang Lok '
      '${shown ? 'tampil' : 'tidak tampil'}',
      (tester) async {
        F.appFlavor = flavor;
        // Layar tinggi: baris di luar layar tidak dibangun, jadi "tidak tampil"
        // bisa lulus palsu.
        tester.view
          ..physicalSize = const Size(400, 2000)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final theme = foruiPalettes['zinc']!.light.touch;
        await tester.pumpWidget(
          MaterialApp(
            theme: theme.toApproximateMaterialTheme(),
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            builder: (_, child) => FTheme(data: theme, child: child!),
            home: const PermainanListPage(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('Tujuman'), findsOneWidget);
        expect(
          find.text('Bejanjang Lok!'),
          shown ? findsOneWidget : findsNothing,
        );
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }

  test('flavor prod menolak buka game', () async {
    F.appFlavor = Flavor.production;
    expect(
      await BejanjangLokLauncher.open('/peta.pck', city: 'sambas'),
      isFalse,
    );
  });

  group('staging', () {
    const channel = MethodChannel('sambasku/bejanjang_lok');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    setUp(() {
      F.appFlavor = Flavor.staging;
      FlutterSecureStorage.setMockInitialValues({});
    });
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    test('kota dan path paket diteruskan ke layar game', () async {
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      expect(
        await BejanjangLokLauncher.open('/peta.pck', city: 'sambas'),
        isTrue,
      );
      expect(calls.single.method, 'open');
      expect(
        calls.single.arguments,
        allOf(
          containsPair('city', 'sambas'),
          containsPair('packPath', '/peta.pck'),
        ),
      );
      // Hanya iOS yang menahan mesin game di proses aplikasi.
      expect(BejanjangLokLauncher.engineRunning, isFalse);
    });

    test(
      'tiket baru diambil dan diteruskan setiap game dibuka',
      () async {
        // Tiket sekali pakai: buka kedua dengan tiket lama = main offline.
        HttpOverrides.global = null;
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => server.close(force: true));
        var minted = 0;
        server.listen((request) {
          request.response
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode({
                'data': {
                  'ticket': 'tiket-${++minted}',
                  'relay_url': Env.relayUrl,
                },
              }),
            )
            ..close();
        });
        ApiHostResolver.instance.configure(
          primaryHost: 'http://127.0.0.1:${server.port}',
          fallbackHosts: const [],
        );
        final tickets = <Object?>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          tickets.add((call.arguments as Map)['ticket']);
          return null;
        });
        await BejanjangLokLauncher.open('/peta.pck', city: 'sambas');
        await BejanjangLokLauncher.open('/peta.pck', city: 'sambas');
        expect(tickets, ['tiket-1', 'tiket-2']);
      },
      skip: Env.relayUrl.isEmpty ? 'SAMBASKU_RELAY_URL_STAGING kosong' : false,
    );

    test('layar game menolak: false, dan bisa dicoba lagi', () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'open_failed'),
      );
      expect(
        await BejanjangLokLauncher.open('/peta.pck', city: 'sambas'),
        isFalse,
      );
      expect(
        await BejanjangLokLauncher.open('/peta.pck', city: 'sambas'),
        isFalse,
      );
    });
  });
}
