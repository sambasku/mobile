import 'package:material_ui/material_ui.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

/// Mode basemap peta: Jalan = vektor OpenFreeMap (ikut tema), Satelit =
/// raster Esri World Imagery.
enum MapBasemap {
  street(''),
  satellite('Esri, Maxar, Earthstar Geographics');

  const MapBasemap(this.attribution);

  final String attribution;

}

/// Kamera & style default untuk peta fokus Kabupaten Sambas.
abstract final class SambasMapConfig {
  /// Pusat Kabupaten Sambas (sekitar pusat kota Sambas).
  static const LatLng center = LatLng(1.361, 109.309);

  /// Zoom hub: cukup lebar untuk “sense of place”, belum street-level.
  static const double heroZoom = 10.2;

  /// Zoom layar penuh: sedikit lebih dekat untuk dijelajahi.
  static const double fullscreenZoom = 11.0;

  /// Zoom saat fokus satu Place (dari detail "Lihat di peta"): level jalan.
  /// Tempat di kompleks keraton cuma berjarak sekitar 90 m; di bawah 16 pin
  /// tetangga jatuh di bawah label.
  static const double placeZoom = 16.5;

  /// Fallback zoom kecamatan (hanya bila ring/bbox belum siap).
  static const double kecamatanZoom = 10.8;

  /// Padding fit-bounds polygon wilayah (logical px) - sisakan UI overlay.
  static const double wilayahFitPadLeft = 48;
  static const double wilayahFitPadRight = 48;
  static const double wilayahFitPadTop = 120;
  static const double wilayahFitPadBottom = 168;

  static const CameraPosition heroCamera = CameraPosition(
    target: center,
    zoom: heroZoom,
  );

  static const CameraPosition fullscreenCamera = CameraPosition(
    target: center,
    zoom: fullscreenZoom,
  );

  /// OpenFreeMap Liberty (terang) / Dark (gelap) - gratis, tanpa API key.
  static const String styleUrlLight =
      'https://tiles.openfreemap.org/styles/liberty';
  static const String styleUrlDark =
      'https://tiles.openfreemap.org/styles/dark';

  static String styleUrlFor(Brightness brightness) =>
      brightness == Brightness.dark ? styleUrlDark : styleUrlLight;

  /// Style inline raster Esri World Imagery (ArcGIS Location Platform, pakai
  /// API key). Tile ada sampai zoom 18. Tanpa label peta, tapi `glyphs`
  /// wajib ada (font OpenFreeMap): layer teks overlay (nama kecamatan, desa,
  /// cluster pin) tidak bisa tampil pada style tanpa glyphs.
  static String styleSatellite(String apiKey) =>
      '{"version":8,'
      '"glyphs":"https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf",'
      '"sources":{"esri":{"type":"raster","tileSize":256,'
      '"maxzoom":18,"tiles":["https://ibasemaps-api.arcgis.com/arcgis/rest/'
      'services/World_Imagery/MapServer/tile/{z}/{y}/{x}?token=$apiKey"],'
      '"attribution":"Esri, Maxar, Earthstar Geographics"}},'
      '"layers":[{"id":"esri","type":"raster","source":"esri"}]}';

  /// Style untuk [basemap]; hanya Jalan yang mengikuti [brightness].
  /// Satelit tanpa [esriApiKey] jatuh ke Jalan.
  static String styleFor(
    MapBasemap basemap,
    Brightness brightness, {
    String? esriApiKey,
  }) => switch (basemap) {
    MapBasemap.satellite when esriApiKey != null && esriApiKey.isNotEmpty =>
      styleSatellite(esriApiKey),
    _ => styleUrlFor(brightness),
  };
}
