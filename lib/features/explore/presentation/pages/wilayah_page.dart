import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle, HapticFeedback;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/external_link.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/theme/theme_mode_controller.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/floating_overlay_icon_button.dart';
import '../../../../shared/widgets/small_button.dart';
import '../../../event/presentation/providers/event_browse_providers.dart';
import '../../../event/presentation/widgets/event_ui.dart';
import '../../../usaha/domain/entities/usaha.dart';
import '../../../usaha/presentation/providers/usaha_browse_providers.dart';
import '../../../usaha/usaha_router.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/region.dart';
import '../../domain/map_point_query.dart';
import '../../domain/region_geometry.dart';
import '../../domain/road_snap.dart';
import '../../domain/sambas_map_config.dart';
import '../../explore_router.dart';
import '../place_ui.dart';
import '../providers/places_providers.dart';
import '../providers/regions_providers.dart';
import '../widgets/basemap_picker_sheet.dart';
import '../widgets/sambas_map_view.dart';
import '../widgets/street_view_confirm_sheet.dart';
import '../widgets/street_view_pegman.dart';

/// Aset pin peta (salinan menu wisata, boleh diganti mandiri).
const _kWisataMapPinAsset = 'assets/images/map_pins/wisata.svg';
const _kWisataMapPinImageId = 'wilayah-wisata-pin';

/// Aset pin usaha: salinan terpisah supaya bisa diganti mandiri.
const _kUsahaMapPinAsset = 'assets/images/map_pins/usaha.svg';
const _kUsahaMapPinImageId = 'wilayah-usaha-pin';

/// Warna brand dari logo.png: navy perisai + emas kuda laut.
const _kBrandNavy = '#102058';
const _kBrandGold = '#D0B038';

/// Titik pin peta Wilayah (wisata atau usaha).
typedef WilayahPin = ({String slug, String name, double lng, double lat});

/// Satu FeatureCollection untuk wisata + usaha (cluster gabungan). `kind`
/// membedakan ikon dan aksi tap. Id feature diprefix kind: slug wisata dan
/// usaha bisa sama.
@visibleForTesting
Map<String, dynamic> wilayahPinsFeatureCollection({
  List<WilayahPin> wisata = const [],
  List<WilayahPin> usaha = const [],
}) {
  Map<String, dynamic> feature(String kind, WilayahPin p) => {
    'type': 'Feature',
    'id': '$kind:${p.slug}',
    'geometry': {
      'type': 'Point',
      'coordinates': [p.lng, p.lat],
    },
    'properties': {'kind': kind, 'slug': p.slug, 'name': p.name},
  };
  return {
    'type': 'FeatureCollection',
    'features': [
      for (final p in wisata) feature('wisata', p),
      for (final p in usaha) feature('usaha', p),
    ],
  };
}

/// Lebar maksimum kartu ringkas di peta (landscape/tablet).
const double _kPanelMaxWidth = 420;

/// Buka profil desa. Kode BPS sebagai slug: id desa mengandung "/" yang
/// memecah segmen path GoRouter (route not found).
void _pushDesaDetail(BuildContext context, Region desa) => unawaited(
  context.push(
    ExploreRouter.desa.path.replaceFirst(
      ':slug',
      Uri.encodeComponent(desa.code ?? desa.id),
    ),
  ),
);

/// Halaman Wilayah: peta polygon 19 kecamatan, tap -> panel nama + jumlah
/// desa + daftar desa. Polygon dari assets (offline aman), daftar wilayah
/// dari CDN (soft-fail). ADM4 (desa) polygon di-load on-demand per kecamatan.
class WilayahPage extends ConsumerStatefulWidget {
  const WilayahPage({super.key, this.initialKecSlug});

  /// Kecamatan slug yang langsung terpilih saat halaman dibuka
  /// (dari link lintas halaman), null = tanpa seleksi awal.
  final String? initialKecSlug;

  @override
  ConsumerState<WilayahPage> createState() => _WilayahPageState();
}

class _WilayahPageState extends ConsumerState<WilayahPage> {
  static const _kecSourceId = 'regions-kecamatan';
  static const _kecFillLayerId = 'regions-fill';
  static const _kecLineLayerId = 'regions-line';
  static const _kecLabelLayerId = 'regions-label';
  static const _desaSourceId = 'regions-desa';
  static const _desaFillLayerId = 'desa-fill';
  static const _desaLineLayerId = 'desa-line';
  static const _desaLabelLayerId = 'desa-label';
  static const _pinsSourceId = 'wilayah-pins';
  static const _pinsClusterLayerId = 'pins-clusters';
  static const _pinsClusterCountLayerId = 'pins-cluster-count';
  static const _pinsPointsLayerId = 'pins-points';
  static const _fillColorBase = '#e2b25c';
  static const _fillColorSelected = '#f59e0b';
  static const _desaFillColor = '#3b82f6';
  static const _desaFillColorSelected = '#1d4ed8';

  /// Palet warna fill kecamatan - tiap polygon beda warna (interleave 8
  /// warna tanaman/sawah biar kecamatan bertetangga tidak senada).
  static const _kecPalette = [
    '#e2b25c',
    '#8fbc6f',
    '#c98a5e',
    '#7fa8c9',
    '#b58fc9',
    '#c96f7f',
    '#6fc9b0',
    '#c9c06f',
  ];

  MapLibreMapController? _controller;
  bool _kecLayersAdded = false;

  /// Bump saat remount map: hasil add layer pada controller lama dibuang
  /// supaya flag success tidak menempel di instance baru tanpa layer.
  int _kecLayersToken = 0;
  bool _desaLayersAdded = false;
  bool _desaSyncInFlight = false;

  /// true selama batas desa kecamatan terpilih dimuat/digambar (badge spinner).
  final _desaBusy = ValueNotifier<bool>(false);
  String? _desaSyncedForKec;
  bool _styleReady = false;

  /// Default on: sama perilaku lama (garis batas selalu ada).
  bool _showKecBorders = true;

  /// Default off: wilayah fokus polygon dulu; user opt-in pin wisata.
  bool _showWisata = false;
  bool _pinsAdded = false;
  bool _wisataPinImageReady = false;

  /// Default off, sama seperti wisata. Pin usaha ikut satu source cluster.
  bool _showUsaha = false;
  bool _usahaPinImageReady = false;

  /// Gaya dasar peta (Jalan ikut tema, Satelit raster Esri).
  MapBasemap _basemap = MapBasemap.street;
  final _mapKey = GlobalKey();
  final _pegmanKey = GlobalKey();
  final _leftColKey = GlobalKey();
  final _panelKey = GlobalKey();
  bool _streetViewBusy = false; // satu alur drop-snap-sheet pada satu waktu
  Offset? _dropAt; // titik lepas pegman (lokal peta) untuk animasi pulse
  int _dropSeq = 0;
  bool _dropLoading = false; // spinner di pin selama ada proses

  /// Ring luar per id kecamatan, dari geojson (cache setelah parse).
  final Map<String, List<List<List<double>>>> _kecRings = {};

  /// Ring luar per id desa, dari ADM4 geojson (load on-demand per kecamatan).
  final Map<String, List<List<List<double>>>> _desaRings = {};

  String? _selectedKecId;
  String? _selectedDesaId;

  /// Token urutan load ADM4: hasil request yang sudah tergantikan dibuang,
  /// sehingga polygon selalu milik kecamatan yang TERAKHIR dipilih (#106).
  int _desaLoadToken = 0;

  /// Hasil decode ADM4 (file besar): decode sekali, load & sync berbagi.
  Map<String, dynamic>? _adm4Cache;
  Future<Map<String, dynamic>?>? _adm4Future;

  /// Asset ADM4 pernah gagal decode/korup: jangan retry tiap build
  /// (decode 67K per frame = jank loop). Hardening #106.
  bool _adm4Failed = false;

  /// Pilih desa dari hasil pencarian: set kecamatan induk + desa, buka
  /// panel desa, load polygon, kamera fokus ke centroid desa.
  Future<void> _pickSearchedDesa(Region desa, Region kec) async {
    setState(() {
      _selectedKecId = kec.slug;
      _selectedDesaId = desa.slug;
    });
    unawaited(_applyKecColors());
    if (_desaShownForKec != kec.slug) {
      await _loadDesaGeoJson(kec.slug);
    } else {
      await _applyDesaSelection();
    }
    // Fokus kamera ke bbox polygon desa (bukan zoom tetap).
    await _fitRings(_desaRings[desa.slug]);
    unawaited(AnalyticsService.instance.logWilayahDesaSelect(desaId: desa.slug));
  }

  /// Slug kecamatan yang polygon desanya sedang tampil di peta.
  String? _desaShownForKec;

  /// Warna fill kecamatan: index palet stabil per posisi di _kecRings.
  String kecColor(String id) {
    final i = _kecRings.keys.toList().indexOf(id);
    return _kecPalette[i < 0 ? 0 : i % _kecPalette.length];
  }

  @override
  void initState() {
    super.initState();
    _selectedKecId = widget.initialKecSlug;
    _loadKecamatanGeoJson();
    final initial = widget.initialKecSlug;
    if (initial != null) {
      unawaited(_loadDesaGeoJson(initial));
    }
  }

  @override
  void dispose() {
    _desaBusy.dispose();
    super.dispose();
  }

