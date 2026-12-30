import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejanjang_lok/bejanjang_lok_pack.dart';

const _packUrl =
    'https://github.com/sambasku/asset-3d/releases/download/v3/maps-sambas.pck';
const _legacyUrl =
    'https://github.com/sambasku/asset-3d/releases/download/v3/kota-sambas.pck';

void main() {
  test('bawaan: folder support aplikasi dan Dio polos', () {
    expect(BejanjangLokPackStore.new, returnsNormally);
  });

  final bytes = Uint8List.fromList(utf8.encode('GDPC isi peta'));
  final hash = sha256.convert(bytes).toString();

  late Directory support;
  late _FakeAdapter server;
  late BejanjangLokPackStore store;

  Map<String, Object?> active({
    int schema = 4,
    int format = 3,
    String url = _packUrl,
    String? sha,
    String id = 'sambas',
  }) => {
    'schema_version': schema,
    'maps': {
      id: {
        'url': url,
        'size': bytes.length,
        'sha256': sha ?? hash,
        'format': format,
      },
    },
  };

  Map<String, Object?> legacyActive({
    int format = 2,
    String url = _legacyUrl,
    String id = 'sambas',
  }) => {
    'schema_version': 3,
    'cities': {
      id: {'url': url, 'size': bytes.length, 'sha256': hash, 'format': format},
    },
  };

  setUp(() async {
    support = await Directory.systemTemp.createTemp('bejanjang_lok_');
    addTearDown(() => support.delete(recursive: true));
    server = _FakeAdapter()
      ..active = jsonEncode(active())
      ..pack = bytes;
    store = BejanjangLokPackStore(
      dio: Dio()..httpClientAdapter = server,
      supportDir: () async => support,
    );
  });

  List<String> files() =>
      Directory('${support.path}/bejanjang_lok')
          .listSync()
          .map((f) => f.uri.pathSegments.last)
          .toList()
        ..sort();

  Matcher failsWith(BejanjangLokPackError reason) => throwsA(
    isA<BejanjangLokPackException>().having((e) => e.reason, 'reason', reason),
  );

  Future<String> download({CancelToken? cancelToken}) async => store.download(
    await store.fetchLatest(),
    onProgress: (_) {},
    cancelToken: cancelToken,
  );

  group('fetchLatest', () {
    test('membaca ukuran dan alamat paket', () async {
      final info = await store.fetchLatest();
      expect(info.url.toString(), _packUrl);
      expect(info.size, bytes.length);
      expect(info.fileName, 'maps-3-sambas-$hash.pck');
    });

    test('format atau skema lebih baru = aplikasi perlu diperbarui', () async {
      server.active = jsonEncode(active(format: 4));
      await expectLater(
        store.fetchLatest(),
        failsWith(BejanjangLokPackError.appOutdated),
      );
      server.active = jsonEncode({'schema_version': 5});
      await expectLater(
        store.fetchLatest(),
        failsWith(BejanjangLokPackError.appOutdated),
      );
    });

    test('pointer lama schema 3 masih dibaca', () async {
      server.active = jsonEncode(legacyActive());
      final info = await store.fetchLatest();
      expect(info.fileName, 'kota-2-sambas-$hash.pck');
      expect(info.url.toString(), _legacyUrl);
    });

    test('pointer lama, rusak, atau tidak tepercaya ditolak', () async {
      for (final body in [
        jsonEncode({'schema_version': 2, 'pack': <String, Object?>{}}),
        jsonEncode(active(format: 1)),
        jsonEncode(active(id: 'singkawang')),
        jsonEncode(active(url: 'https://contoh.com/kota.pck')),
        jsonEncode(active(sha: '../../jahat')),
        'bukan json',
      ]) {
        server.active = body;
        await expectLater(
          store.fetchLatest(),
          failsWith(BejanjangLokPackError.unavailable),
          reason: body,
        );
      }
    });

    test('server menolak = belum tersedia, jaringan putus = offline', () async {
      server.activeStatus = 404;
      await expectLater(
        store.fetchLatest(),
        failsWith(BejanjangLokPackError.unavailable),
      );
      server.failure = const SocketException('putus');
      await expectLater(
        store.fetchLatest(),
        failsWith(BejanjangLokPackError.offline),
      );
    });

    test('server diam = offline setelah batas waktu', () async {
      server.hang = true;
      await expectLater(
        store.fetchLatest(timeout: const Duration(milliseconds: 20)),
        failsWith(BejanjangLokPackError.offline),
      );
    });
  });

  group('download', () {
    test(
      'menyimpan paket yang lolos pemeriksaan dan melapor progres',
      () async {
        final progress = <int>[];
        final path = await store.download(
          await store.fetchLatest(),
          onProgress: progress.add,
        );
        expect(await File(path).readAsBytes(), bytes);
        expect(files(), ['maps-3-sambas-$hash.pck']);
        expect(progress.last, bytes.length);
      },
    );

    test('paket lama dihapus setelah yang baru terpasang', () async {
      final dir = await Directory('${support.path}/bejanjang_lok').create();
      await File('${dir.path}/maps-3-sambas-lama.pck').writeAsString('lama');
      await download();
      expect(files(), ['maps-3-sambas-$hash.pck']);
    });

    test('id lain tidak ikut terhapus, paket format lama terhapus', () async {
      final dir = await Directory('${support.path}/bejanjang_lok').create();
      await File('${dir.path}/maps-3-singkawang-x.pck').writeAsString('lain');
      await File('${dir.path}/kota-2-singkawang-x.pck').writeAsString('lain2');
      await File('${dir.path}/kota-1-$hash.pck').writeAsString('format lama');
      await download();
      expect(files(), [
        'kota-2-singkawang-x.pck',
        'maps-3-sambas-$hash.pck',
        'maps-3-singkawang-x.pck',
      ]);
    });

    test('isi tidak cocok ditolak dan paket lama tetap ada', () async {
      final dir = await Directory('${support.path}/bejanjang_lok').create();
      await File('${dir.path}/maps-3-sambas-lama.pck').writeAsString('lama');
      server.pack = Uint8List.fromList([1, 2, 3]);
      await expectLater(download(), failsWith(BejanjangLokPackError.corrupt));
      expect(files(), ['maps-3-sambas-lama.pck']);
    });

    test('dibatalkan = tidak ada sisa berkas', () async {
      final token = CancelToken()..cancel();
      await expectLater(
        download(cancelToken: token),
        failsWith(BejanjangLokPackError.cancelled),
      );
      expect(files(), isEmpty);
    });

    test('folder tidak bisa ditulis = masalah penyimpanan', () async {
      await File('${support.path}/bejanjang_lok').writeAsString('halangan');
      await expectLater(download(), failsWith(BejanjangLokPackError.storage));
    });

    test('gagal tulis di tengah unduhan = masalah penyimpanan', () async {
      server.failure = null;
      server.packFailure = const FileSystemException('penuh');
      await expectLater(download(), failsWith(BejanjangLokPackError.storage));
    });
  });

  group('check', () {
    test('belum pernah unduh: tidak menunggu jaringan', () async {
      server.hang = true;
      final local = await store.check(canUpdate: true);
      expect(local.path, isNull);
      expect(local.update, isNull);
    });

    test('paket terbaru sudah ada: langsung main', () async {
      final path = await download();
      final local = await store.check(canUpdate: true);
      expect(local.path, path);
      expect(local.update, isNull);
    });

    test('ada paket baru: tawarkan', () async {
      final path = await download();
      server.active = jsonEncode(active(sha: 'a' * 64));
      final local = await store.check(canUpdate: true);
      expect(local.path, path);
      expect(local.update?.sha256, 'a' * 64);
    });

    test('mesin game masih hidup atau offline: pakai yang ada', () async {
      final path = await download();
      server.active = jsonEncode(active(sha: 'a' * 64));
      expect((await store.check(canUpdate: false)).update, isNull);
      server.failure = const SocketException('putus');
      final local = await store.check(canUpdate: true);
      expect(local.path, path);
      expect(local.update, isNull);
    });

    test('tiap kota punya paketnya sendiri', () async {
      final path = await download();
      final other = BejanjangLokPackStore(
        id: 'singkawang',
        dio: Dio()..httpClientAdapter = server,
        supportDir: () async => support,
      );
      expect((await other.check(canUpdate: true)).path, isNull);
      server.active = jsonEncode(active(id: 'singkawang'));
      final second = await other.download(
        await other.fetchLatest(),
        onProgress: (_) {},
      );
      expect(second, isNot(path));
      expect((await store.check(canUpdate: false)).path, path);
      expect((await other.check(canUpdate: false)).path, second);
    });

    test('paket format lama dan sisa unduhan tidak dipakai', () async {
      final dir = await Directory('${support.path}/bejanjang_lok').create();
      await File('${dir.path}/kota-1-$hash.pck').writeAsString('lama');
      await File('${dir.path}/unduhan.part').writeAsString('separuh');
      expect((await store.check(canUpdate: true)).path, isNull);
    });

    test('paket format 2 yang sudah terpasang masih dipakai', () async {
      final dir = await Directory('${support.path}/bejanjang_lok').create();
      final path = '${dir.path}/kota-2-sambas-$hash.pck';
      await File(path).writeAsBytes(bytes);
      expect((await store.check(canUpdate: false)).path, path);
    });
  });
}

/// GitHub palsu: `active.json` dan berkas paket.
class _FakeAdapter implements HttpClientAdapter {
  String active = '';
  int activeStatus = 200;
  Uint8List pack = Uint8List(0);
  Object? failure;
  Object? packFailure;
  bool hang = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (hang) return Completer<ResponseBody>().future;
    if (failure case final error?) throw error;
    if (options.uri.toString() == BejanjangLokPackStore.activeJsonUrl) {
      return ResponseBody.fromString(active, activeStatus);
    }
    expect(options.uri.toString(), anyOf(_packUrl, _legacyUrl));
    if (packFailure case final error?) {
      return ResponseBody(Stream<Uint8List>.error(error), 200);
    }
    return ResponseBody.fromBytes(pack, 200);
  }

  @override
  void close({bool force = false}) {}
}
