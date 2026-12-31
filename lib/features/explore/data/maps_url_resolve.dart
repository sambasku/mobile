import 'package:dio/dio.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_error_text.dart';
import '../../../shared/data/sambas_nominatim.dart';

/// Hasil resolve tautan Google Maps.
class MapsUrlResolveHit {
  const MapsUrlResolveHit({
    required this.lat,
    required this.lng,
    required this.canonicalUrl,
  });

  final double lat;
  final double lng;
  final String canonicalUrl;
}

class MapsUrlResolveException implements Exception {
  const MapsUrlResolveException(this.message, {this.code});

  final String message;
  final String? code;
}

class MapsCoords {
  const MapsCoords(this.lat, this.lng);

  final double lat;
  final double lng;
}

/// Ambil URL https Maps pertama dari teks paste.
///
/// Dipakai UI + unit test (tanpa Dio).
String? extractMapsUrlCandidate(String raw) {
  final trimmed = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (trimmed.isEmpty || trimmed.length > 2048) return null;
  final match = RegExp(
    r'''https://[^\s<>"]+''',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (match == null) return null;
  // Apostrof sah di dalam URL (D'tebas); hanya dibuang bila di ujung.
  var url = match.group(0)!.replaceAll(RegExp(r"[.,;)\]']+$"), '');
  if (url.length > 2048) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.isScheme('https')) return null;
  if (!_isAllowedMapsHost(uri)) return null;
  return uri.toString();
}

bool looksLikeMapsUrl(String raw) => extractMapsUrlCandidate(raw) != null;

bool _isAllowedMapsHost(Uri uri) {
  final host = uri.host.toLowerCase();
  final path = uri.path;
  if (host == 'maps.app.goo.gl') return true;
  if (host == 'goo.gl' && path.startsWith('/maps')) return true;
  if (host == 'maps.google.com') return true;
  if ((host == 'google.com' || host.endsWith('.google.com')) &&
      path.startsWith('/maps')) {
    return true;
  }
  return false;
}

bool isShortMapsUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return false;
  final host = uri.host.toLowerCase();
  return host == 'maps.app.goo.gl' ||
      (host == 'goo.gl' && uri.path.startsWith('/maps'));
}

// Browser UA: redirect dan pencarian Maps lebih stabil daripada bot UA.
const _browserUserAgent =
    'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36';

/// Prioritas: pin `!3d!4d` > kamera `/@lat,lng` > q/ll/query.
///
/// Pola acuan produk: baca URL hasil redirect, ambil `!3d` / `!4d`.
MapsCoords? extractCoordsFromMapsUrl(String urlStr) {
  var decoded = urlStr;
  try {
    decoded = Uri.decodeFull(urlStr);
  } catch (_) {
    // pakai mentah
  }

  final pinMatches = RegExp(
    r'!3d(-?\d+\.?\d*)!4d(-?\d+\.?\d*)',
  ).allMatches(decoded).toList();
  if (pinMatches.isNotEmpty) {
    final last = pinMatches.last;
    final pair = _finitePair(last.group(1), last.group(2));
    if (pair != null) return pair;
  }

  final at = RegExp(r'@(-?\d+\.?\d*),(-?\d+\.?\d*)').firstMatch(decoded);
  if (at != null) {
    final pair = _finitePair(at.group(1), at.group(2));
    if (pair != null) return pair;
  }

  final q = RegExp(
    r'[?&](?:q|query|ll)=(-?\d+\.?\d*),(-?\d+\.?\d*)',
  ).firstMatch(decoded);
  if (q != null) {
    final pair = _finitePair(q.group(1), q.group(2));
    if (pair != null) return pair;
  }

  return null;
}

MapsCoords? _finitePair(String? a, String? b) {
  if (a == null || b == null) return null;
  final lat = double.tryParse(a);
  final lng = double.tryParse(b);
  if (lat == null || lng == null) return null;
  if (!lat.isFinite || !lng.isFinite) return null;
  if (lat.abs() > 90 || lng.abs() > 180) return null;
  return MapsCoords(lat, lng);
}

/// Nama tempat dari path `/maps/place/Nama+Tempat/...`, atau dari `q` /
/// `query` (share iOS `/maps?q=Nama,+Alamat&ftid=...`).
String? extractPlaceNameFromMapsUrl(String urlStr) {
  final uri = Uri.tryParse(urlStr);
  if (uri == null) return null;
  final match = RegExp(
    r'^/maps/place/([^/]+)',
    caseSensitive: false,
  ).firstMatch(uri.path);
  if (match != null) {
    final raw = match.group(1)!.replaceAll('+', ' ');
    final name = _cleanPlaceName(Uri.decodeComponent(raw));
    if (name != null) return name;
  }
  return _cleanPlaceName(_queryValue(uri, 'q')) ??
      _cleanPlaceName(_queryValue(uri, 'query'));
}

