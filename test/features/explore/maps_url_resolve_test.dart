import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/data/maps_url_resolve.dart';
import 'package:sambasku_mobile/shared/data/sambas_nominatim.dart';

const _fid = '0x31e49ebdc83e9ecf:0xf38f2b5fc616466e';
const _name = "Gunian D'tebas, Pusaka, Kec. Tebas, Kabupaten Sambas, "
    'Kalimantan Barat';
const _shareUrl =
    'https://www.google.com/maps?q=Gunian+D\'tebas,+Pusaka,+Kec.+Tebas,'
    '+Kabupaten+Sambas,+Kalimantan+Barat&ftid=$_fid&entry=gps&g_st=ic';
const _lat = 1.2016837999999999;
const _lng = 109.10929619999999;

// Potongan respons asli: id sebelum pin.
const _idThenPin = 'null,"$_fid",[null,null,$_lat,$_lng],"Gunian"';

/// Adapter palsu: semua permintaan dijawab [handler], tanpa jaringan.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

(Dio, _Adapter) _fake(
  FutureOr<ResponseBody> Function(RequestOptions) handler,
) {
  final adapter = _Adapter(handler);
  return (Dio()..httpClientAdapter = adapter, adapter);
}

ResponseBody _text(String body, [int status = 200]) =>
    ResponseBody.fromString(body, status);

ResponseBody _redirect(String target) =>
    ResponseBody.fromString('', 200, isRedirect: true)
      ..redirects = [RedirectRecord(302, 'GET', Uri.parse(target))];

ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

class _Nominatim extends SambasNominatim {
  _Nominatim({this.hit, this.fails = false});

  final NominatimHit? hit;
  final bool fails;
  final queries = <String>[];

  @override
  Future<NominatimHit?> search(String raw) async {
    queries.add(raw);
    if (fails) throw const NominatimException('gagal');
    return hit;
  }
}

const _nominatimHit = NominatimHit(lat: 1.3, lng: 109.2, label: 'x');

Matcher _throwsCode(String code) => throwsA(
  isA<MapsUrlResolveException>().having((e) => e.code, 'code', code),
);