  Future<void> _loadKecamatanGeoJson() async {
    try {
      _kecRings.addAll(await RegionGeometry.load());
      if (!mounted) return;
      setState(() {});
      await _maybeAddKecLayers();
    } catch (_) {
      // Asset hilang/korup (jarang): peta tetap jalan tanpa polygon.
    }
  }

  bool _kecLayersStillCurrent(
    int token,
    MapLibreMapController controller,
  ) =>
      mounted &&
      token == _kecLayersToken &&
      identical(_controller, controller);

  Future<void> _maybeAddKecLayers() async {
    final controller = _controller;
    final token = _kecLayersToken;
    // Style harus fully-loaded dulu: native skip diam-diam layer/source
    // kalau style belum siap (kartu hitam tanpa polygon).
    if (controller == null ||
        !_styleReady ||
        _kecRings.isEmpty ||
        _kecLayersAdded) {
      return;
    }
    try {
      final raw = await rootBundle.loadString('assets/data/regions.geojson');
      if (!_kecLayersStillCurrent(token, controller)) return;
      final geojson = RegionGeometry.sanitizeFeatureCollection(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      await controller.addGeoJsonSource(_kecSourceId, geojson);
      if (!_kecLayersStillCurrent(token, controller)) return;
      await controller.addFillLayer(
        _kecSourceId,
        _kecFillLayerId,
        // Warna + opacity wajib dari add time: default fill-color MapLibre
        // hitam, jadi kalau _applyKecColors gagal polygon jangan sampai
        // tampil hitam pekat.
        FillLayerProperties(
          fillColor: _fillColorBase,
          fillOpacity: _satellite ? 0 : 0.3,
        ),
        enableInteraction: false,
      );
      if (!_kecLayersStillCurrent(token, controller)) return;
      await controller.addLineLayer(
        _kecSourceId,
        _kecLineLayerId,
        const LineLayerProperties(lineColor: '#ffffff', lineWidth: 1.2),
        enableInteraction: false,
      );
      if (!_kecLayersStillCurrent(token, controller)) return;
      // Baru setelah source + fill + line sukses di controller yang masih
      // hidup: kalau remount di tengah jalan, token berubah dan flag ini
      // tidak pernah di-set true pada instance mati.
      _kecLayersAdded = true;
      await _addKecLabelLayer();
      if (!_kecLayersStillCurrent(token, controller)) return;
      await _applyKecColors();
      if (!_kecLayersStillCurrent(token, controller)) return;
      await _applyKecBorderVisibility();
      // Deep-link / remount: fit bbox setelah ring + style siap.
      final selected = _selectedKecId;
      if (selected != null && _kecLayersStillCurrent(token, controller)) {
        unawaited(_focusKecamatan(selected));
      }
    } catch (e, st) {
      debugPrint('WilayahPage _maybeAddKecLayers error: $e\n$st');
      if (_kecLayersStillCurrent(token, controller)) {
        _kecLayersAdded = false;
      }
    }
  }

  Future<void> _applyKecBorderVisibility() async {
    final controller = _controller;
    if (controller == null || !_kecLayersAdded) return;
    // Hide/show seluruh overlay kecamatan (fill warna + garis + label),
    // bukan garis saja. Hit-test tetap pakai _kecRings lokal.
    try {
      await controller.setLayersVisibility(
        [_kecFillLayerId, _kecLineLayerId, _kecLabelLayerId],
        _showKecBorders,
      );
    } catch (_) {
      // Style remount / layer belum ada: abaikan.
    }
  }

  void _toggleKecBorders() {
    setState(() => _showKecBorders = !_showKecBorders);
    unawaited(_applyKecBorderVisibility());
    unawaited(
      AnalyticsService.instance.logWilayahBordersToggle(show: _showKecBorders),
    );
  }

  Future<void> _pickBasemap() async {
    final picked = await showBasemapPickerSheet(context, selected: _basemap);
    if (picked == null || picked == _basemap || !mounted) return;
    setState(() => _basemap = picked);
    unawaited(
      AnalyticsService.instance.logMapBasemapChange(
        basemap: picked.name,
        entry: 'wilayah',
      ),
    );
  }

  /// Pegman dilepas di [feet] (global): konversi ke LatLng, snap ke jalan
  /// OSM terdekat, konfirmasi, lalu buka Street View di Google Maps.
  /// Titik [global] jatuh di atas kontrol/panel yang menutupi peta?
  bool _overlayHit(GlobalKey key, Offset global, {double pad = 0}) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return false;
    return (box.localToGlobal(Offset.zero) & box.size)
        .inflate(pad)
        .contains(global);
  }

  Future<void> _onPegmanDrop(Offset feet) async {
    if (_streetViewBusy) return;
    final controller = _controller;
    final box = _mapKey.currentContext?.findRenderObject() as RenderBox?;
    if (controller == null || box == null || !box.hasSize) return;
    // Dilepas kembali ke tombolnya / di atas kontrol atau panel = batal.
    final finger = feet + const Offset(0, StreetViewPegman.feetLift);
    if (_overlayHit(_pegmanKey, finger, pad: 12) ||
        _overlayHit(_panelKey, feet) ||
        _overlayHit(_leftColKey, feet, pad: 4)) {
      unawaited(HapticFeedback.selectionClick());
      return;
    }
    final local = box.globalToLocal(feet);
    if (!(Offset.zero & box.size).contains(local)) return;
    if (!mounted) return;
    _streetViewBusy = true;
    try {
      await _runStreetView(controller, local);
    } finally {
      _streetViewBusy = false;
      // Pin menetap selama sheet terbuka dan proses jalan; hilang di akhir.
      if (mounted) {
        setState(() {
          _dropAt = null;
          _dropLoading = false;
        });
      }
    }
  }