String? _queryValue(Uri uri, String key) {
  try {
    return uri.queryParameters[key];
  } on FormatException {
    // Percent-encoding bukan UTF-8 valid.
    return null;
  }
}

String? _cleanPlaceName(String? raw) {
  if (raw == null) return null;
  final name = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (name.length < 3) return null;
  if (RegExp(r'^-?\d+(?:\.\d+)?\s*,\s*-?\d+(?:\.\d+)?$').hasMatch(name)) {
    return null;
  }
  // Nama panjang dipotong, bukan ditolak (selaras API).
  return name.length > 160 ? name.substring(0, 160).trim() : name;
}

/// Feature id Google (`0x..:0x..`) dari parameter `ftid` atau segmen `!1s`.
String? extractFeatureIdFromMapsUrl(String urlStr) {
  final uri = Uri.tryParse(urlStr);
  if (uri == null) return null;
  const id = r'0x[0-9a-f]+:0x[0-9a-f]+';
  final ftid = _queryValue(uri, 'ftid')?.trim();
  if (ftid != null &&
      RegExp('^$id\$', caseSensitive: false).hasMatch(ftid)) {
    return ftid.toLowerCase();
  }
  final segment = RegExp(
    '!1s($id)',
    caseSensitive: false,
  ).firstMatch(urlStr.replaceAll(RegExp('%3A', caseSensitive: false), ':'));
  return segment?.group(1)!.toLowerCase();
}

/// Pin yang menempel pada [featureId] di respons `search?tbm=map`.
///
/// Pin tanpa id yang cocok diabaikan: bisa milik tempat lain.
MapsCoords? extractPinForFeatureId(String body, String featureId) {
  const pin = r'\[null,null,(-?\d+(?:\.\d+)?),(-?\d+(?:\.\d+)?)\]';
  final id = '"${RegExp.escape(featureId)}"';
  for (final pattern in ['$id,\\s*$pin', '$pin,\\s*$id']) {
    final match = RegExp(pattern, caseSensitive: false).firstMatch(body);
    if (match == null) continue;
    final pair = _finitePair(match.group(1), match.group(2));
    if (pair != null) return pair;
  }
  return null;
}

/// Kandidat query Nominatim (selaras API `buildPlaceGeocodeCandidates`).
List<String> buildPlaceGeocodeCandidates(String name) {
  final out = <String>[];
  void push(String raw) {
    final t = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.length < 3) return;
    final sliced = t.length > 80 ? t.substring(0, 80) : t;
    if (!out.contains(sliced)) out.add(sliced);
  }

  final parts = name
      .split(',')
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isNotEmpty) push(parts.first);

  final cleaned = parts
      .map(
        (p) => p
            .replaceFirst(
              RegExp(
                r'^(kec\.?|kab(?:upaten)?\.?|kota|provinsi|prov\.?)\s+',
                caseSensitive: false,
              ),
              '',
            )
            .trim(),
      )
      .where((p) => p.length >= 2)
      .toList();
  if (cleaned.length >= 2) {
    push(cleaned.take(3).join(' '));
  }

  final hasAdmin = RegExp(
    r'\b(kec\.?|kab(?:upaten)?|kota|provinsi)\b',
    caseSensitive: false,
  ).hasMatch(name);
  if (!hasAdmin) push(name);

  return out;
}

String cleanCanonicalMapsUrl(String urlStr) {
  final uri = Uri.tryParse(urlStr);
  if (uri == null) return urlStr;
  final drop = {
    'utm_source',
    'utm_medium',
    'utm_campaign',
    'utm_term',
    'utm_content',
    'g_ep',
    'g_st',
    'entry',
  };
  final kept = Map<String, String>.fromEntries(
    uri.queryParameters.entries.where(
      (e) => !drop.contains(e.key) && !e.key.startsWith('utm_'),
    ),
  );
  // queryParameters: null = pertahankan lama; {} = buang semua.
  return uri.replace(queryParameters: kept).toString();
}

Dio _googleClient() => Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 12),
    followRedirects: true,
    maxRedirects: 5,
    validateStatus: (s) => s != null && s >= 200 && s < 400,
    headers: const {
      'Accept': 'text/html,application/xhtml+xml',
      'User-Agent': _browserUserAgent,
    },
  ),
);

