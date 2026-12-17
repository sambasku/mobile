import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;

/// Titik hasil snap ke jalan: koordinat + jarak dari titik asal (meter).
typedef RoadSnapResult = ({double lat, double lng, double distanceM});

/// Snap titik ke jalan OSM terdekat (data bundel `assets/data/roads.json`,
/// diekspor `tool/export_roads.py`; (c) OpenStreetMap contributors, ODbL).
///
/// Dipakai fitur Street View: panorama Google hampir selalu berada di
/// jalan, jadi titik yang menempel ke jalan jauh lebih sering punya panorama.
abstract final class RoadSnap {
  /// Batas jarak snap; lebih jauh dari ini dianggap "bukan dekat jalan".
  static const double maxMeters = 200;

  static Future<List<List<double>>>? _cache;

  /// Muat sekali lalu cache. Tiap ruas: `[lng, lat, lng, lat, ...]`.
  static Future<List<List<double>>> load() => _cache ??= rootBundle
      .loadString('assets/data/roads.json')
      .then((json) => compute(parse, json))
      .catchError((Object e) {
        _cache = null; // jangan cache kegagalan
        throw e;
      });

  static List<List<double>> parse(String json) => [
    for (final way in jsonDecode(json) as List)
      [for (final c in way as List) (c as num).toDouble()],
  ];

  /// Titik jalan terdekat dari ([lat], [lng]), atau null bila lebih jauh
  /// dari [maxDistance] meter. O(jumlah segmen), cukup untuk ~45 ribu titik.
  static RoadSnapResult? nearest(
    List<List<double>> ways,
    double lat,
    double lng, {
    double maxDistance = maxMeters,
  }) {
    // Proyeksi lokal (meter) di sekitar titik asal.
    const mLat = 110574.0;
    final mLng = 111320.0 * math.cos(lat * math.pi / 180);
    var best = double.infinity;
    var bestX = 0.0;
    var bestY = 0.0;
    for (final w in ways) {
      for (var i = 0; i + 3 < w.length; i += 2) {
        final ax = (w[i] - lng) * mLng;
        final ay = (w[i + 1] - lat) * mLat;
        final bx = (w[i + 2] - lng) * mLng;
        final by = (w[i + 3] - lat) * mLat;
        final dx = bx - ax;
        final dy = by - ay;
        final len2 = dx * dx + dy * dy;
        final t = len2 == 0
            ? 0.0
            : (-(ax * dx + ay * dy) / len2).clamp(0.0, 1.0);
        final px = ax + t * dx;
        final py = ay + t * dy;
        final d2 = px * px + py * py;
        if (d2 < best) {
          best = d2;
          bestX = px;
          bestY = py;
        }
      }
    }
    final distance = math.sqrt(best);
    if (distance > maxDistance) return null;
    return (
      lat: lat + bestY / mLat,
      lng: lng + bestX / mLng,
      distanceM: distance,
    );
  }

  /// Arah (derajat 0-360, 0 = utara) dari titik 1 ke titik 2.
  static double bearing(double lat1, double lng1, double lat2, double lng2) {
    final p1 = lat1 * math.pi / 180;
    final p2 = lat2 * math.pi / 180;
    final dl = (lng2 - lng1) * math.pi / 180;
    final y = math.sin(dl) * math.cos(p2);
    final x =
        math.cos(p1) * math.sin(p2) -
        math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
  }
}

/// Google Maps Street View di ([lat], [lng]); [heading] opsional (0-360).
Uri streetViewUri(double lat, double lng, {double? heading}) =>
    Uri.https('www.google.com', '/maps/@', {
      'api': '1',
      'map_action': 'pano',
      'viewpoint': '${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}',
      if (heading != null) 'heading': heading.round().toString(),
    });

/// Google Maps (peta + detail tempat sekitar) di ([lat], [lng]).
Uri googleMapsUri(double lat, double lng) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': '${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}'},
);

/// Petunjuk arah Google Maps ke ([lat], [lng]); asal = lokasi user.
Uri googleDirectionsUri(double lat, double lng) =>
    Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}',
    });