  Future<void> _runStreetView(
    MapLibreMapController controller,
    Offset local,
  ) async {
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _dropAt = local;
      _dropSeq++;
      _dropLoading = true;
    });
    final l10n = AppLocalizations.of(context);
    final LatLng drop;
    final List<List<double>> roads;
    try {
      drop = await controller.toLatLng(math.Point(local.dx, local.dy));
      roads = await RoadSnap.load();
    } catch (_) {
      if (mounted) {
        showFToast(
          context: context,
          title: Text(l10n.exploreStreetViewLoadFailed),
        );
      }
      return;
    }
    // Peta bisa mengembalikan NaN saat view belum stabil (mis. baru ganti gaya).
    final snap = drop.latitude.isFinite && drop.longitude.isFinite
        ? RoadSnap.nearest(
            roads,
            drop.latitude,
            drop.longitude,
            maxDistance: double.infinity,
          )
        : null;
    if (snap == null) {
      if (mounted) {
        showFToast(
          context: context,
          title: Text(l10n.exploreStreetViewLoadFailed),
        );
      }
      return;
    }
    // Dekat jalan: geser ke jalan (panorama ada di jalan). Jauh (wisata,
    // pantai, kebun): jangan ditolak, buka di titik asal dan biarkan Google
    // mencari panorama terdekat; user diberi tahu lewat sheet.
    final near = snap.distanceM <= RoadSnap.maxMeters;
    final meters = snap.distanceM.round();
    unawaited(
      AnalyticsService.instance.logStreetviewDrop(
        entry: 'wilayah',
        snapped: near,
        snapDistanceM: meters,
      ),
    );
    if (!mounted) return;
    setState(() => _dropLoading = false);
    if (!near) unawaited(HapticFeedback.heavyImpact());
    final action = await showStreetViewConfirmSheet(
      context,
      meters: meters,
      far: !near,
    );
    if (action == null || !mounted) return;
    setState(() => _dropLoading = true); // pin tetap, spinner lagi
    unawaited(HapticFeedback.lightImpact());
    if (action == StreetViewAction.proposePlace ||
        action == StreetViewAction.proposeUsaha) {
      final place = action == StreetViewAction.proposePlace;
      unawaited(
        AnalyticsService.instance.logStreetviewPropose(
          entry: 'wilayah',
          kind: place ? 'place' : 'usaha',
        ),
      );
      // Koordinat titik asal terisi otomatis di form (create).
      unawaited(
        context.push(
          pathWithPoint(
            place
                ? ExploreRouter.placeContribute.path
                : UsahaRouter.contribute.path,
            drop.latitude,
            drop.longitude,
          ),
        ),
      );
      return;
    }
    final Uri uri;
    if (action == StreetViewAction.map) {
      // Detail tempat: titik asal pilihan user, bukan titik jalan.
      uri = googleMapsUri(drop.latitude, drop.longitude);
    } else if (action == StreetViewAction.route) {
      uri = googleDirectionsUri(drop.latitude, drop.longitude);
    } else if (near) {
      // Menghadap ke titik asal; di bawah ~5 m arah tak bermakna.
      final heading = snap.distanceM >= 5
          ? RoadSnap.bearing(snap.lat, snap.lng, drop.latitude, drop.longitude)
          : null;
      uri = streetViewUri(snap.lat, snap.lng, heading: heading);
    } else {
      uri = streetViewUri(drop.latitude, drop.longitude);
    }
    final opened = await launchExternalUrl(uri);
    if (opened) {
      unawaited(
        AnalyticsService.instance.logStreetviewOpen(
          entry: 'wilayah',
          snapped: near,
          snapDistanceM: meters,
          target: action.name,
        ),
      );
    } else if (mounted) {
      showFToast(
        context: context,
        title: Text(l10n.exploreStreetViewOpenFailed),
      );
    }
  }

  bool get _satellite => _basemap == MapBasemap.satellite;

  /// Label/teks layer wilayah butuh kontras terang di tema gelap dan satelit.
  bool get _lightLabels =>
      Theme.of(context).brightness == Brightness.dark || _satellite;

  void _toggleWisata() {
    setState(() => _showWisata = !_showWisata);
    unawaited(_syncPins());
    unawaited(
      AnalyticsService.instance.logWilayahWisataToggle(show: _showWisata),
    );
  }

  void _toggleUsaha() {
    setState(() => _showUsaha = !_showUsaha);
    unawaited(_syncPins());
    unawaited(
      AnalyticsService.instance.logWilayahUsahaToggle(show: _showUsaha),
    );
  }

  List<Place> _mappableWisata(List<Place> all) => all
      .where((p) => p.category == PlaceCategory.wisata && p.hasCoordinates)
      .toList();

  /// Raster SVG ke PNG kotak [size]px. Jangan `picture.toImage(size,size)`
  /// langsung: viewBox wisata ~729px → konten di luar kanvas 128 → ikon kosong.
  Future<Uint8List?> _rasterMapPinPng(String asset, {int size = 128}) async {
    final info = await vg.loadPicture(SvgAssetLoader(asset), null);
    try {
      final src = info.size;
      if (src.width <= 0 || src.height <= 0) return null;
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final scale = math.min(size / src.width, size / src.height);
      canvas
        ..translate(
          (size - src.width * scale) / 2,
          (size - src.height * scale) / 2,
        )
        ..scale(scale)
        ..drawPicture(info.picture);
      final picture = recorder.endRecording();
      final image = await picture.toImage(size, size);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes?.buffer.asUint8List();
    } finally {
      info.picture.dispose();
    }
  }

  /// Daftarkan PNG pin [asset] sebagai image [imageId]. true = siap dipakai.
  Future<bool> _addPinImage(
    MapLibreMapController controller,
    String asset,
    String imageId,
  ) async {
    try {
      final png = await _rasterMapPinPng(asset);
      if (png == null || !mounted) return false;
      final dpr = MediaQuery.devicePixelRatioOf(context);
      await controller.addImage(imageId, png, false, dpr.clamp(1.0, 3.0));
      return true;
    } catch (e, st) {
      debugPrint('WilayahPage _addPinImage($imageId) error: $e\n$st');
      return false;
    }
  }

  Future<void> _ensurePinImages(MapLibreMapController controller) async {
    if (_showWisata && !_wisataPinImageReady) {
      _wisataPinImageReady = await _addPinImage(
        controller,
        _kWisataMapPinAsset,
        _kWisataMapPinImageId,
      );
    }
    if (_showUsaha && !_usahaPinImageReady) {
      _usahaPinImageReady = await _addPinImage(
        controller,
        _kUsahaMapPinAsset,
        _kUsahaMapPinImageId,
      );
    }
  }

  Future<void> _removePinLayers(MapLibreMapController controller) async {
    for (final id in [
      _pinsClusterCountLayerId,
      _pinsClusterLayerId,
      _pinsPointsLayerId,
    ]) {
      try {
        await controller.removeLayer(id);
      } catch (_) {}
    }
    try {
      await controller.removeSource(_pinsSourceId);
    } catch (_) {}
    _pinsAdded = false;
  }

  Future<void> _syncPins() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;

    if ((!_showWisata && !_showUsaha) || !mounted) {
      await _removePinLayers(controller);
      return;
    }

    final wisata = _showWisata
        ? _mappableWisata(ref.read(placesProvider).value ?? const <Place>[])
        : const <Place>[];
    final usaha = _showUsaha
        ? (ref.read(usahaMapPinsProvider).value ?? const <Usaha>[])
        : const <Usaha>[];
    if (wisata.isEmpty && usaha.isEmpty) {
      await _removePinLayers(controller);
      return;
    }

    await _ensurePinImages(controller);
    if (!mounted) return;

    final colors = context.theme.colors;
    String hex(Color c) =>
        '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final geojson = wilayahPinsFeatureCollection(
      wisata: [
        for (final p in wisata)
          (slug: p.slug, name: p.name, lng: p.lng!, lat: p.lat!),
      ],
      usaha: [
        for (final u in usaha)
          (slug: u.slug, name: u.name, lng: u.lng!, lat: u.lat!),
      ],
    );

    try {
      // Rebuild tiap sync: cluster source tidak bisa diubah flag-nya in-place.
      await _removePinLayers(controller);

      await controller.addSource(
        _pinsSourceId,
        GeojsonSourceProperties(
          data: geojson,
          cluster: true,
          clusterRadius: 50,
          // 16 = cluster tetap sampai zoom 17. Di 14, cluster pecah
          // di zoom 15 saat pin ~90 m masih saling menindih.
          clusterMaxZoom: 16,
        ),
      );

      await controller.addCircleLayer(
        _pinsSourceId,
        _pinsClusterLayerId,
        CircleLayerProperties(
          circleColor: _kBrandNavy,
          circleRadius: [
            'step',
            ['get', 'point_count'],
            12,
            10,
            14,
            25,
            16,
          ],
          circleOpacity: 0.92,
          circleStrokeWidth: 1,
          circleStrokeColor: _kBrandGold,
        ),
        filter: ['has', 'point_count'],
        enableInteraction: false,
      );

      await controller.addSymbolLayer(
        _pinsSourceId,
        _pinsClusterCountLayerId,
        SymbolLayerProperties(
          textField: ['get', 'point_count_abbreviated'],
          textFont: ['Noto Sans Bold'],
          textSize: 15,
          textColor: _kBrandGold,
          textHaloColor: _kBrandNavy,
          textHaloWidth: 1.2,
          textAllowOverlap: true,
        ),
        filter: ['has', 'point_count'],
        enableInteraction: false,
      );

      if ((!_showWisata || _wisataPinImageReady) &&
          (!_showUsaha || _usahaPinImageReady)) {
        await controller.addSymbolLayer(
          _pinsSourceId,
          _pinsPointsLayerId,
          SymbolLayerProperties(
            iconImage: [
              'match',
              ['get', 'kind'],
              'usaha',
              _kUsahaMapPinImageId,
              _kWisataMapPinImageId,
            ],
            // viewBox ikon usaha (545) lebih rapat dari wisata (729) ->
            // di kanvas sama tampil ~1.3x lebih besar. Kecilkan supaya setara.
            iconSize: [
              'match',
              ['get', 'kind'],
              'usaha',
              0.7,
              0.9,
            ],
            iconAnchor: 'bottom',
            textField: ['get', 'name'],
            textFont: ['Noto Sans Regular'],
            textSize: 11,
            // Offset em dari titik pin (bukan dari ujung visual ikon).
            // 1.35 terlalu longgar; 0.45 menempel di bawah tip.
            textOffset: const [0, 0.45],
            textAnchor: 'top',
            textColor: hex(colors.foreground),
            textHaloColor: hex(colors.background),
            textHaloWidth: 1.5,
            iconAllowOverlap: true,
            // Label yang tabrakan disembunyikan, ikon tetap. Tanpa ini
            // MapLibre membuang seluruh pin saat cluster pecah.
            textOptional: true,
            textAllowOverlap: false,
          ),
          filter: [
            '!',
            ['has', 'point_count'],
          ],
          enableInteraction: false,
        );
      } else {
        // Fallback: lingkaran jika raster SVG gagal.
        await controller.addCircleLayer(
          _pinsSourceId,
          _pinsPointsLayerId,
          CircleLayerProperties(
            circleColor: _kBrandNavy,
            circleRadius: 7,
            circleStrokeWidth: 2,
            circleStrokeColor: _kBrandGold,
          ),
          filter: [
            '!',
            ['has', 'point_count'],
          ],
          enableInteraction: false,
        );
      }
      _pinsAdded = true;
    } catch (e, st) {
      debugPrint('WilayahPage _syncPins error: $e\n$st');
      _pinsAdded = false;
    }
  }

  Map<String, dynamic>? _featureMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  /// true = tap pin/cluster (zoom cluster / preview wisata / detail usaha)
  /// sudah ditangani.
  Future<bool> _handlePinMapTap(math.Point<double> point, LatLng latLng) async {
    final controller = _controller;
    if (controller == null || !(_showWisata || _showUsaha) || !_pinsAdded) {
      return false;
    }

    List features;
    try {
      // Kotak ~44dp: jari lebih gampang ketuk cluster/pin daripada titik 1px.
      features = await controller.queryRenderedFeaturesInRect(
        Rect.fromCenter(
          center: Offset(point.x, point.y),
          width: 44,
          height: 44,
        ),
        [_pinsClusterLayerId, _pinsPointsLayerId],
        null,
      );
    } catch (e, st) {
      debugPrint('WilayahPage query wisata features error: $e\n$st');
      return false;
    }
    if (features.isEmpty) return false;

    final feature = _featureMap(features.first);
    if (feature == null) return false;
    final props = _featureMap(feature['properties']) ?? const <String, dynamic>{};

    final isCluster =
        props['cluster'] == true || props.containsKey('point_count');
    if (isCluster) {
      final clusterId = (props['cluster_id'] as num?)?.toInt();
      if (clusterId == null) return true;
      try {
        final zoom = await controller.getClusterExpansionZoom(
          _pinsSourceId,
          clusterId,
        );
        final geom = _featureMap(feature['geometry']);
        final coords = geom?['coordinates'];
        final lng = coords is List && coords.length >= 2
            ? (coords[0] as num).toDouble()
            : latLng.longitude;
        final lat = coords is List && coords.length >= 2
            ? (coords[1] as num).toDouble()
            : latLng.latitude;
        await controller.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(lat, lng), zoom + 0.5),
        );
      } catch (e, st) {
        debugPrint('WilayahPage cluster expand error: $e\n$st');
      }
      return true;
    }

    final slug = props['slug'] as String?;
    if (slug == null || slug.isEmpty || !mounted) return true;
    if (props['kind'] == 'usaha') {
      // Detail usaha mencatat usaha_open sendiri (usaha_detail_page).
      unawaited(context.push(UsahaRouter.detailPath(slug)));
      return true;
    }
    final place = _mappableWisata(
      ref.read(placesProvider).value ?? const <Place>[],
    ).where((p) => p.slug == slug).firstOrNull;
    if (place == null || !mounted) return true;
    _showWisataPreview(place);
    return true;
  }

  void _showWisataPreview(Place place) {
    unawaited(
      showFSheet<void>(
        context: context,
        useRootNavigator: true,
        side: FLayout.btt,
        mainAxisMaxRatio: null,
        builder: (sheetContext) => _WisataPreviewSheet(
          place: place,
          onOpenDetail: () {
            Navigator.of(sheetContext).pop();
            _openWisataDetail(place);
          },
        ),
      ),
    );
  }

  void _openWisataDetail(Place place) {
    unawaited(
      AnalyticsService.instance.logPoiOpen(
        slug: place.slug,
        category: place.category.name,
        entry: 'wilayah_pin',
      ),
    );
    context.push(
      ExploreRouter.place.path.replaceFirst(':slug', place.slug),
      extra: 'pin',
    );
  }

  /// Lepas desa aktif saja: kecamatan + polygon desa tetap, kartu balik ke
  /// mode kecamatan. [source]: `button` (kembali) atau `tap` (tap ulang).
  void _deselectDesa({required String source}) {
    final desaId = _selectedDesaId;
    if (desaId == null) return;
    setState(() => _selectedDesaId = null);
    unawaited(_applyDesaSelection());
    unawaited(
      AnalyticsService.instance.logWilayahDesaDeselect(
        desaId: desaId,
        source: source,
      ),
    );
  }

  void _clearSelection() {
    setState(() {
      _selectedKecId = null;
      _selectedDesaId = null;
      _desaShownForKec = null;
      _desaRings.clear();
    });
    unawaited(_clearDesaLayers());
    unawaited(_applyKecColors());
  }

  /// Label nama kecamatan: symbol layer dari point centroid per feature.
  /// Sumbernya geojson yang sama (MapLibre otomatis pakai centroid polygon).
  /// textFont wajib font yang di-serve OpenFreeMap ("Noto Sans Regular");
  /// default plugin ("Open Sans Regular") 404 -> label tidak muncul.
  Future<void> _addKecLabelLayer() async {
    final controller = _controller;
    if (controller == null || !_kecLayersAdded) return;
    final isDark = _lightLabels;
    try {
      await controller.addSymbolLayer(
        _kecSourceId,
        _kecLabelLayerId,
        SymbolLayerProperties(
          textField: ['get', 'name'],
          textFont: ['Noto Sans Regular'],
          textSize: 10,
          textColor: isDark ? '#f9fafb' : '#1f2937',
          textHaloColor: isDark ? '#111827' : '#ffffff',
          textHaloWidth: 1.2,
          textAllowOverlap: false,
        ),
        enableInteraction: false,
      );
    } catch (_) {
      // Symbol layer gagal (style belum siap dsb.): polygon tetap jalan.
    }
  }

  /// Load (atau ganti) desa polygons untuk kecamatan yang dipilih.
  ///
  /// Kunci = slug geojson (bukan ULID katalog). Dipanggil dari tap peta
  /// langsung supaya ADM4 tidak tergantung `selected` dari API.
  Future<void> _loadDesaGeoJson(String kecSlug) async {
    // Sudah selesai untuk kecamatan ini (layer ada, atau memang 0 desa).
    if (_desaShownForKec == kecSlug &&
        ((_desaLayersAdded && _desaSyncedForKec == kecSlug) ||
            _desaRings.isEmpty)) {
      return;
    }
    // Rings sudah di-cache, tinggal sync (mis. style baru siap / remount).
    if (_desaShownForKec == kecSlug && _desaRings.isNotEmpty) {
      if (_styleReady &&
          (!_desaLayersAdded || _desaSyncedForKec != kecSlug)) {
        await _syncDesaLayers(kecSlug, _desaLoadToken);
      }
      return;
    }
    final token = ++_desaLoadToken;
    _desaBusy.value = true;
    try {
      final geojson = await _loadAdm4();
      if (geojson == null) return;
      final rings = RegionGeometry.ringsFor(geojson, kecSlug);

      // Request lama sudah tergantikan (tap kecamatan cepat): jangan
      // menampilkan polygon yang sudah tak dipilih (#106).
      if (!mounted || token != _desaLoadToken) return;
      setState(() {
        _desaRings.clear();
        _desaRings.addAll(rings);
        _desaShownForKec = kecSlug;
      });
      await _syncDesaLayers(kecSlug, token);
    } catch (_) {
      // Asset hilang/korup: tampilkan list saja tanpa polygon desa.
      if (mounted && token == _desaLoadToken && _desaShownForKec == kecSlug) {
        setState(() => _desaShownForKec = null);
      }
    } finally {
      // Yang terbaru saja yang boleh menurunkan spinner.
      if (mounted && token == _desaLoadToken) _desaBusy.value = false;
    }
  }

  /// Buang layer desa + batalkan request in-flight (saat unselect kecamatan).
  Future<void> _clearDesaLayers() async {
    _desaLoadToken++;
    if (mounted) _desaBusy.value = false;
    if (_desaSyncInFlight) return;
    final controller = _controller;
    if (controller == null || !_desaLayersAdded) {
      _desaLayersAdded = false;
      _desaSyncedForKec = null;
      return;
    }
    try {
      await controller.removeLayer(_desaFillLayerId);
      await controller.removeLayer(_desaLineLayerId);
      await controller.removeLayer(_desaLabelLayerId);
    } catch (_) {}
    try {
      await controller.removeSource(_desaSourceId);
    } catch (_) {}
    _desaLayersAdded = false;
    _desaSyncedForKec = null;
  }

  /// Fokus kamera ke bbox ring kecamatan (offline, tanpa katalog API).
  Future<void> _focusKecamatan(String kecSlug) async {
    await _fitRings(_kecRings[kecSlug]);
  }

  /// Fit kamera ke extent polygon. Fallback zoom tetap bila ring kosong.
  Future<void> _fitRings(List<List<List<double>>>? rings) async {
    final controller = _controller;
    if (controller == null || rings == null || rings.isEmpty) return;
    final extent = RegionGeometry.extentOf(rings);
    if (extent == null) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(extent.minLat, extent.minLng),
          northeast: LatLng(extent.maxLat, extent.maxLng),
        ),
        left: SambasMapConfig.wilayahFitPadLeft,
        top: SambasMapConfig.wilayahFitPadTop,
        right: SambasMapConfig.wilayahFitPadRight,
        bottom: SambasMapConfig.wilayahFitPadBottom,
      ),
    );
  }

  /// Decode ADM4 sekali (single-flight) - dipakai _loadDesaGeoJson & _syncDesaLayers.
  Future<Map<String, dynamic>?> _loadAdm4() {
    if (_adm4Failed) return Future.value(null);
    final cached = _adm4Cache;
    if (cached != null) return Future.value(cached);
    return _adm4Future ??= _decodeAdm4();
  }

  Future<Map<String, dynamic>?> _decodeAdm4() async {
    try {
      final raw = await rootBundle.loadString(
        'assets/data/regions-adm4.geojson',
      );
      final geojson = jsonDecode(raw);
      if (geojson is! Map<String, dynamic>) {
        throw const FormatException('regions-adm4.geojson bukan object');
      }
      _adm4Cache = geojson;
      return geojson;
    } catch (_) {
      // Korup/hilang sekali = korup selamanya di sesi ini: list desa tetap
      // jalan tanpa polygon, tanpa decode ulang per build.
      _adm4Failed = true;
      return null;
    } finally {
      _adm4Future = null;
    }
  }

  /// Ganti isi source desa: remove layer+source lama lalu add ulang bila
  /// ada ring untuk kecamatan ini. Aman dipanggil ulang (idempotent).
  Future<void> _syncDesaLayers(String kecSlug, int token) async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;
    // Serialisasi native remove/add source agar tidak tumpang-tindih
    // (duplicate source -> hapus layer -> retry loop / glitch kedap-kedip).
    if (_desaSyncInFlight) return;
    if (_desaLayersAdded && _desaSyncedForKec == kecSlug) return;
    _desaSyncInFlight = true;
    final isDark = _lightLabels;
    try {
      // Hapus layer lama dulu (layer harus dibuang sebelum source).
      if (_desaLayersAdded) {
        try {
          await controller.removeLayer(_desaFillLayerId);
          await controller.removeLayer(_desaLineLayerId);
          await controller.removeLayer(_desaLabelLayerId);
        } catch (_) {}
        try {
          await controller.removeSource(_desaSourceId);
        } catch (_) {}
        _desaLayersAdded = false;
        _desaSyncedForKec = null;
      }

      // Ganti request terjadi saat menunggu remove: berhenti - layer lama
      // sudah bersih dan sync terbaru yang akan mengisi (#106).
      if (token != _desaLoadToken) return;
      if (_desaRings.isEmpty) return;

      final geojson = await _loadAdm4();
      if (geojson == null || token != _desaLoadToken) return;
      final feats = geojson['features'];
      if (feats is! List) return;

      final filteredFeats = feats.where((f) {
        if (f is! Map || f['properties'] is! Map) return false;
        final props = f['properties'] as Map;
        return props['parentId'] == kecSlug;
      }).toList();
      if (filteredFeats.isEmpty) return;

      final desaGeoJson = RegionGeometry.sanitizeFeatureCollection({
        'type': 'FeatureCollection',
        'features': filteredFeats,
      });
      await controller.addGeoJsonSource(_desaSourceId, desaGeoJson);
      await controller.addFillLayer(
        _desaSourceId,
        _desaFillLayerId,
        // Warna + opacity dari add time (default fill-color = hitam).
        FillLayerProperties(
          fillColor: _desaFillColor,
          fillOpacity: _satellite ? 0 : 0.25,
        ),
        enableInteraction: false,
      );
      await controller.addLineLayer(
        _desaSourceId,
        _desaLineLayerId,
        const LineLayerProperties(lineColor: '#ffffff', lineWidth: 0.8),
        enableInteraction: false,
      );
      // Fill+line cukup untuk "desa tampil". Label terpisah: gagal font/
      // symbol tidak boleh menghapus polygon (pola sama _addKecLabelLayer).
      _desaLayersAdded = true;
      _desaSyncedForKec = kecSlug;
      try {
        await controller.addSymbolLayer(
          _desaSourceId,
          _desaLabelLayerId,
          SymbolLayerProperties(
            textField: ['get', 'name'],
            textFont: ['Noto Sans Regular'],
            textSize: 9,
            textColor: isDark ? '#f9fafb' : '#1f2937',
            textHaloColor: isDark ? '#111827' : '#ffffff',
            textHaloWidth: 1.1,
            textAllowOverlap: false,
          ),
          enableInteraction: false,
        );
      } catch (_) {}
      await _applyDesaSelection();
    } catch (e, st) {
      debugPrint('WilayahPage _syncDesaLayers error: $e\n$st');
      // Gagal di tengah: buang layer setengah jadi supaya state selalu
      // konsisten dengan peta (#106). Lepas _desaShownForKec supaya
      // tap/build bisa retry (bukan stuck selamanya).
      try {
        await controller.removeLayer(_desaFillLayerId);
        await controller.removeLayer(_desaLineLayerId);
        await controller.removeLayer(_desaLabelLayerId);
      } catch (_) {}
      try {
        await controller.removeSource(_desaSourceId);
      } catch (_) {}
      _desaLayersAdded = false;
      _desaSyncedForKec = null;
      if (token == _desaLoadToken && _desaShownForKec == kecSlug) {
        _desaShownForKec = null;
      }
    } finally {
      _desaSyncInFlight = false;
      if (mounted && _styleReady) {
        final latestKec = _desaShownForKec;
        if (latestKec == null && _desaLayersAdded) {
          unawaited(_clearDesaLayers());
        } else if (latestKec != null &&
            _desaRings.isNotEmpty &&
            (!_desaLayersAdded || _desaSyncedForKec != latestKec)) {
          unawaited(_syncDesaLayers(latestKec, _desaLoadToken));
        }
      }
    }
  }

  /// Warna palet per kecamatan + highlight kuning untuk yang terpilih.
  Future<void> _applyKecColors() async {
    final controller = _controller;
    if (controller == null || !_kecLayersAdded) return;
    try {
      final entries = _kecRings.keys.toList();
      final match = [
        for (var i = 0; i < entries.length; i++)
          [
            '==',
            ['get', 'id'],
            entries[i],
          ],
      ];
      final colors = [
        for (var i = 0; i < entries.length; i++) kecColor(entries[i]),
      ];
      if (_satellite) {
        // Satelit: tanpa warna isi. Kecamatan aktif ditandai garis emas tebal.
        final sel = _selectedKecId;
        await controller.setLayerProperties(
          _kecFillLayerId,
          const FillLayerProperties(fillOpacity: 0),
        );
        await controller.setLayerProperties(
          _kecLineLayerId,
          LineLayerProperties(
            lineColor: sel == null
                ? '#ffffff'
                : [
                    'case',
                    ['==', ['get', 'id'], sel],
                    _kBrandGold,
                    '#ffffff',
                  ],
            lineWidth: sel == null
                ? 1.2
                : [
                    'case',
                    ['==', ['get', 'id'], sel],
                    2.5,
                    1.2,
                  ],
          ),
        );
        return;
      }
      await controller.setLayerProperties(
        _kecFillLayerId,
        FillLayerProperties(
          fillOpacity: 0.3,
          fillColor: [
            'case',
            if (_selectedKecId != null) ...[
              [
                '==',
                ['get', 'id'],
                _selectedKecId,
              ],
              _fillColorSelected,
            ],
            // match/color bergantian: match0, color0, match1, color1, ...
            for (var i = 0; i < entries.length; i++) ...[match[i], colors[i]],
            _fillColorBase,
          ],
        ),
      );
    } catch (_) {}
  }

  /// Warna polygon desa terpilih.
  Future<void> _applyDesaSelection() async {
    final controller = _controller;
    if (controller == null || !_desaLayersAdded) return;
    try {
      if (_satellite) {
        // Satelit: tanpa warna isi. Desa aktif ditandai garis cyan tebal.
        final sel = _selectedDesaId;
        await controller.setLayerProperties(
          _desaFillLayerId,
          const FillLayerProperties(fillOpacity: 0),
        );
        await controller.setLayerProperties(
          _desaLineLayerId,
          LineLayerProperties(
            lineColor: sel == null
                ? '#ffffff'
                : [
                    'case',
                    ['==', ['get', 'id'], sel],
                    '#22d3ee',
                    '#ffffff',
                  ],
            lineWidth: sel == null
                ? 0.8
                : [
                    'case',
                    ['==', ['get', 'id'], sel],
                    3.5,
                    0.8,
                  ],
          ),
        );
        return;
      }
      await controller.setLayerProperties(
        _desaFillLayerId,
        FillLayerProperties(
          fillOpacity: 0.25,
          fillColor: _selectedDesaId == null
              ? _desaFillColor
              : [
                  'case',
                  [
                    '==',
                    ['get', 'id'],
                    _selectedDesaId,
                  ],
                  _desaFillColorSelected,
                  _desaFillColor,
                ],
        ),
      );
    } catch (_) {}
  }

  void _onTap(math.Point<double> point, LatLng latLng) {
    unawaited(_handleMapTap(point, latLng));
  }

  Future<void> _handleMapTap(math.Point<double> point, LatLng latLng) async {
    // Pin/cluster wisata di atas hit-test polygon.
    if (await _handlePinMapTap(point, latLng)) return;

    // Cek desa dulu jika layer desa aktif
    String? hit;
    if (_desaLayersAdded && _desaRings.isNotEmpty) {
      hit = RegionGeometry.hitTest(
        latLng.latitude,
        latLng.longitude,
        _desaRings,
      );
      if (hit != null) {
        if (hit == _selectedDesaId) {
          _deselectDesa(source: 'tap');
          return;
        }
        setState(() => _selectedDesaId = hit);
        unawaited(_applyDesaSelection());
        unawaited(AnalyticsService.instance.logWilayahDesaSelect(desaId: hit));
        return;
      }
    }
    // Fallback ke kecamatan
    hit = RegionGeometry.hitTest(latLng.latitude, latLng.longitude, _kecRings);
    if (hit == _selectedKecId) return;
    if (hit != null) {
      unawaited(AnalyticsService.instance.logWilayahKecSelect(kecId: hit));
      setState(() {
        _selectedKecId = hit;
        _selectedDesaId = null;
      });
      unawaited(_applyKecColors());
      // Load ADM4 dari slug geojson langsung - jangan tunggu katalog API
      // resolve `selected` (regresi setelah id=ULID / slug split).
      unawaited(_loadDesaGeoJson(hit));
      unawaited(_focusKecamatan(hit));
      return;
    }
    // Tap di luar semua polygon: lepas seleksi + layer desa.
    _clearSelection();
  }

  /// Buka bottomsheet modal (search + daftar desa + places). Modal menutup
  /// peta sementara; tinggi ikut isi (scroll), tutup via drag/barrier -
  /// kartu di peta tetap ringkas dan tak bisa memenuhi layar (#106).
  void _openDesaSheet() {
    final selected =
        (ref.read(regionsKecamatanProvider).value ?? const <Region>[])
            .where((k) => k.slug == _selectedKecId)
            .firstOrNull;
    unawaited(
      showFSheet<void>(
        context: context,
        useRootNavigator: true,
        side: FLayout.btt,
        // null tanpa batas ratio: child scrollable -> sheet ikut isi
        // (pola forui untuk sheet berisi scrollable).
        mainAxisMaxRatio: null,
        builder: (context) => WilayahSheet(
          selected: selected,
          initialDesaId: _selectedDesaId,
          onPickSearchedDesa: _pickSearchedDesa,
          onDesaTap: (desa) {
            setState(() => _selectedDesaId = desa.slug);
            unawaited(_applyDesaSelection());
            unawaited(
              AnalyticsService.instance.logWilayahDesaSelect(desaId: desa.slug),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kecamatanAsync = ref.watch(regionsKecamatanProvider);
    final desaAsync = ref.watch(regionsProvider);
    // Watch supaya pin ikut refresh saat CDN places selesai load.
    ref.watch(placesProvider);
    ref.listen(placesProvider, (prev, next) {
      if (!_showWisata || !next.hasValue) return;
      unawaited(_syncPins());
    });
    // Usaha hanya di-fetch saat toggle aktif (tidak ada katalog statis).
    if (_showUsaha) {
      ref.listen(usahaMapPinsProvider, (prev, next) {
        if (!next.hasValue) return;
        unawaited(_syncPins());
      });
    }
    final kecamatan = kecamatanAsync.value ?? const <Region>[];
    final selected = kecamatan.where((k) => k.slug == _selectedKecId).firstOrNull;
    final desaOfSelected = selected == null
        ? const <Region>[]
        : (desaAsync.value ?? const <Region>[])
              .where((r) => r.parentId == selected.id)
              .toList();

    return FScaffold(
      childPad: false,
      child: Stack(
        children: [
          // Peta full-bleed sampai belakang status bar.
          Positioned.fill(
            child: SambasMapView(
              key: _mapKey,
              basemap: _basemap,
              initialCameraPosition: selected == null
                  ? CameraPosition(target: LatLng(1.5227, 109.3266), zoom: 8.6)
                  : CameraPosition(
                      target: LatLng(
                        selected.lat ?? 1.36,
                        selected.lng ?? 109.31,
                      ),
                      zoom: SambasMapConfig.kecamatanZoom,
                    ),
              onMapCreated: (c) {
                _controller = c;
                // Remount (ganti tema) = instance map baru: state layer
                // instance lama tidak berlaku, semua harus di-add ulang.
                _styleReady = false;
                _kecLayersToken++;
                _kecLayersAdded = false;
                _desaLayersAdded = false;
                _desaSyncedForKec = null;
                _pinsAdded = false;
                _wisataPinImageReady = false;
                _usahaPinImageReady = false;
                _maybeAddKecLayers();
              },
              onStyleLoaded: () {
                _styleReady = true;
                _maybeAddKecLayers();
                // Desa yang tadi terbuka ikut di-add ulang di instance baru.
                final kec = _selectedKecId;
                if (kec != null) {
                  unawaited(_loadDesaGeoJson(kec));
                }
                if (_showWisata || _showUsaha) {
                  unawaited(_syncPins());
                }
              },
              onMapClick: _onTap,
              analyticsEntry: 'wilayah',
            ),
          ),
          if (_dropAt case final at?)
            StreetViewDropMarker(
              key: ValueKey(_dropSeq),
              at: at,
              loading: _dropLoading,
              scale: MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3),
            ),
          // Kanan, di bawah kompas MapLibre: pegman Street View.
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8 + 56,
            right: 12,
            child: StreetViewPegman(
              key: _pegmanKey,
              tooltip: l10n.exploreStreetViewTooltip,
              onTap: () => showFToast(
                context: context,
                title: Text(l10n.exploreStreetViewHint),
              ),
              onDrop: _onPegmanDrop,
            ),
          ),
          // Kolom kiri: back + toggle tema + batas + wisata (layout sama
          // pins_page - kompas MapLibre di kanan atas).
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 12,
            child: Column(
              key: _leftColKey,
              children: [
                IconButton(
                  tooltip: l10n.commonBack,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/explore'),
                  style: floatingOverlayIconButtonStyle(context),
                  icon: const Icon(FLucideIcons.arrowLeft, size: 20),
                ),
                const SizedBox(height: 6),
                IconButton(
                  tooltip: Theme.of(context).brightness == Brightness.dark
                      ? l10n.exploreMapToggleLight
                      : l10n.exploreMapToggleDark,
                  onPressed: () => ref
                      .read(themeModeControllerProvider.notifier)
                      .toggle(Theme.of(context).brightness),
                  style: floatingOverlayIconButtonStyle(context),
                  icon: Icon(
                    Theme.of(context).brightness == Brightness.dark
                        ? FLucideIcons.sun
                        : FLucideIcons.moon,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 6),
                IconButton(
                  tooltip: l10n.exploreMapStyleTitle,
                  onPressed: _pickBasemap,
                  style: floatingOverlayIconButtonStyle(context),
                  icon: Icon(
                    _basemap == MapBasemap.satellite
                        ? FLucideIcons.satellite
                        : FLucideIcons.layers,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 6),
                IconButton(
                  tooltip: _showKecBorders
                      ? l10n.wilayahToggleBordersHide
                      : l10n.wilayahToggleBordersShow,
                  onPressed: _toggleKecBorders,
                  style: floatingOverlayIconButtonStyle(context),
                  // Ikon sama menu Eksplorasi (explore_icons/wilayah.svg).
                  icon: Opacity(
                    opacity: _showKecBorders ? 1 : 0.4,
                    child: SvgPicture.asset(
                      'assets/images/explore_icons/wilayah.svg',
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                IconButton(
                  tooltip: _showWisata
                      ? l10n.wilayahToggleWisataHide
                      : l10n.wilayahToggleWisataShow,
                  onPressed: _toggleWisata,
                  style: floatingOverlayIconButtonStyle(context),
                  // Ikon sama menu Eksplorasi (explore_icons/wisata.svg).
                  icon: Opacity(
                    opacity: _showWisata ? 1 : 0.4,
                    child: SvgPicture.asset(
                      'assets/images/explore_icons/wisata.svg',
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                IconButton(
                  tooltip: _showUsaha
                      ? l10n.wilayahToggleUsahaHide
                      : l10n.wilayahToggleUsahaShow,
                  onPressed: _toggleUsaha,
                  style: floatingOverlayIconButtonStyle(context),
                  // Ikon sama menu Eksplorasi (explore_icons/usaha.svg).
                  icon: Opacity(
                    opacity: _showUsaha ? 1 : 0.4,
                    child: SvgPicture.asset(
                      'assets/images/explore_icons/usaha.svg',
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: SafeArea(
                bottom: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FBadge(
                      variant: FBadgeVariant.secondary,
                      child: Text(
                        selected == null
                            ? l10n.wilayahTapKecamatan
                            : _selectedDesaId != null
                            ? l10n.regionDesaTitle(
                                desaOfSelected
                                        .where((d) => d.slug == _selectedDesaId)
                                        .firstOrNull
                                        ?.name ??
                                    _selectedDesaId!,
                              )
                            : l10n.regionKecamatanTitle(selected.name),
                      ),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: _desaBusy,
                      builder: (_, busy, _) => AnimatedSwitcher(
                        duration: const Duration(milliseconds: 150),
                        child: !busy
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: FBadge(
                                  variant: FBadgeVariant.secondary,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const FCircularProgress(size: .xs),
                                      const Gap(6),
                                      Text(l10n.wilayahDesaBoundaryLoading),
                                    ],
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Kartu ringkas di peta: tinggi fixed, tak mungkin memenuhi
          // layar (akar bug #106). Daftar desa/cari/places -> bottomsheet.
          // Landscape: lebar dibatasi [_kPanelMaxWidth], bukan selebar layar.
          Positioned(
            left: MediaQuery.paddingOf(context).left + 12,
            right: MediaQuery.paddingOf(context).right + 12,
            bottom: MediaQuery.paddingOf(context).bottom + 8,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                key: _panelKey,
                constraints: const BoxConstraints(maxWidth: _kPanelMaxWidth),
                child: _CompactPanel(
                  selected: selected,
                  loading: desaAsync.isLoading,
                  desaOfSelected: desaOfSelected,
                  selectedDesaId: _selectedDesaId,
                  onOpenKecDetail: (kec) => unawaited(
                    context.push(
                      ExploreRouter.kecamatan.path.replaceFirst(
                        ':slug',
                        kec.slug,
                      ),
                    ),
                  ),
                  onOpenDesaDetail: (desa) => _pushDesaDetail(context, desa),
                  onOpenSheet: _openDesaSheet,
                  onClearSelection: _clearSelection,
                  onBackToKec: () => _deselectDesa(source: 'button'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Isi bottomsheet modal Wilayah: search lintas kecamatan + daftar desa +
/// places. Konsumsi data sendiri (watch provider) supaya selalu segar saat
/// terbuka; daftar tak lagi tumbuh tak terbatas di panel peta (#106).
class WilayahSheet extends ConsumerStatefulWidget {
  const WilayahSheet({
    super.key,
    required this.selected,
    required this.initialDesaId,
    required this.onPickSearchedDesa,
    required this.onDesaTap,
  });

  /// Kecamatan yang dibuka saat sheet (beku: modal menutup peta).
  final Region? selected;

  /// Sorot desa yang sudah terpilih saat sheet dibuka.
  final String? initialDesaId;
  final Future<void> Function(Region desa, Region kec) onPickSearchedDesa;
  final void Function(Region) onDesaTap;

  @override
  ConsumerState<WilayahSheet> createState() => _WilayahSheetState();
}

class _WilayahSheetState extends ConsumerState<WilayahSheet> {
  String _query = '';
  String? _selectedDesaId;
  _SheetTab _tab = _SheetTab.desa;

  @override
  void initState() {
    super.initState();
    _selectedDesaId = widget.initialDesaId;
  }

  /// Hasil cari desa (lintas kecamatan): min 2 huruf, maks 8 hasil.
  static List<(Region, Region)> _resultsFor(
    String query,
    List<Region>? kecamatan,
    List<Region>? desa,
  ) {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const [];
    final kecById = {for (final k in kecamatan ?? const <Region>[]) k.id: k};
    final results = <(Region, Region)>[];
    for (final d in desa ?? const <Region>[]) {
      if (d.type != RegionType.desa) continue;
      final parent = kecById[d.parentId];
      if (parent != null && d.name.toLowerCase().contains(q)) {
        results.add((d, parent));
      }
      if (results.length >= 8) break;
    }
    return results;
  }

  void _openKecDetail(Region kec) => unawaited(
    context.push(ExploreRouter.kecamatan.path.replaceFirst(':slug', kec.slug)),
  );

  void _openDesaDetail(Region desa) => _pushDesaDetail(context, desa);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final kec = widget.selected;
    final kecamatanAsync = ref.watch(regionsKecamatanProvider);
    final desaAsync = ref.watch(regionsProvider);
    final placesAsync = ref.watch(placesProvider);
    final loading = desaAsync.isLoading;
    final desaOfSelected = kec == null
        ? const <Region>[]
        : (desaAsync.value ?? const <Region>[])
              .where((r) => r.parentId == kec.id)
              .toList();
    final searchResults = _resultsFor(
      _query,
      kecamatanAsync.value,
      desaAsync.value,
    );
    final placesOfKec = (placesAsync.value ?? const <Place>[])
        .where((p) => kec != null && p.regionId == kec.id)
        .toList();
    // Wisata saja (kuliner punya halaman sendiri).
    final wisataOfKec = placesOfKec
        .where((p) => p.category == PlaceCategory.wisata)
        .toList();

    // Gaya kartu sama dengan _PlaceCard (pins_page): radius 16 + border flat.
    final radius = BorderRadius.circular(16);
    return SingleChildScrollView(
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.colors.background,
            borderRadius: radius,
            border: Border.fromBorderSide(
              BorderSide(color: theme.colors.border),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cari desa lintas kecamatan. Hasil: tap -> peta fokus + sheet
              // tertutup supaya polygon terpilih langsung terlihat.
              FTextField(
                control: FTextFieldControl.managed(
                  onChange: (v) => setState(() => _query = v.text),
                ),
                hint: AppLocalizations.of(context).wilayahSearchVillageHint,
                clearable: (value) => value.text.isNotEmpty,
                prefixBuilder: (context, style, variants) =>
                    FTextField.prefixIconBuilder(
                      context,
                      style,
                      variants,
                      const Icon(FLucideIcons.search),
                    ),
              ),
              if (searchResults.isNotEmpty) ...[
                const Gap(4),
                Container(
                  decoration: BoxDecoration(
                    color: theme.colors.muted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      for (final (desa, parent) in searchResults)
                        InkWell(
                          onTap: () {
                            unawaited(widget.onPickSearchedDesa(desa, parent));
                            if (mounted) {
                              Navigator.of(context).maybePop();
                            }
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  FLucideIcons.mapPin,
                                  size: 13,
                                  color: theme.colors.primary,
                                ),
                                const Gap(8),
                                Expanded(
                                  child: Text(
                                    desa.name,
                                    style: theme.typography.body.sm,
                                  ),
                                ),
                                Text(
                                  parent.name,
                                  style: theme.typography.body.xs.copyWith(
                                    color: theme.colors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const Gap(8),
              if (kec == null)
                Text(
                  l10n.wilayahTapKecamatanHint,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                )
              else ...[
                Text(
                  _selectedDesaId != null
                      ? l10n.regionDesaTitle(
                          desaOfSelected
                                  .where((d) => d.slug == _selectedDesaId)
                                  .firstOrNull
                                  ?.name ??
                              _selectedDesaId ??
                              '',
                        )
                      : l10n.regionKecamatanTitle(kec.name),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(4),
                Text(
                  switch (_tab) {
                    _SheetTab.desa => loading
                        ? l10n.wilayahLoadingVillage
                        : l10n.wilayahDesaCount(desaOfSelected.length),
                    _SheetTab.wisata => l10n.wilayahWisataCount(
                      wisataOfKec.length,
                    ),
                    _SheetTab.usaha => l10n.wilayahUsahaInKecamatan,
                    _SheetTab.acara => l10n.wilayahAcaraInKecamatan,
                  },
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(8),
                _SheetChips(selected: _tab, onChanged: _onTabChanged),
                const Gap(8),
                _tabBody(kec, desaOfSelected, wisataOfKec, loading),
                const Gap(8),
                Row(
                  children: [
                    SmallButton(
                      label: l10n.commonClose,
                      variant: FButtonVariant.primary,
                      onPress: () => Navigator.of(context).maybePop(),
                    ),
                    const Gap(8),
                    SmallButton(
                      label: l10n.wilayahKecamatanProfile,
                      onPress: () => _openKecDetail(kec),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onTabChanged(_SheetTab next) {
    if (next == _tab) return;
    // Ganti filter terasa instan di jari (konsisten chips feed home).
    HapticFeedback.selectionClick();
    unawaited(AnalyticsService.instance.logWilayahSheetTab(tab: next.name));
    setState(() => _tab = next);
  }

  /// Body per chip. Provider usaha/acara hanya di-watch di cabang aktif -
  /// fetch terjadi saat chip pertama dibuka (autoDispose family, lazy).
  /// Empty/loading pakai [_sheetTabSlot] supaya tinggi sheet tidak turun
  /// saat ganti kategori (mis. Desa berisi → Wisata kosong).
  Widget _tabBody(
    Region kec,
    List<Region> desaOfSelected,
    List<Place> wisataOfKec,
    bool loading,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final muted = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
    );
    switch (_tab) {
      case _SheetTab.desa:
        if (loading) {
          return _sheetTabSlot(Text(l10n.wilayahLoadingVillageList, style: muted));
        }
        if (desaOfSelected.isEmpty) {
          return _sheetTabSlot(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.wilayahVillageListFailed,
                  style: muted,
                ),
                const Gap(4),
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: () => ref.invalidate(regionsProvider),
                  child: Text(l10n.wilayahReload),
                ),
              ],
            ),
          );
        }
        return _DesaList(
          desa: desaOfSelected,
          selectedDesaId: _selectedDesaId,
          onDesaTap: (desa) {
            setState(() => _selectedDesaId = desa.slug);
            widget.onDesaTap(desa);
          },
          onOpenDesaDetail: _openDesaDetail,
        );
      case _SheetTab.wisata:
        if (wisataOfKec.isEmpty) {
          return _sheetTabSlot(Text(l10n.wilayahNoWisata, style: muted));
        }
        return _PlacesList(places: wisataOfKec);
      case _SheetTab.usaha:
        final async = ref.watch(
          usahaBrowseProvider(UsahaBrowseQuery(regionId: kec.id)),
        );
        if (async.isLoading) {
          return _sheetTabSlot(Text(l10n.wilayahLoadingUsaha, style: muted));
        }
        final items = async.value?.items ?? const [];
        if (items.isEmpty) {
          return _sheetTabSlot(Text(l10n.wilayahNoUsaha, style: muted));
        }
        return _UsahaList(items: items);
      case _SheetTab.acara:
        final async = ref.watch(
          eventBrowseProvider(EventBrowseQuery(regionId: kec.id)),
        );
        if (async.isLoading) {
          return _sheetTabSlot(Text(l10n.wilayahLoadingAcara, style: muted));
        }
        final items = async.value?.items ?? const [];
        if (items.isEmpty) {
          return _sheetTabSlot(Text(l10n.wilayahNoAcara, style: muted));
        }
        return _CappedScrollList(
          itemCount: items.length,
          itemBuilder: (context, i) => EventMiniTile(event: items[i]),
        );
    }
  }

  /// Slot tinggi tetap untuk placeholder loading/empty - samakan dengan
  /// [_kWilayahSheetListHeight] agar ganti chip tidak mengecilkan sheet.
  Widget _sheetTabSlot(Widget child) => SizedBox(
        height: _kWilayahSheetListHeight,
        width: double.infinity,
        child: Align(alignment: Alignment.topLeft, child: child),
      );
}

/// Chip tab isi sheet: gaya sama dengan chips kategori feed home
/// (_FeedCategoryChips) - FButton xs, primary saat aktif, outline saat tidak.
enum _SheetTab { desa, wisata, usaha, acara }

class _SheetChips extends StatelessWidget {
  const _SheetChips({required this.selected, required this.onChanged});

  final _SheetTab selected;
  final ValueChanged<_SheetTab> onChanged;

  String _labelOf(AppLocalizations l10n, _SheetTab tab) => switch (tab) {
    _SheetTab.desa => l10n.profileVillageLabel,
    _SheetTab.wisata => l10n.placeTypeWisata,
    _SheetTab.usaha => l10n.usahaTitle,
    _SheetTab.acara => l10n.feedKindEvent,
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        // Key khusus test: sheet punya ListView lain (daftar desa/places).
        key: const ValueKey('wilayah_sheet_chips'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: _SheetTab.values.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final tab = _SheetTab.values[i];
          final isSelected = tab == selected;
          return FButton(
            size: .xs,
            variant: isSelected
                ? FButtonVariant.primary
                : FButtonVariant.outline,
            onPress: () => onChanged(tab),
            child: Text(_labelOf(AppLocalizations.of(context), tab)),
          );
        },
      ),
    );
  }
}

/// Daftar usaha ringkas di sheet: row gaya _PlacesList (icon + nama +
/// chevron), tap = halaman detail usaha.
class _UsahaList extends StatelessWidget {
  const _UsahaList({required this.items});

  final List<Usaha> items;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return _CappedScrollList(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final u = items[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: InkWell(
            onTap: () =>
                unawaited(context.push(UsahaRouter.detailPath(u.slug))),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Icon(
                  FLucideIcons.store,
                  size: 14,
                  color: theme.colors.primary,
                ),
                const Gap(8),
                Expanded(child: Text(u.name, style: theme.typography.body.sm)),
                Icon(
                  FLucideIcons.chevronRight,
                  size: 14,
                  color: theme.colors.mutedForeground,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Kartu ringkas di peta: judul + jumlah desa + tombol. Tinggi fixed tanpa
/// daftar - daftar/cari/places pindah ke bottomsheet (#106).
class _CompactPanel extends StatelessWidget {
  const _CompactPanel({
    required this.selected,
    required this.loading,
    required this.desaOfSelected,
    required this.selectedDesaId,
    required this.onOpenKecDetail,
    required this.onOpenDesaDetail,
    required this.onOpenSheet,
    required this.onClearSelection,
    required this.onBackToKec,
  });

  final Region? selected;
  final bool loading;
  final List<Region> desaOfSelected;
  final String? selectedDesaId;
  final void Function(Region kec) onOpenKecDetail;
  final void Function(Region desa) onOpenDesaDetail;
  final VoidCallback onOpenSheet;
  final VoidCallback onClearSelection;

  /// Mode desa: batalkan desa aktif, balik ke mode kecamatan.
  final VoidCallback onBackToKec;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final radius = BorderRadius.circular(12);
    final kec = selected;
    final desa = selectedDesaId == null
        ? null
        : desaOfSelected.where((d) => d.slug == selectedDesaId).firstOrNull;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colors.background,
          borderRadius: radius,
          border: Border.fromBorderSide(BorderSide(color: theme.colors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: kec == null
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.wilayahTapKecamatanHint,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                  const Gap(8),
                  SmallButton(
                    label: l10n.wilayahSearchVillageCta,
                    onPress: onOpenSheet,
                  ),
                ],
              )
            : desa != null
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.regionDesaTitle(desa.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    l10n.wilayahDesaInKecamatan(kec.name),
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  const Gap(6),
                  Row(
                    children: [
                      SmallButton(
                        label: l10n.wilayahBackToKecamatan,
                        onPress: onBackToKec,
                      ),
                      const Gap(6),
                      SmallButton(
                        label: l10n.wilayahDesaProfile,
                        variant: FButtonVariant.primary,
                        onPress: () => onOpenDesaDetail(desa),
                      ),
                    ],
                  ),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.regionKecamatanTitle(kec.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.md.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.wilayahClearSelection,
                        onPressed: onClearSelection,
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          foregroundColor: theme.colors.mutedForeground,
                          minimumSize: const Size(32, 32),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(FLucideIcons.x, size: 16),
                      ),
                    ],
                  ),
                  const Gap(2),
                  Text(
                    loading
                        ? l10n.wilayahLoadingVillageList
                        : l10n.wilayahDesaCount(desaOfSelected.length),
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  const Gap(6),
                  Row(
                    children: [
                      SmallButton(
                        label: l10n.wilayahKecamatanProfile,
                        onPress: () => onOpenKecDetail(kec),
                      ),
                      const Gap(6),
                      SmallButton(
                        label: l10n.wilayahSeeArea,
                        variant: FButtonVariant.primary,
                        onPress: onOpenSheet,
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

/// Tinggi tetap area daftar di sheet Wilayah. Naik dari 220 supaya lebih
/// banyak item terlihat; juga dipakai placeholder empty/loading supaya
/// ganti kategori (Desa → Wisata kosong) tidak mengecilkan sheet.
const double _kWilayahSheetListHeight = 320;

/// Daftar scrollable tinggi tetap ([_kWilayahSheetListHeight]) + pill
/// floating "Gulir ke bawah" bila masih ada item di bawah viewport.
/// Pill hilang saat sudah sampai dasar.
class _CappedScrollList extends StatefulWidget {
  const _CappedScrollList({required this.itemCount, required this.itemBuilder});

  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  State<_CappedScrollList> createState() => _CappedScrollListState();
}

class _CappedScrollListState extends State<_CappedScrollList> {
  final _controller = ScrollController();
  bool _hasMoreBelow = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_updateIndicator);
    // Item awal bisa lebih dari viewport: cek setelah first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicator());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateIndicator() {
    final more =
        _controller.hasClients && _controller.position.extentAfter > 24;
    if (more != _hasMoreBelow) setState(() => _hasMoreBelow = more);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Stack(
      children: [
        SizedBox(
          height: _kWilayahSheetListHeight,
          child: ListView.builder(
            controller: _controller,
            padding: const EdgeInsets.only(bottom: 4),
            itemCount: widget.itemCount,
            itemBuilder: widget.itemBuilder,
          ),
        ),
        // Pill indikator: ada konten lagi di bawah. Tap = scroll ke dasar.
        if (_hasMoreBelow)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              ignoring: false,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    _controller.animateTo(
                      _controller.position.maxScrollExtent,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colors.background,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: theme.colors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.wilayahScrollDown,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                        const Gap(4),
                        Icon(
                          FLucideIcons.chevronDown,
                          size: 12,
                          color: theme.colors.mutedForeground,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Daftar desa: item row + CTA profil desa.
class _DesaList extends StatelessWidget {
  const _DesaList({
    required this.desa,
    required this.selectedDesaId,
    required this.onDesaTap,
    required this.onOpenDesaDetail,
  });

  final List<Region> desa;
  final String? selectedDesaId;
  final void Function(Region) onDesaTap;
  final void Function(Region) onOpenDesaDetail;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return _CappedScrollList(
      itemCount: desa.length,
      itemBuilder: (context, i) {
        final d = desa[i];
        final isSelected = d.slug == selectedDesaId;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: InkWell(
            // Tap baris = highlight polygon + buka halaman detail desa.
            // Tanpa chevron terpisah (lebih compact).
            onTap: () {
              onDesaTap(d);
              onOpenDesaDetail(d);
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: isSelected
                  ? BoxDecoration(
                      color: theme.colors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: Row(
                children: [
                  Icon(
                    FLucideIcons.mapPin,
                    size: 14,
                    color: isSelected
                        ? theme.colors.primary
                        : theme.colors.mutedForeground,
                  ),
                  const Gap(8),
                  Expanded(
                    child: Text(
                      d.name,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isSelected ? theme.colors.primary : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Daftar tempat (wisata/kuliner) di kecamatan terpilih.
class _PlacesList extends StatelessWidget {
  const _PlacesList({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return _CappedScrollList(
      itemCount: places.length,
      itemBuilder: (context, i) {
        final p = places[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: InkWell(
            onTap: () => context.push(
              ExploreRouter.place.path.replaceFirst(':slug', p.slug),
              extra: 'wilayah',
            ),
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Icon(
                  p.category == PlaceCategory.kuliner
                      ? FLucideIcons.utensilsCrossed
                      : FLucideIcons.landmark,
                  size: 14,
                  color: theme.colors.primary,
                ),
                const Gap(8),
                Expanded(child: Text(p.name, style: theme.typography.body.sm)),
                Icon(
                  FLucideIcons.chevronRight,
                  size: 14,
                  color: theme.colors.mutedForeground,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Preview compact sebelum buka detail (tap pin wisata di peta).
class _WisataPreviewSheet extends StatelessWidget {
  const _WisataPreviewSheet({
    required this.place,
    required this.onOpenDetail,
  });

  static const _thumb = 72.0;

  final Place place;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final cover = place.cover;
    // Sama WilayahSheet: surface tema + radius, bukan transparan di atas peta.
    final radius = BorderRadius.circular(16);

    return SafeArea(
      top: false,
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: theme.colors.background,
            borderRadius: radius,
            border: Border.fromBorderSide(
              BorderSide(color: theme.colors.border),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox.square(
                      dimension: _thumb,
                      child: cover == null
                          ? ColoredBox(
                              color: theme.colors.muted,
                              child: Icon(
                                FLucideIcons.landmark,
                                color: theme.colors.mutedForeground,
                              ),
                            )
                          : CachedNetworkImageWithFallback(
                              imageUrl:
                                  displayImageUrl(cover.url, width: 200) ??
                                  cover.url,
                              fallbackUrl: cover.url,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          place.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            color: theme.colors.foreground,
                          ),
                        ),
                        const Gap(6),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            FBadge(
                              variant: FBadgeVariant.secondary,
                              child: Text(l10n.placeTypeWisata),
                            ),
                            if (placeTypeLabel(l10n, place.type)
                                case final type?)
                              FBadge(
                                variant: FBadgeVariant.secondary,
                                child: Text(type),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(16),
              FButton(
                onPress: onOpenDetail,
                child: Text(l10n.feedCtaSeePlace),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