/// Expand short link di perangkat (Google sering blokir egress Workers).
Future<String?> expandShortMapsUrl(
  String url, {
  Dio? dio,
  CancelToken? cancelToken,
}) async {
  final owns = dio == null;
  final client = dio ?? _googleClient();
  try {
    final res = await client.get<List<int>>(
      url,
      cancelToken: cancelToken,
      options: Options(responseType: ResponseType.bytes),
    );
    final real = res.realUri;
    if (!_isAllowedMapsHost(real)) return null;
    return real.toString();
  } on DioException {
    return null;
  } finally {
    if (owns) {
      client.close(force: true);
    }
  }
}

/// Cari pin persis untuk [featureId] lewat pencarian Google Maps di perangkat.
///
/// `null` = gagal, dibatalkan, atau tidak ada pin dengan id tersebut.
Future<MapsCoords?> lookupMapsPinByFeatureId(
  String placeName,
  String featureId, {
  Dio? dio,
  CancelToken? cancelToken,
}) async {
  final owns = dio == null;
  final client = dio ?? _googleClient();
  try {
    final res = await client.getUri<String>(
      Uri.https('www.google.com', '/search', {
        'tbm': 'map',
        'hl': 'id',
        'q': placeName,
      }),
      cancelToken: cancelToken,
      options: Options(
        responseType: ResponseType.plain,
        // Redirect (consent / captcha) bisa keluar dari host yang diizinkan.
        followRedirects: false,
        validateStatus: (s) => s == 200,
      ),
    );
    final body = res.data;
    return body == null ? null : extractPinForFeatureId(body, featureId);
  } on DioException {
    return null;
  } finally {
    if (owns) {
      client.close(force: true);
    }
  }
}

/// Klien resolve: expand lokal → parse koordinat → pin Google per feature id
/// → API → Nominatim.
class MapsUrlResolveApi {
  MapsUrlResolveApi(
    this._dio, {
    SambasNominatim? nominatim,
    this._google,
    this.requireSambasBounds = false,
  }) : _nominatim = nominatim ?? SambasNominatim(),
       _ownsNominatim = nominatim == null;

  final Dio _dio;

  /// Untuk test. `null` = klien Google sekali pakai per permintaan.
  final Dio? _google;
  final SambasNominatim _nominatim;
  final bool _ownsNominatim;
  /// Wisata: koordinat resolve harus dalam bbox Kab. Sambas.
  final bool requireSambasBounds;
  CancelToken? _cancel;
  int _seq = 0;

