import 'package:maplibre_gl/maplibre_gl.dart';

/// Titik dari query `?lat=..&lng=..` (shortcut pegman -> form usul). Null bila
/// kosong, bukan angka, tak finite, atau di luar rentang koordinat.
LatLng? pointFromQuery(Map<String, String> query) {
  final lat = double.tryParse(query['lat'] ?? '');
  final lng = double.tryParse(query['lng'] ?? '');
  if (lat == null || lng == null) return null;
  if (!lat.isFinite || !lng.isFinite) return null;
  if (lat.abs() > 90 || lng.abs() > 180) return null;
  return LatLng(lat, lng);
}

/// Path [base] + query `lat`/`lng` (6 desimal, ~0,1 m).
String pathWithPoint(String base, double lat, double lng) => Uri(
  path: base,
  queryParameters: {
    'lat': lat.toStringAsFixed(6),
    'lng': lng.toStringAsFixed(6),
  },
).toString();
