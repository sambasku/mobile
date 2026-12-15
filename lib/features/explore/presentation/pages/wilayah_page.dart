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
import '../../domain/region_geometry.dart';
import '../../domain/sambas_map_config.dart';
import '../../explore_router.dart';
import '../place_ui.dart';
import '../providers/places_providers.dart';
import '../providers/regions_providers.dart';
import '../widgets/sambas_map_view.dart';

/// Aset pin peta (salinan menu wisata, boleh diganti mandiri).
const _kWisataMapPinAsset = 'assets/images/map_pins/wisata.svg';
const _kWisataMapPinImageId = 'wilayah-wisata-pin';

/// Warna brand dari logo.png: navy perisai + emas kuda laut.
const _kBrandNavy = '#102058';
const _kBrandGold = '#D0B038';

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
  static const _wisataSourceId = 'wisata-pins';
  static const _wisataClusterLayerId = 'wisata-clusters';
  static const _wisataClusterCountLayerId = 'wisata-cluster-count';
  static const _wisataPointsLayerId = 'wisata-points';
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
  bool _desaLayersAdded = false;
  bool _desaSyncInFlight = false;
  String? _desaSyncedForKec;
  bool _styleReady = false;

  /// Default on: sama perilaku lama (garis batas selalu ada).
  bool _showKecBorders = true;

  /// Default off: wilayah fokus polygon dulu; user opt-in pin wisata.
  bool _showWisata = false;
  bool _wisataPinsAdded = false;
  bool _wisataPinImageReady = false;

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

  Future<void> _maybeAddKecLayers() async {
    final controller = _controller;
    // Style harus fully-loaded dulu: native skip diam-diam layer/source
    // kalau style belum siap (kartu hitam tanpa polygon).
    if (controller == null ||
        !_styleReady ||
        _kecRings.isEmpty ||
        _kecLayersAdded) {
      return;
    }
    _kecLayersAdded = true;
    try {
      final raw = await rootBundle.loadString('assets/data/regions.geojson');
      final geojson = RegionGeometry.sanitizeFeatureCollection(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      await controller.addGeoJsonSource(_kecSourceId, geojson);
      await controller.addFillLayer(
        _kecSourceId,
        _kecFillLayerId,
        // Warna + opacity wajib dari add time: default fill-color MapLibre
        // hitam, jadi kalau _applyKecColors gagal polygon jangan sampai
        // tampil hitam pekat.
        const FillLayerProperties(fillColor: _fillColorBase, fillOpacity: 0.3),
        enableInteraction: false,
      );
      await controller.addLineLayer(
        _kecSourceId,
        _kecLineLayerId,
        const LineLayerProperties(lineColor: '#ffffff', lineWidth: 1.2),
        enableInteraction: false,
      );
      await _addKecLabelLayer();
      await _applyKecColors();
      await _applyKecBorderVisibility();
      // Deep-link / remount: fit bbox setelah ring + style siap.
      final selected = _selectedKecId;
      if (selected != null) {
        unawaited(_focusKecamatan(selected));
      }
    } catch (e, st) {
      debugPrint('WilayahPage _maybeAddKecLayers error: $e\n$st');
      _kecLayersAdded = false;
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

  void _toggleWisata() {
    setState(() => _showWisata = !_showWisata);
    unawaited(_syncWisataPins());
    unawaited(
      AnalyticsService.instance.logWilayahWisataToggle(show: _showWisata),
    );
  }

  List<Place> _mappableWisata(List<Place> all) => all
      .where((p) => p.category == PlaceCategory.wisata && p.hasCoordinates)
      .toList();

  /// Raster SVG ke PNG kotak [size]px. Jangan `picture.toImage(size,size)`
  /// langsung: viewBox wisata ~729px → konten di luar kanvas 128 → ikon kosong.
  Future<Uint8List?> _rasterMapPinPng({int size = 128}) async {
    final info = await vg.loadPicture(
      const SvgAssetLoader(_kWisataMapPinAsset),
      null,
    );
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

  Future<void> _ensureWisataPinImage(MapLibreMapController controller) async {
    if (_wisataPinImageReady) return;
    try {
      final png = await _rasterMapPinPng();
      if (png == null || !mounted) return;
      final dpr = MediaQuery.devicePixelRatioOf(context);
      await controller.addImage(
        _kWisataMapPinImageId,
        png,
        false,
        dpr.clamp(1.0, 3.0),
      );
      _wisataPinImageReady = true;
    } catch (e, st) {
      debugPrint('WilayahPage _ensureWisataPinImage error: $e\n$st');
    }
  }

  Future<void> _removeWisataLayers(MapLibreMapController controller) async {
    for (final id in [
      _wisataClusterCountLayerId,
      _wisataClusterLayerId,
      _wisataPointsLayerId,
    ]) {
      try {
        await controller.removeLayer(id);
      } catch (_) {}
    }
    try {
      await controller.removeSource(_wisataSourceId);
    } catch (_) {}
    _wisataPinsAdded = false;
  }

  Map<String, dynamic> _wisataFeatureCollection(List<Place> places) => {
        'type': 'FeatureCollection',
        'features': [
          for (final p in places)
            {
              'type': 'Feature',
              'id': p.slug,
              'geometry': {
                'type': 'Point',
                'coordinates': [p.lng!, p.lat!],
              },
              'properties': {
                'slug': p.slug,
                'name': p.name,
              },
            },
        ],
      };

  Future<void> _syncWisataPins() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;

    if (!_showWisata || !mounted) {
      await _removeWisataLayers(controller);
      return;
    }

    final places = _mappableWisata(
      ref.read(placesProvider).value ?? const <Place>[],
    );
    if (places.isEmpty) {
      await _removeWisataLayers(controller);
      return;
    }

    await _ensureWisataPinImage(controller);
    if (!mounted) return;

    final colors = context.theme.colors;
    String hex(Color c) =>
        '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final geojson = _wisataFeatureCollection(places);

    try {
      // Rebuild tiap sync: cluster source tidak bisa diubah flag-nya in-place.
      await _removeWisataLayers(controller);

      await controller.addSource(
        _wisataSourceId,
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
        _wisataSourceId,
        _wisataClusterLayerId,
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
        _wisataSourceId,
        _wisataClusterCountLayerId,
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

      if (_wisataPinImageReady) {
        await controller.addSymbolLayer(
          _wisataSourceId,
          _wisataPointsLayerId,
          SymbolLayerProperties(
            iconImage: _kWisataMapPinImageId,
            iconSize: 0.9,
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
          _wisataSourceId,
          _wisataPointsLayerId,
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
      _wisataPinsAdded = true;
    } catch (e, st) {
      debugPrint('WilayahPage _syncWisataPins error: $e\n$st');
      _wisataPinsAdded = false;
    }
  }

  Map<String, dynamic>? _featureMap(Object? raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return null;
  }

  /// true = tap wisata (cluster zoom / preview sheet) sudah ditangani.
  Future<bool> _handleWisataMapTap(
    math.Point<double> point,
    LatLng latLng,
  ) async {
    final controller = _controller;
    if (controller == null || !_showWisata || !_wisataPinsAdded) {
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
        [_wisataClusterLayerId, _wisataPointsLayerId],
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
          _wisataSourceId,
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

    final slug = props['slug'] as String? ?? feature['id']?.toString();
    if (slug == null || slug.isEmpty) return true;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
    }
  }

  /// Buang layer desa + batalkan request in-flight (saat unselect kecamatan).
  Future<void> _clearDesaLayers() async {
    _desaLoadToken++;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
        const FillLayerProperties(fillColor: _desaFillColor, fillOpacity: 0.25),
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
    if (await _handleWisataMapTap(point, latLng)) return;

    // Cek desa dulu jika layer desa aktif
    String? hit;
    if (_desaLayersAdded && _desaRings.isNotEmpty) {
      hit = RegionGeometry.hitTest(
        latLng.latitude,
        latLng.longitude,
        _desaRings,
      );
      if (hit != null) {
        if (hit == _selectedDesaId) return;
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
      unawaited(_syncWisataPins());
    });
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
                _kecLayersAdded = false;
                _desaLayersAdded = false;
                _desaSyncedForKec = null;
                _wisataPinsAdded = false;
                _wisataPinImageReady = false;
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
                if (_showWisata) {
                  unawaited(_syncWisataPins());
                }
              },
              onMapClick: _onTap,
              analyticsEntry: 'wilayah',
            ),
          ),
          // Kolom kiri: back + toggle tema + batas + wisata (layout sama
          // pins_page - kompas MapLibre di kanan atas).
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 12,
            child: Column(
              children: [
                IconButton(
                  tooltip: l10n.commonBack,
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/explore'),
                  style: floatingOverlayIconButtonStyle(context),
                  icon: const Icon(FLucideIcons.arrowLeft, size: 20),
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 8),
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
                const SizedBox(height: 8),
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
                child: Center(
                  child: FBadge(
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
                ),
              ),
            ),
          ),
          // Kartu ringkas di peta: tinggi fixed, tak mungkin memenuhi
          // layar (akar bug #106). Daftar desa/cari/places -> bottomsheet.
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 12,
            child: _CompactPanel(
              selected: selected,
              loading: desaAsync.isLoading,
              desaOfSelected: desaOfSelected,
              selectedDesaId: _selectedDesaId,
              onOpenKecDetail: (kec) => unawaited(
                context.push(
                  ExploreRouter.kecamatan.path.replaceFirst(':slug', kec.slug),
                ),
              ),
              onOpenSheet: _openDesaSheet,
              onClearSelection: _clearSelection,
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

  void _openDesaDetail(Region desa) => unawaited(
    context.push(
      // Kode BPS sebagai slug: id desa mengandung "/" yang memecah
      // segmen path GoRouter (route not found).
      ExploreRouter.desa.path.replaceFirst(
        ':slug',
        Uri.encodeComponent(desa.code ?? desa.id),
      ),
    ),
  );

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
        .where((p) => kec != null && p.regionId == kec.slug)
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
    required this.onOpenSheet,
    required this.onClearSelection,
  });

  final Region? selected;
  final bool loading;
  final List<Region> desaOfSelected;
  final String? selectedDesaId;
  final void Function(Region kec) onOpenKecDetail;
  final VoidCallback onOpenSheet;
  final VoidCallback onClearSelection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final radius = BorderRadius.circular(16);
    final kec = selected;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colors.background,
          borderRadius: radius,
          border: Border.fromBorderSide(BorderSide(color: theme.colors.border)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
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
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedDesaId != null
                              ? l10n.regionDesaTitle(
                                  desaOfSelected
                                          .where((d) => d.slug == selectedDesaId)
                                          .firstOrNull
                                          ?.name ??
                                      selectedDesaId ??
                                      '',
                                )
                              : l10n.regionKecamatanTitle(kec.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.lg.copyWith(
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
                          minimumSize: const Size(36, 36),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(FLucideIcons.x, size: 18),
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
                  const Gap(8),
                  Row(
                    children: [
                      SmallButton(
                        label: l10n.wilayahKecamatanProfile,
                        onPress: () => onOpenKecDetail(kec),
                      ),
                      const Gap(8),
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