  Future<MapsUrlResolveHit> resolve(String raw) async {
    final url = extractMapsUrlCandidate(raw);
    if (url == null) {
      throw MapsUrlResolveException(
        l10n.placePinPickerMapsUrlInvalid,
        code: 'MAPS_URL_INVALID',
      );
    }

    _cancel?.cancel();
    final token = CancelToken();
    _cancel = token;
    final seq = ++_seq;

    try {
      var working = url;

      // 1) Short link: expand di HP dulu (pola extractCoordinatesShortUrl).
      if (isShortMapsUrl(working)) {
        final expanded = await expandShortMapsUrl(
          working,
          dio: _google,
          cancelToken: token,
        );
        _ensureActive(seq);
        if (expanded != null) working = expanded;
      }

      // 2) Ambil !3d!4d / @ / q dari URL final.
      var coords = extractCoordsFromMapsUrl(working);
      if (coords != null) {
        return _mapsHit(coords, working);
      }

      // 3) Ada nama + feature id: ambil pin persis dari Google.
      final exact = await _lookupFromFeatureId(working, token, seq);
      if (exact != null) return exact;

      // 4) Cadangan API; Nominatim hanya bila API gagal (lihat di sana).
      return await _resolveViaApi(working, token, seq);
    } on MapsUrlResolveException {
      rethrow;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) || seq != _seq) {
        throw const MapsUrlResolveException('', code: 'CANCELLED');
      }
      throw MapsUrlResolveException(
        l10n.placePinPickerMapsUrlFailed,
        code: 'MAPS_URL_RESOLVE_FAILED',
      );
    }
  }

  Future<MapsUrlResolveHit?> _lookupFromFeatureId(
    String working,
    CancelToken token,
    int seq,
  ) async {
    final featureId = extractFeatureIdFromMapsUrl(working);
    if (featureId == null) return null;
    final placeName = extractPlaceNameFromMapsUrl(working);
    if (placeName == null) return null;
    final coords = await lookupMapsPinByFeatureId(
      placeName,
      featureId,
      dio: _google,
      cancelToken: token,
    );
    _ensureActive(seq);
    return coords == null ? null : _mapsHit(coords, working);
  }

  Future<MapsUrlResolveHit?> _geocodeFromPlaceUrl(
    String working,
    int seq,
  ) async {
    final placeName = extractPlaceNameFromMapsUrl(working);
    if (placeName == null) return null;
    for (final q in buildPlaceGeocodeCandidates(placeName)) {
      _ensureActive(seq);
      final NominatimHit? hit;
      try {
        hit = await _nominatim.search(q);
      } on NominatimException {
        // Gangguan jaringan Nominatim (sumber terakhir): error API yang tampil.
        break;
      }
      _ensureActive(seq);
      if (hit == null) continue;
      return MapsUrlResolveHit(
        lat: hit.lat,
        lng: hit.lng,
        canonicalUrl: cleanCanonicalMapsUrl(working),
      );
    }
    return null;
  }

  Future<MapsUrlResolveHit> _resolveViaApi(
    String working,
    CancelToken token,
    int seq,
  ) async {
    try {
      final res = await _dio.post<dynamic>(
        '/api/v1/geo/resolve-maps-url',
        data: {
          'url': working,
          if (requireSambasBounds) 'require_sambas_bounds': true,
        },
        cancelToken: token,
        options: Options(
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 12),
        ),
      );
      _ensureActive(seq);
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map) {
        return await _geocodeOrThrow(working, seq, _resolveFailed());
      }
      final lat = (data['lat'] as num?)?.toDouble();
      final lng = (data['lng'] as num?)?.toDouble();
      final canonical = data['canonical_url'];
      if (lat == null ||
          lng == null ||
          !lat.isFinite ||
          !lng.isFinite ||
          canonical is! String ||
          canonical.isEmpty) {
        return await _geocodeOrThrow(working, seq, _resolveFailed());
      }
      return _mapsHit(MapsCoords(lat, lng), canonical);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) || seq != _seq) {
        throw const MapsUrlResolveException('', code: 'CANCELLED');
      }
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final code = data is Map ? e.apiCode : null;
      final error = data is Map
          ? MapsUrlResolveException(
              e.apiMessage ?? _fallbackMessage(code),
              code: code,
            )
          : _resolveFailed();
      // Ditolak dengan sengaja: jangan diakali lewat Nominatim.
      final refused =
          status == 429 ||
          code == 'RATE_LIMITED' ||
          code == 'MAPS_URL_INVALID' ||
          code == 'MAPS_URL_OUT_OF_BOUNDS';
      // Tanpa status = koneksi putus atau timeout.
      final apiFailed =
          status == null ||
          status >= 500 ||
          code == 'MAPS_URL_NO_COORDS' ||
          code == 'MAPS_URL_RESOLVE_FAILED';
      if (refused || !apiFailed) throw error;
      return _geocodeOrThrow(working, seq, error);
    }
  }

  MapsUrlResolveException _resolveFailed() => MapsUrlResolveException(
    l10n.placePinPickerMapsUrlFailed,
    code: 'MAPS_URL_RESOLVE_FAILED',
  );

  /// Upaya terakhir: titik Nominatim bisa beberapa km dari pin Google.
  Future<MapsUrlResolveHit> _geocodeOrThrow(
    String working,
    int seq,
    MapsUrlResolveException error,
  ) async {
    final local = await _geocodeFromPlaceUrl(working, seq);
    if (local != null) return local;
    throw error;
  }

  MapsUrlResolveHit _mapsHit(MapsCoords coords, String canonical) {
    if (requireSambasBounds && !inSambasBounds(coords.lat, coords.lng)) {
      throw MapsUrlResolveException(
        l10n.placePinPickerMapsUrlOutOfBounds,
        code: 'MAPS_URL_OUT_OF_BOUNDS',
      );
    }
    return MapsUrlResolveHit(
      lat: coords.lat,
      lng: coords.lng,
      canonicalUrl: cleanCanonicalMapsUrl(canonical),
    );
  }

  void _ensureActive(int seq) {
    if (seq != _seq) {
      throw const MapsUrlResolveException('', code: 'CANCELLED');
    }
  }

  void cancel() {
    _seq++;
    _cancel?.cancel();
    _nominatim.cancel();
  }

  void dispose() {
    cancel();
    if (_ownsNominatim) _nominatim.dispose();
  }

  String _fallbackMessage(String? code) => switch (code) {
    'MAPS_URL_INVALID' => l10n.placePinPickerMapsUrlInvalid,
    'MAPS_URL_NO_COORDS' => l10n.placePinPickerMapsUrlNoCoords,
    'MAPS_URL_OUT_OF_BOUNDS' => l10n.placePinPickerMapsUrlOutOfBounds,
    _ => l10n.placePinPickerMapsUrlFailed,
  };
}
