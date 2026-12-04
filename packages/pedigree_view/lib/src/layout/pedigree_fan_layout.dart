import 'dart:math' as math;
import 'dart:ui';

import '../models/pedigree_graph_data.dart';
import 'pedigree_graph_topology.dart';

/// Hasil layout kipas leluhur (ancestor fan chart).
class PedigreeFanLayout {
  const PedigreeFanLayout({
    required this.centers,
    required this.origin,
    required this.canvasBounds,
    required this.focalPersonId,
    required this.generations,
    required this.ahnentafel,
    required this.radiiByGeneration,
  });

  /// Pusat kartu/titik per personId (yang ada di jalur leluhur).
  final Map<String, Offset> centers;

  /// Titik pangkal jari-jari kipas.
  final Offset origin;

  /// Kotak kanvas (sudah termasuk padding).
  final Rect canvasBounds;

  final String focalPersonId;

  /// 4, 5, atau 6.
  final int generations;

  /// Nomor ahnentafel → personId (slot kosong tidak masuk).
  final Map<int, String> ahnentafel;

  /// Radius ring per generasi (0 = fokus).
  final List<double> radiiByGeneration;

  /// Jumlah slot termasuk fokus. [generations] = kedalaman leluhur (4/5/6)
  /// → 31 / 63 / 127 cell (fokus + N generasi ke atas).
  static int slotCapacity(int generations) {
    final g = clampGenerations(generations);
    return (1 << (g + 1)) - 1;
  }

  /// Kedalaman leluhur (4, 5, atau 6). Bukan jumlah level total.
  static int clampGenerations(int generations) => generations.clamp(4, 6);

  /// Jumlah ring = fokus + kedalaman leluhur.
  static int ringCount(int generations) => clampGenerations(generations) + 1;

  /// Layout kipas setengah lingkaran atas. Null jika fokus tidak ada.
  static PedigreeFanLayout? build({
    required PedigreeGraphData graph,
    required String focalPersonId,
    int generations = 4,
    double ringPitch = 72,
    double focusRadius = 28,
    double cellPad = 28,
  }) {
    if (!graph.containsPerson(focalPersonId)) return null;
    final depth = clampGenerations(generations);
    final rings = ringCount(depth);
    final capacity = slotCapacity(depth);
    final childToParents = pedigreeChildToParents(graph);
    final fatherMother = _fatherMotherOf(graph);

    final ahnentafel = <int, String>{1: focalPersonId};
    final queue = <int>[1];
    while (queue.isNotEmpty) {
      final n = queue.removeAt(0);
      final personId = ahnentafel[n]!;
      final childSlots = n * 2;
      if (childSlots > capacity) continue;

      final pair = fatherMother[personId];
      String? father = pair?.$1;
      String? mother = pair?.$2;
      if (father == null && mother == null) {
        final parents = childToParents[personId] ?? const <String>[];
        if (parents.isNotEmpty) father = parents.first;
        if (parents.length > 1) mother = parents[1];
      }

      if (father != null && graph.containsPerson(father)) {
        ahnentafel[childSlots] = father;
        queue.add(childSlots);
      }
      if (mother != null &&
          graph.containsPerson(mother) &&
          childSlots + 1 <= capacity) {
        ahnentafel[childSlots + 1] = mother;
        queue.add(childSlots + 1);
      }
    }

    final radii = <double>[
      for (var g = 0; g < rings; g++) focusRadius + g * ringPitch,
    ];

    // Origin sementara di (0,0). Flutter: y+ ke bawah → atas = sudut -pi/2.
    const origin = Offset.zero;
    final centers = <String, Offset>{};
    for (final entry in ahnentafel.entries) {
      final n = entry.key;
      final gen = n.bitLength - 1;
      if (gen >= rings) continue;
      final countInGen = 1 << gen;
      final indexInGen = n - countInGen;
      final r = radii[gen];
      // Setengah lingkaran atas: kiri (-pi) → atas (-pi/2) → kanan (0).
      final angle = -math.pi + (indexInGen + 0.5) * math.pi / countInGen;
      centers[entry.value] = Offset(
        origin.dx + math.cos(angle) * r,
        origin.dy + math.sin(angle) * r,
      );
    }

    var minX = 0.0;
    var minY = 0.0;
    var maxX = 0.0;
    var maxY = 0.0;
    for (final c in centers.values) {
      minX = math.min(minX, c.dx);
      minY = math.min(minY, c.dy);
      maxX = math.max(maxX, c.dx);
      maxY = math.max(maxY, c.dy);
    }
    // Sertakan origin supaya jari-jari tampak.
    minX = math.min(minX, origin.dx);
    minY = math.min(minY, origin.dy);
    maxX = math.max(maxX, origin.dx);
    maxY = math.max(maxY, origin.dy);

    final bounds = Rect.fromLTRB(
      minX - cellPad,
      minY - cellPad,
      maxX + cellPad,
      maxY + cellPad,
    );

    // Geser supaya bounds.topLeft = (0,0).
    final shift = Offset(-bounds.left, -bounds.top);
    final shiftedCenters = {
      for (final e in centers.entries) e.key: e.value + shift,
    };
    final shiftedOrigin = origin + shift;
    final shiftedBounds = Rect.fromLTWH(0, 0, bounds.width, bounds.height);

    return PedigreeFanLayout(
      centers: shiftedCenters,
      origin: shiftedOrigin,
      canvasBounds: shiftedBounds,
      focalPersonId: focalPersonId,
      generations: depth,
      ahnentafel: ahnentafel,
      radiiByGeneration: radii,
    );
  }

  /// Prefer partner1 = ayah (kiri), partner2 = ibu (kanan) dari family anak.
  static Map<String, (String?, String?)> _fatherMotherOf(
    PedigreeGraphData graph,
  ) {
    final famById = {for (final f in graph.families) f.id: f};
    final out = <String, (String?, String?)>{};
    for (final link in graph.childLinks) {
      final fam = famById[link.familyId];
      if (fam == null) continue;
      out.putIfAbsent(
        link.personId,
        () => (fam.partner1Id, fam.partner2Id),
      );
    }
    return out;
  }
}
