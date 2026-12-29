import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/services/local_notifications.dart';

const _channel = MethodChannel('dexterous.com/flutter/local_notifications');

class _ImageAdapter implements HttpClientAdapter {
  _ImageAdapter(this.bytes, {this.status = 200});

  final List<int> bytes;
  final int status;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(bytes, status);

  @override
  void close({bool force = false}) {}
}

Future<Uint8List> _png(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF0F766E), ui.BlendMode.src);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = binding.defaultBinaryMessenger;
  late Directory temp;
  late List<MethodCall> calls;
  late Object? Function(MethodCall call) reply;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('notif_test');
    calls = [];
    reply = (_) => null;
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      return reply(call);
    });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(_channel, null);
    if (temp.existsSync()) {
      Process.runSync('chmod', ['755', temp.path]);
      temp.deleteSync(recursive: true);
    }
  });

  void useAndroid() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  }

  void useIos() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    IOSFlutterLocalNotificationsPlugin.registerWith();
  }

  LocalNotifications build({List<int> image = const [], int status = 200}) =>
      LocalNotifications(
        dio: Dio()..httpClientAdapter = _ImageAdapter(image, status: status),
        tempDirectory: () async => temp,
      );

  Map<Object?, Object?> argsOf(String method) =>
      calls.lastWhere((c) => c.method == method).arguments as Map;

  test('Android: channel memakai ID dan atribut lama', () async {
    useAndroid();
    reply = (_) => true;
    await build().init(onTap: (_) {});

    expect(argsOf('initialize')['defaultIcon'], 'ic_notification');
    final channel = argsOf('createNotificationChannel');
    expect(channel['id'], 'sambasku_notifications');
    expect(channel['name'], 'SambasKu');
    expect(channel['description'], 'Notifikasi dari SambasKu');
    expect(channel['importance'], Importance.high.value);
    expect(channel['playSound'], isTrue);
    expect(channel['showBadge'], isTrue);
    expect(channel['enableLights'], isTrue);
    expect(channel['enableVibration'], isTrue);
  });

  test('init tidak meminta izin OS', () async {
    useIos();
    reply = (_) => true;
    await build().init(onTap: (_) {});

    final init = argsOf('initialize');
    expect(init['requestAlertPermission'], isFalse);
    expect(init['requestBadgePermission'], isFalse);
    expect(init['requestSoundPermission'], isFalse);
    expect(calls.map((c) => c.method), isNot(contains('requestPermissions')));
  });

  test('tap banner meneruskan payload utuh', () async {
    useAndroid();
    reply = (_) => true;
    final taps = <Map<String, String?>>[];
    await build().init(onTap: taps.add);

    await messenger.handlePlatformMessage(
      _channel.name,
      _channel.codec.encodeMethodCall(
        MethodCall('didReceiveNotificationResponse', {
          'notificationId': 1,
          'actionId': null,
          'input': null,
          'payload': jsonEncode({'type': 'word', 'word_id': '7'}),
          'notificationResponseType':
              NotificationResponseType.selectedNotification.index,
        }),
      ),
      (_) {},
    );

    expect(taps, [
      {'type': 'word', 'word_id': '7'},
    ]);
  });

  group('launchPayload', () {
    test('berisi payload saat banner membuka app', () async {
      useAndroid();
      reply = (_) => {
        'notificationLaunchedApp': true,
        'notificationResponse': {
          'notificationId': 1,
          'actionId': null,
          'input': null,
          'payload': jsonEncode({'type': 'word'}),
          'notificationResponseType':
              NotificationResponseType.selectedNotification.index,
        },
      };
      expect(await build().launchPayload(), {'type': 'word'});
    });

    test('null saat app dibuka biasa', () async {
      useAndroid();
      reply = (_) => {'notificationLaunchedApp': false};
      expect(await build().launchPayload(), isNull);
    });
  });

  group('show', () {
    Future<void> show(LocalNotifications target) => target.show(
      id: 5,
      title: 'Judul',
      body: 'Isi',
      payload: {'type': 'word'},
      imageUrl: 'https://example.test/a.webp',
    );

    test('Android: gambar jadi BigPicture, file sementara dihapus', () async {
      useAndroid();
      final image = await _png(40, 20);
      await show(build(image: image));

      final args = argsOf('show');
      expect(args['id'], 5);
      expect(args['title'], 'Judul');
      expect(args['body'], 'Isi');
      expect(jsonDecode(args['payload']! as String), {'type': 'word'});
      final android = args['platformSpecifics']! as Map;
      expect(android['channelId'], 'sambasku_notifications');
      expect(android['colorRed'], 0xF5);
      expect(android['colorGreen'], 0xC4);
      expect(android['colorBlue'], 0x35);
      expect(android['largeIcon'], 'ic_notification_large');
      expect(android['largeIconBitmapSource'], 0);
      expect(android['style'], AndroidNotificationStyle.bigPicture.index);
      final style = android['styleInformation'] as Map;
      expect(style['bigPicture'], '${temp.path}/notification_5.png');
      expect(style['contentTitle'], 'Judul');
      expect(style['summaryText'], 'Isi');
      expect(temp.listSync(), isEmpty);
    });

    test('Android: tiap notif punya grup sendiri', () async {
      useAndroid();
      final target = build();
      for (final id in [5, 6]) {
        await target.show(id: id, title: 'Judul', body: 'Isi', payload: {});
      }

      final groups = [
        for (final call in calls.where((c) => c.method == 'show'))
          ((call.arguments as Map)['platformSpecifics'] as Map)['groupKey'],
      ];
      expect(groups, ['sambasku_5', 'sambasku_6']);
    });

    test('gambar besar dikecilkan sebelum sampai ke native', () async {
      useIos();
      final image = await _png(2560, 640);
      ui.Image? sent;
      Uint8List? sentBytes;
      reply = (call) {
        final ios = (call.arguments as Map)['platformSpecifics'] as Map;
        final attachment = (ios['attachments'] as List).single as Map;
        sentBytes = File(attachment['filePath'] as String).readAsBytesSync();
        return null;
      };
      await show(build(image: image));

      final codec = await ui.instantiateImageCodec(sentBytes!);
      sent = (await codec.getNextFrame()).image;
      expect((sent.width, sent.height), (1280, 320));
    });

    test('unduhan gagal atau bukan gambar: tampil sebagai teks', () async {
      useIos();
      for (final target in [
        build(status: 404),
        build(image: utf8.encode('<html></html>')),
      ]) {
        calls.clear();
        await show(target);
        final ios = argsOf('show')['platformSpecifics']! as Map;
        expect(ios['attachments'], isNull);
      }
    });

    test('hapus lampiran gagal tidak menggagalkan banner', () async {
      useAndroid();
      final image = await _png(4, 4);
      reply = (call) {
        if (call.method == 'show') {
          Process.runSync('chmod', ['555', temp.path]);
        }
        return null;
      };
      await show(build(image: image));
      Process.runSync('chmod', ['755', temp.path]);
      expect(argsOf('show')['id'], 5);
    });

    test('native menolak banner teks: error dilempar ulang', () async {
      useAndroid();
      reply = (_) => throw PlatformException(code: 'x');
      await expectLater(
        build().show(id: 5, title: 'Judul', body: 'Isi', payload: {}),
        throwsA(isA<PlatformException>()),
      );
    });

    test('native menolak gambar: diulang tanpa gambar', () async {
      useAndroid();
      final image = await _png(4, 4);
      reply = (_) =>
          calls.length == 1 ? throw PlatformException(code: 'x') : null;
      await show(build(image: image));

      expect(calls, hasLength(2));
      final android = argsOf('show')['platformSpecifics']! as Map;
      expect(android['style'], AndroidNotificationStyle.defaultStyle.index);
    });
  });

  test('schedule: UTC, tanpa exact alarm, payload utuh', () async {
    useAndroid();
    await build().schedule(
      id: 9,
      title: 'Judul',
      body: 'Isi',
      payload: {'type': 'word'},
      delay: const Duration(minutes: 1),
    );

    final args = argsOf('zonedSchedule');
    expect(args['id'], 9);
    expect(args['timeZoneName'], 'Etc/UTC');
    final scheduled = DateTime.parse('${args['scheduledDateTime']}Z');
    final wait = scheduled.difference(DateTime.now().toUtc()).inSeconds;
    expect(wait, inInclusiveRange(50, 60));
    expect(jsonDecode(args['payload']! as String), {'type': 'word'});
    final android = args['platformSpecifics']! as Map;
    expect(android['channelId'], 'sambasku_notifications');
    expect(android['largeIcon'], 'ic_notification_large');
    expect(android['scheduleMode'], 'inexactAllowWhileIdle');
  });

  test('activeIds berisi ID dari OS', () async {
    useAndroid();
    reply = (_) => [
      {'id': 3, 'channelId': 'sambasku_notifications'},
      {'id': 4, 'channelId': 'sambasku_notifications'},
    ];
    expect(await build().activeIds(), {3, 4});
  });

  test('channels null di iOS', () async {
    useIos();
    expect(await build().channels(), isNull);
  });

  test('isAllowed mengikuti status OS', () async {
    useAndroid();
    reply = (_) => false;
    expect(await build().isAllowed(), isFalse);
    reply = (_) => true;
    expect(await build().isAllowed(), isTrue);
    reply = (_) => null;
    expect(await build().isAllowed(), isFalse);
  });

  test('isAllowed iOS mengikuti checkPermissions', () async {
    useIos();
    reply = (_) => {'isEnabled': true};
    expect(await build().isAllowed(), isTrue);
    reply = (_) => {'isEnabled': false};
    expect(await build().isAllowed(), isFalse);
    reply = (_) => null;
    expect(await build().isAllowed(), isFalse);
  });

  test('konstruktor tanpa Dio tetap bisa init', () async {
    useAndroid();
    reply = (_) => true;
    await LocalNotifications(
      tempDirectory: () async => temp,
    ).init(onTap: (_) {});
    expect(argsOf('initialize')['defaultIcon'], 'ic_notification');
  });

  test('decodePayload aman untuk payload kosong atau rusak', () {
    expect(LocalNotifications.decodePayload(null), isEmpty);
    expect(LocalNotifications.decodePayload('{'), isEmpty);
    expect(LocalNotifications.decodePayload('[1]'), isEmpty);
    expect(LocalNotifications.decodePayload('{"a":null,"b":1}'), {
      'a': null,
      'b': '1',
    });
  });
}