void main() {
  group('extractMapsUrlCandidate', () {
    test('ambil URL dari teks paste ber-spasi', () {
      expect(
        extractMapsUrlCandidate(
          '  lihat\nhttps://maps.app.goo.gl/abc123  ya',
        ),
        'https://maps.app.goo.gl/abc123',
      );
    });

    test('terima google.com/maps & maps.google.com', () {
      expect(
        extractMapsUrlCandidate(
          'https://www.google.com/maps/place/Foo/@1.2,109.0,17z',
        ),
        isNotNull,
      );
      expect(
        extractMapsUrlCandidate('https://maps.google.com/?q=1.2,109.0'),
        isNotNull,
      );
    });

    test('tolak host asing & http', () {
      expect(extractMapsUrlCandidate('https://evil.test/maps'), isNull);
      expect(extractMapsUrlCandidate('http://maps.app.goo.gl/x'), isNull);
      expect(extractMapsUrlCandidate('pasar sambas'), isNull);
    });
  });

  group('apostrof dalam URL', () {
    const long =
        "https://www.google.com/maps?q=Gunian+D'tebas,+Pusaka,+Kec.+Tebas,"
        '+Kabupaten+Sambas,+Kalimantan+Barat'
        '&ftid=0x31e49ebdc83e9ecf:0xf38f2b5fc616466e&entry=gps&g_st=ic';

    test('URL panjang tidak terpotong, ftid tetap ada', () {
      final url = extractMapsUrlCandidate('lihat $long ya')!;
      expect(extractFeatureIdFromMapsUrl(url), _fid);
      expect(extractPlaceNameFromMapsUrl(url), _name);
    });

    test('apostrof penutup di ujung dibuang', () {
      expect(
        extractMapsUrlCandidate("'https://maps.app.goo.gl/abc'."),
        'https://maps.app.goo.gl/abc',
      );
    });
  });

  group('looksLikeMapsUrl', () {
    test('true hanya untuk tautan Maps', () {
      expect(looksLikeMapsUrl('https://maps.app.goo.gl/x'), isTrue);
      expect(looksLikeMapsUrl('Pasar Sambas'), isFalse);
    });
  });

  group('extractCoordsFromMapsUrl', () {
    test('prioritas !3d!4d (pola extractCoordinatesShortUrl)', () {
      const url =
          'https://www.google.com/maps/place/Foo/@1.10,109.10,17z/data=!3m1!1e3!4m6!3m5!1s0x0:0x0!8m2!3d1.36!4d109.30';
      final coords = extractCoordsFromMapsUrl(url);
      expect(coords?.lat, 1.36);
      expect(coords?.lng, 109.3);
    });

    test('pakai @lat,lng bila tidak ada pin', () {
      final coords = extractCoordsFromMapsUrl(
        'https://www.google.com/maps/place/Foo/@1.36,109.30,17z',
      );
      expect(coords?.lat, 1.36);
      expect(coords?.lng, 109.3);
    });

    test('lat negatif dari pin !3d (contoh Pendopo Gubernur Kaltbar)', () {
      const url =
          'https://www.google.com/maps/place/Pendopo+Gubernur/'
          '@-0.0469556,109.3413212,17z/data=!3m1!4b1!4m6!3m5!1s0x2e1d59bb3c5706e5'
          ':0xa3c9a1a1f313eec4!8m2!3d-0.0469556!4d109.3438961';
      final coords = extractCoordsFromMapsUrl(url);
      expect(coords?.lat, closeTo(-0.0469556, 0.000001));
      expect(coords?.lng, closeTo(109.3438961, 0.000001));
    });

    test('null untuk place-id-only (butuh Nominatim)', () {
      expect(
        extractCoordsFromMapsUrl(
          'https://www.google.com/maps/place/Temajuk,+Kec.+Paloh,+Kabupaten+Sambas,+Kalimantan+Barat/data=!4m2!3m1!1s0x31e5337401887c35:0x50f63442eed2ad98',
        ),
        isNull,
      );
    });
  });

  group('extractPlaceNameFromMapsUrl + candidates', () {
    test('nama Temajuk → kandidat pendek untuk Nominatim', () {
      const url =
          'https://www.google.com/maps/place/Temajuk,+Kec.+Paloh,+Kabupaten+Sambas,+Kalimantan+Barat/data=!4m2!3m1!1s0x31e5337401887c35:0x50f63442eed2ad98';
      expect(
        extractPlaceNameFromMapsUrl(url),
        'Temajuk, Kec. Paloh, Kabupaten Sambas, Kalimantan Barat',
      );
      expect(buildPlaceGeocodeCandidates(extractPlaceNameFromMapsUrl(url)!).first, 'Temajuk');
    });
  });

  test('koordinat dari parameter ll', () {
    final coords = extractCoordsFromMapsUrl(
      'https://maps.google.com/?ll=1.36,109.3',
    );
    expect(coords?.lat, 1.36);
  });

  group('isShortMapsUrl', () {
    test('maps.app.goo.gl saja', () {
      expect(isShortMapsUrl('https://maps.app.goo.gl/abc'), isTrue);
      expect(
        isShortMapsUrl('https://www.google.com/maps/place/Foo/@1,2,17z'),
        isFalse,
      );
    });
  });

  group('share iOS /maps?q=..&ftid=..', () {
    test('nama dari q / query, koordinat & terlalu pendek ditolak, panjang dipotong', () {
      expect(extractPlaceNameFromMapsUrl(_shareUrl), _name);
      String? name(String q) =>
          extractPlaceNameFromMapsUrl('https://www.google.com/maps?$q');
      expect(name('query=Pasar+Sambas'), 'Pasar Sambas');
      expect(name('q=1.2,109.1'), isNull);
      expect(name('q=1.2,+109.1'), isNull);
      expect(name('q=ab'), isNull);
      expect(name('q=${'a' * 160}'), 'a' * 160);
      expect(name('q=${'a' * 161}'), 'a' * 160);
      expect(name('q=${'a' * 159}+b'), 'a' * 159);
      expect(
        extractPlaceNameFromMapsUrl(
          'https://www.google.com/maps/place/${'a' * 161}/',
        ),
        'a' * 160,
      );
      expect(name('q=%E9'), isNull);
      expect(name('z=1'), isNull);
      expect(extractPlaceNameFromMapsUrl('http://['), isNull);
    });

    test('nama di path menang; path tak layak jatuh ke q', () {
      expect(
        extractPlaceNameFromMapsUrl(
          'https://www.google.com/maps/place/Temajuk/?q=Lain',
        ),
        'Temajuk',
      );
      expect(
        extractPlaceNameFromMapsUrl(
          'https://www.google.com/maps/place/ab/?q=Pasar+Sambas',
        ),
        'Pasar Sambas',
      );
    });

    test('feature id dari ftid dan !1s', () {
      expect(extractFeatureIdFromMapsUrl(_shareUrl), _fid);
      expect(
        extractFeatureIdFromMapsUrl(
          'https://www.google.com/maps/place/Foo/data=!4m2!3m1!1s0x31AB%3A0x5f',
        ),
        '0x31ab:0x5f',
      );
      expect(
        extractFeatureIdFromMapsUrl('https://www.google.com/maps?ftid=abc'),
        isNull,
      );
      expect(extractFeatureIdFromMapsUrl('http://['), isNull);
    });

    test('pin: id sebelum atau sesudah pin', () {
      final before = extractPinForFeatureId(_idThenPin, _fid);
      expect(before?.lat, _lat);
      expect(before?.lng, _lng);

      const bri = '0x31e49148f61ea8ff:0xd6a3bc8e7525a8fb';
      final after = extractPinForFeatureId(
        'null,[null,null,1.3181755,109.0488453],"$bri","Bank BRI"',
        bri,
      );
      expect(after?.lat, 1.3181755);
      expect(after?.lng, 109.0488453);
    });

    test('pin tanpa id yang cocok atau di luar rentang ditolak', () {
      // Potongan respons asli: pin milik tempat lain.
      const other =
          '[null,null,"0x0:0x9339a4183049c394"],null,'
          '"0x31e4c04b13255507:0xf00caa046a1d0da0",'
          '[null,null,1.4755646,109.2218248],"Jl. Jembatan"';
      expect(extractPinForFeatureId(other, _fid), isNull);
      expect(
        extractPinForFeatureId('"$_fid",[null,null,91.0,109.0]', _fid),
        isNull,
      );
    });

    test('URL kanonik tetap membawa q dan ftid', () {
      final uri = Uri.parse(cleanCanonicalMapsUrl(_shareUrl));
      expect(uri.queryParameters.keys, ['q', 'ftid']);
      expect(cleanCanonicalMapsUrl('http://['), 'http://[');
    });
  });

  group('HTTP Google', () {
    test('expand mengikuti redirect ke host Maps saja', () async {
      Future<String?> expand(String target) {
        final (dio, _) = _fake((_) => _redirect(target));
        return expandShortMapsUrl('https://maps.app.goo.gl/x', dio: dio);
      }

      expect(
        await expand('https://www.google.com/maps?q=a'),
        'https://www.google.com/maps?q=a',
      );
      expect(await expand('https://evil.test/maps'), isNull);
    });

    test('lookup: hanya www.google.com/search, tanpa redirect', () async {
      final (dio, adapter) = _fake((_) => _text(_idThenPin));
      final pin = await lookupMapsPinByFeatureId(_name, _fid, dio: dio);
      expect(pin?.lat, _lat);
      final req = adapter.requests.single;
      expect(req.uri.host, 'www.google.com');
      expect(req.uri.path, '/search');
      expect(req.uri.queryParameters, {'tbm': 'map', 'hl': 'id', 'q': _name});
      expect(req.followRedirects, isFalse);
    });

    test('lookup gagal HTTP → null', () async {
      final (dio, _) = _fake((_) => _text(_idThenPin, 302));
      expect(await lookupMapsPinByFeatureId(_name, _fid, dio: dio), isNull);
    });

    test('klien bawaan: token batal → null tanpa jaringan', () async {
      final token = CancelToken()..cancel();
      expect(
        await expandShortMapsUrl(
          'https://maps.app.goo.gl/x',
          cancelToken: token,
        ),
        isNull,
      );
      expect(
        await lookupMapsPinByFeatureId(_name, _fid, cancelToken: token),
        isNull,
      );
    });
  });

  group('MapsUrlResolveApi.resolve', () {
    ResponseBody apiOk(RequestOptions _) => _json({
      'data': {
        'lat': 1.4,
        'lng': 109.3,
        'canonical_url': 'https://www.google.com/maps/@1.4,109.3',
      },
    });

    MapsUrlResolveApi build({
      FutureOr<ResponseBody> Function(RequestOptions)? api,
      FutureOr<ResponseBody> Function(RequestOptions)? google,
      _Nominatim? nominatim,
      bool sambas = false,
    }) {
      final resolver = MapsUrlResolveApi(
        _fake(api ?? apiOk).$1,
        google: _fake(google ?? (_) => _text('', 500)).$1,
        nominatim: nominatim ?? _Nominatim(),
        requireSambasBounds: sambas,
      );
      addTearDown(resolver.dispose);
      return resolver;
    }

    test('short link → pin persis, Nominatim & API tidak dipanggil', () async {
      final nominatim = _Nominatim(hit: _nominatimHit);
      final resolver = build(
        api: (_) => fail('API tidak boleh dipanggil'),
        google: (req) => req.uri.host == 'maps.app.goo.gl'
            ? _redirect(_shareUrl)
            : _text(_idThenPin),
        nominatim: nominatim,
        sambas: true,
      );
      final hit = await resolver.resolve(
        'https://maps.app.goo.gl/9ktY8WiDjVLAM18s6?g_st=ic',
      );
      expect(hit.lat, _lat);
      expect(hit.lng, _lng);
      expect(hit.canonicalUrl, contains('ftid='));
      expect(nominatim.queries, isEmpty);
    });

    test('pin persis di luar Sambas → ditolak', () async {
      final resolver = build(
        google: (_) => _text('"$_fid",[null,null,-6.2,106.8]'),
        sambas: true,
      );
      await expectLater(
        resolver.resolve(_shareUrl),
        _throwsCode('MAPS_URL_OUT_OF_BOUNDS'),
      );
    });

    test('lookup gagal → API, Nominatim tidak dipanggil', () async {
      final nominatim = _Nominatim(hit: _nominatimHit);
      final hit = await build(nominatim: nominatim).resolve(_shareUrl);
      expect(hit.lat, 1.4);
      expect(nominatim.queries, isEmpty);
    });

    test('tanpa feature id, nama di path: API dulu', () async {
      final nominatim = _Nominatim(hit: _nominatimHit);
      final hit = await build(
        nominatim: nominatim,
      ).resolve('https://www.google.com/maps/place/Temajuk/');
      expect(hit.lat, 1.4);
      expect(nominatim.queries, isEmpty);
    });

    test('lookup & API gagal → Nominatim dengan nama', () async {
      final nominatim = _Nominatim(hit: _nominatimHit);
      final hit = await build(
        api: (_) => _text('', 503),
        nominatim: nominatim,
      ).resolve(_shareUrl);
      expect(hit.lat, 1.3);
      expect(nominatim.queries, ["Gunian D'tebas"]);
    });

    test('tanpa feature id atau tanpa nama → tanpa lookup Google', () async {
      for (final url in [
        'https://www.google.com/maps?q=Pasar+Sambas',
        'https://www.google.com/maps?ftid=$_fid',
      ]) {
        final resolver = build(
          google: (_) => fail('lookup tidak boleh dipanggil'),
        );
        expect((await resolver.resolve(url)).lat, 1.4);
      }
    });

    test('URL berkoordinat langsung dipakai', () async {
      final hit = await build().resolve(
        'https://www.google.com/maps/@1.36,109.3,17z',
      );
      expect(hit.lat, 1.36);
    });

    test('tautan tidak valid', () async {
      await expectLater(
        build().resolve('halo'),
        _throwsCode('MAPS_URL_INVALID'),
      );
    });

    test('dibatalkan saat lookup → CANCELLED', () async {
      late final MapsUrlResolveApi resolver;
      resolver = build(
        google: (_) {
          resolver.cancel();
          return _text(_idThenPin);
        },
      );
      await expectLater(
        resolver.resolve(_shareUrl),
        _throwsCode('CANCELLED'),
      );
    });

    const plain = 'https://www.google.com/maps?z=1';

    test('respons API tidak lengkap → gagal', () async {
      for (final body in <Object>[
        {'data': null},
        {
          'data': {'lat': 1.0},
        },
        'bukan map',
      ]) {
        await expectLater(
          build(api: (_) => _json(body)).resolve(plain),
          _throwsCode('MAPS_URL_RESOLVE_FAILED'),
        );
      }
    });

    test('error API diteruskan dengan kode & pesan', () async {
      for (final code in [
        'MAPS_URL_INVALID',
        'MAPS_URL_NO_COORDS',
        'MAPS_URL_OUT_OF_BOUNDS',
        'LAINNYA',
      ]) {
        await expectLater(
          build(api: (_) => _json({'error_code': code}, 422)).resolve(plain),
          _throwsCode(code),
        );
      }
      await expectLater(
        build(api: (_) => _text('rusak', 500)).resolve(plain),
        _throwsCode('MAPS_URL_RESOLVE_FAILED'),
      );
    });

    const named = 'https://www.google.com/maps/place/Temajuk/';

    final apiFailures =
        <String, FutureOr<ResponseBody> Function(RequestOptions)>{
          'koneksi': (o) => throw DioException.connectionError(
            requestOptions: o,
            reason: 'offline',
          ),
          'connect timeout': (o) => throw DioException.connectionTimeout(
            requestOptions: o,
            timeout: const Duration(seconds: 1),
          ),
          'send timeout': (o) => throw DioException.sendTimeout(
            requestOptions: o,
            timeout: const Duration(seconds: 1),
          ),
          'receive timeout': (o) => throw DioException.receiveTimeout(
            requestOptions: o,
            timeout: const Duration(seconds: 1),
          ),
          '500 bukan JSON': (_) => _text('rusak', 500),
          '503 berkode lain': (_) => _json({'error_code': 'INTERNAL'}, 503),
          'NO_COORDS': (_) =>
              _json({'error_code': 'MAPS_URL_NO_COORDS'}, 422),
          'RESOLVE_FAILED': (_) =>
              _json({'error_code': 'MAPS_URL_RESOLVE_FAILED'}, 422),
          '200 tanpa data': (_) => _json({'data': null}),
          '200 tanpa koordinat': (_) => _json({'data': <String, Object>{}}),
        };

    for (final entry in apiFailures.entries) {
      test('API ${entry.key} → Nominatim', () async {
        final hit = await build(
          api: entry.value,
          nominatim: _Nominatim(hit: _nominatimHit),
        ).resolve(named);
        expect(hit.lat, 1.3);
      });
    }

    test('Nominatim juga kosong → error & pesan API asli', () async {
      final nominatim = _Nominatim();
      await expectLater(
        build(
          api: (_) => _json({
            'error_code': 'MAPS_URL_NO_COORDS',
            'message': 'pesan API',
          }, 422),
          nominatim: nominatim,
        ).resolve(named),
        throwsA(
          isA<MapsUrlResolveException>()
              .having((e) => e.code, 'code', 'MAPS_URL_NO_COORDS')
              .having((e) => e.message, 'message', 'pesan API'),
        ),
      );
      expect(nominatim.queries, ['Temajuk']);
    });

    test('Nominatim gangguan jaringan → error API asli', () async {
      await expectLater(
        build(
          api: (_) => _json({'error_code': 'MAPS_URL_NO_COORDS'}, 422),
          nominatim: _Nominatim(fails: true),
        ).resolve(named),
        _throwsCode('MAPS_URL_NO_COORDS'),
      );
    });

    test('API menolak → Nominatim tidak dipanggil', () async {
      for (final (code, status) in [
        ('MAPS_URL_OUT_OF_BOUNDS', 422),
        ('MAPS_URL_INVALID', 422),
        ('RATE_LIMITED', 429),
        ('RATE_LIMITED', 503),
        ('LAINNYA', 429),
        ('LAINNYA', 403),
      ]) {
        final nominatim = _Nominatim(hit: _nominatimHit);
        await expectLater(
          build(
            api: (_) => _json({'error_code': code}, status),
            nominatim: nominatim,
          ).resolve(named),
          _throwsCode(code),
        );
        expect(nominatim.queries, isEmpty, reason: '$code $status');
      }
    });

    test('API 429 bukan JSON → Nominatim tidak dipanggil', () async {
      final nominatim = _Nominatim(hit: _nominatimHit);
      await expectLater(
        build(
          api: (_) => _text('', 429),
          nominatim: nominatim,
        ).resolve(named),
        _throwsCode('MAPS_URL_RESOLVE_FAILED'),
      );
      expect(nominatim.queries, isEmpty);
    });

    test('dibatalkan saat API → Nominatim tidak dipanggil', () async {
      final nominatim = _Nominatim(hit: _nominatimHit);
      late final MapsUrlResolveApi resolver;
      resolver = build(
        api: (_) {
          resolver.cancel();
          return _text('', 503);
        },
        nominatim: nominatim,
      );
      await expectLater(resolver.resolve(named), _throwsCode('CANCELLED'));
      expect(nominatim.queries, isEmpty);
    });

    test('API dibatalkan → CANCELLED', () async {
      late final MapsUrlResolveApi resolver;
      resolver = build(
        api: (req) {
          resolver.cancel();
          return _text('', 500);
        },
      );
      await expectLater(resolver.resolve(plain), _throwsCode('CANCELLED'));
    });

    test('klien Nominatim bawaan ikut ditutup', () {
      expect(() => MapsUrlResolveApi(Dio()).dispose(), returnsNormally);
    });
  });

  group('tepi: feature id, batas, dan jalur gagal', () {
    // Potongan respons asli Temajuk: pin sebelum id.
    const temajukId = '0x31e5337401887c35:0x50f63442eed2ad98';
    const pinThenId =
        'null,[null,null,1.9660263999999998,109.54490779999999],'
        '"$temajukId","Temajuk",null';

    MapsUrlResolveApi build({
      required FutureOr<ResponseBody> Function(RequestOptions) google,
      FutureOr<ResponseBody> Function(RequestOptions)? api,
      _Nominatim? nominatim,
    }) {
      final resolver = MapsUrlResolveApi(
        _fake(api ?? (_) => _json({'error_code': 'MAPS_URL_NO_COORDS'}, 422)).$1,
        google: _fake(google).$1,
        nominatim: nominatim ?? _Nominatim(),
        requireSambasBounds: true,
      );
      addTearDown(resolver.dispose);
      return resolver;
    }

    test('pin Temajuk (dekat batas utara Sambas) lolos', () async {
      final hit = await build(google: (_) => _text(pinThenId)).resolve(
        'https://www.google.com/maps?q=Temajuk&ftid=$temajukId',
      );
      expect(hit.lat, closeTo(1.9660264, 0.00001));
      expect(hit.lng, closeTo(109.5449078, 0.00001));
    });

    test('id mirip (beda satu digit / lebih pendek) ditolak', () {
      for (final body in [_idThenPin, pinThenId]) {
        final real = body == _idThenPin ? _fid : temajukId;
        final shorter = real.substring(0, real.length - 1);
        expect(extractPinForFeatureId(body, shorter), isNull);
        expect(extractPinForFeatureId(body, '${shorter}0'), isNull);
      }
    });

    test('id tidak cocok end-to-end → pin itu tidak pernah dipakai', () async {
      final resolver = build(google: (_) => _text(pinThenId));
      await expectLater(
        resolver.resolve(_shareUrl),
        _throwsCode('MAPS_URL_NO_COORDS'),
      );
    });

    test('setiap bentuk gagal lookup berlanjut ke API lalu Nominatim', () async {
      final failures = <String, FutureOr<ResponseBody> Function(RequestOptions)>{
        'koneksi': (o) => throw DioException.connectionError(
          requestOptions: o,
          reason: 'offline',
        ),
        'timeout': (o) => throw DioException.receiveTimeout(
          requestOptions: o,
          timeout: const Duration(seconds: 1),
        ),
        'error tak dikenal': (_) => throw StateError('x'),
        'redirect consent': (_) => _text('', 302),
        'rate limit': (_) => _text('', 429),
        'kosong': (_) => _text(''),
        'captcha 200': (_) => _text('<html>unusual traffic</html>'),
      };
      for (final entry in failures.entries) {
        final hit = await build(
          google: entry.value,
          nominatim: _Nominatim(hit: _nominatimHit),
        ).resolve(_shareUrl);
        expect(hit.lat, 1.3, reason: entry.key);
      }
    });

    test('resolve baru membatalkan lookup yang masih jalan', () async {
      final gate = Completer<ResponseBody>();
      final started = Completer<void>();
      var calls = 0;
      final resolver = build(
        google: (_) {
          if (++calls > 1) return _text(_idThenPin);
          started.complete();
          return gate.future;
        },
      );
      final first = expectLater(
        resolver.resolve(_shareUrl),
        _throwsCode('CANCELLED'),
      );
      await started.future;
      final second = await resolver.resolve(_shareUrl);
      await first;
      expect(second.lat, _lat);
    });

    test('panjang nama tepat 3 dan 160 diterima', () {
      for (final n in ['abc', 'a' * 160]) {
        expect(
          extractPlaceNameFromMapsUrl('https://www.google.com/maps?q=$n'),
          n,
        );
      }
    });
  });
}
