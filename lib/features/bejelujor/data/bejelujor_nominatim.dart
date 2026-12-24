import 'package:dio/dio.dart';

import '../../../shared/data/sambas_nominatim.dart' show cleanNominatimQuery;

/// Bounds Indonesia untuk bias soft Nominatim (left, top, right, bottom).
/// `bounded=0` → viewbox hanya bias urutan, bukan dinding.
const kIndonesiaViewbox = '94.0,6.5,141.5,-11.5';

/// Hasil pencarian tempat untuk Bejelujur (alamat terstruktur + OSM id).
class BejelujorNominatimHit {
  const BejelujorNominatimHit({
    required this.lat,
    required this.lng,
    required this.displayName,
    required this.shortLabel,
    this.countryCode,
    this.admin1,
    this.admin2,
    this.osmType,
    this.osmId,
  });

  final double lat;
  final double lng;
  final String displayName;
  final String shortLabel;
  final String? countryCode;
  final String? admin1;
  final String? admin2;
  final String? osmType;
  final String? osmId;
}

/// Nominatim untuk silsilah: bias Indonesia, hasil luar negeri tetap boleh.
///
/// Satu klien per layar. [search] membatalkan permintaan sebelumnya.
/// Pemanggil wajib debounce (~450ms) dan tidak memanggil query kosong.
class BejelujorNominatim {
  BejelujorNominatim()
    : _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          headers: const {
            'Accept': 'application/json',
            'Accept-Language': 'id',
            'User-Agent':
                'SambasKu-Bejelujur/1.0 (https://sambasku.com)',
          },
        ),
      );

  final Dio _dio;
  CancelToken? _cancel;
  int _seq = 0;
  DateTime? _lastRequest;

  /// `null` list = dibatalkan / query tidak layak.
  /// Lempar [BejelujorNominatimException] hanya untuk kegagalan jaringan.
  Future<List<BejelujorNominatimHit>> search(
    String raw, {
    int limit = 8,
  }) async {
    final query = cleanNominatimQuery(raw);
    if (query == null) return const [];
    _cancel?.cancel();
    final token = CancelToken();
    _cancel = token;
    final seq = ++_seq;

    final last = _lastRequest;
    if (last != null) {
      final wait = const Duration(seconds: 1) - DateTime.now().difference(last);
      if (wait > Duration.zero) {
        await Future<void>.delayed(wait);
        if (seq != _seq || token.isCancelled) return const [];
      }
    }
    _lastRequest = DateTime.now();

    try {
      final response = await _dio.get<Object?>(
        'https://nominatim.openstreetmap.org/search',
        cancelToken: token,
        queryParameters: {
          'format': 'jsonv2',
          'limit': limit,
          'q': query,
          'viewbox': kIndonesiaViewbox,
          'bounded': 0,
          'addressdetails': 1,
        },
      );
      if (seq != _seq) return const [];
      return parseBejelujorNominatimHits(response.data);
    } on DioException catch (e) {
      if (CancelToken.isCancel(e) || seq != _seq) return const [];
      throw const BejelujorNominatimException();
    }
  }

  void cancel() {
    _seq++;
    _cancel?.cancel();
  }

  void dispose() {
    cancel();
    _dio.close(force: true);
  }
}

class BejelujorNominatimException implements Exception {
  const BejelujorNominatimException();
}

/// Parse respons Nominatim (dipakai production + unit test).
List<BejelujorNominatimHit> parseBejelujorNominatimHits(Object? data) {
  if (data is! List) return const [];
  final out = <BejelujorNominatimHit>[];
  for (final row in data) {
    if (row is! Map) continue;
    final lat = double.tryParse('${row['lat']}');
    final lng = double.tryParse('${row['lon']}');
    if (lat == null || lng == null) continue;
    if (!lat.isFinite || !lng.isFinite) continue;
    final displayRaw = row['display_name'];
    final display = displayRaw is String ? displayRaw.trim() : '';
    if (display.isEmpty) continue;
    final nameRaw = row['name'];
    final name = nameRaw is String ? nameRaw.trim() : '';
    final short = name.isNotEmpty ? name : display.split(',').first.trim();
    final address = row['address'];
    String? country;
    String? admin1;
    String? admin2;
    if (address is Map) {
      final cc = address['country_code'];
      if (cc is String && cc.trim().isNotEmpty) {
        country = cc.trim().toLowerCase();
      }
      admin1 = _firstString(address, const [
        'state',
        'province',
        'region',
      ]);
      admin2 = _firstString(address, const [
        'city',
        'town',
        'municipality',
        'county',
        'city_district',
      ]);
    }
    final osmType = row['osm_type'] is String
        ? (row['osm_type'] as String).trim()
        : null;
    final osmIdRaw = row['osm_id'];
    final osmId = osmIdRaw == null ? null : '$osmIdRaw'.trim();
    out.add(
      BejelujorNominatimHit(
        lat: lat,
        lng: lng,
        displayName: display,
        shortLabel: short.isEmpty ? display : short,
        countryCode: country,
        admin1: admin1,
        admin2: admin2,
        osmType: osmType?.isEmpty ?? true ? null : osmType,
        osmId: osmId == null || osmId.isEmpty ? null : osmId,
      ),
    );
  }
  return out;
}

String? _firstString(Map address, List<String> keys) {
  for (final key in keys) {
    final v = address[key];
    if (v is String && v.trim().isNotEmpty) return v.trim();
  }
  return null;
}
