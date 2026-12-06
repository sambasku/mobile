import 'dart:ui';

import '../models/pedigree_graph_data.dart';
import 'pedigree_graph_topology.dart';
import 'pedigree_layout_metrics.dart';

/// Satu segmen garis siku di kanvas.
///
/// Untuk garis keturunan, [a] ada di sisi orang tua dan [b] di sisi anak.
class PedigreeSegment {
  const PedigreeSegment(
    this.a,
    this.b, {
    this.parentIds = const [],
    this.childIds = const [],
    this.spouseIds = const [],
    this.dissolved = false,
  });

  final Offset a;
  final Offset b;
  final List<String> parentIds;
  final List<String> childIds;

  /// Pasangan pada garis mendatar antar avatar. Kosong untuk garis keturunan.
  final List<String> spouseIds;

  /// Garis pasangan yang sudah bercerai (warna berbeda).
  final bool dissolved;

  /// 1 = [personId] ada di sisi orang tua. -1 = di sisi anak.
  /// 0 = segmen ini tidak menyentuh [personId].
  int flowSignFor(String personId) {
    if (parentIds.contains(personId)) return 1;
    if (childIds.contains(personId)) return -1;
    return 0;
  }

  /// Garis satu arah (orang tua ke anak) pada jalur orang yang dipilih:
  /// naik ke kakek buyut dan terus ke atas, plus turun ke keturunannya.
  bool flowsOnLineage({
    required Set<String> ancestorsIncludingSelf,
    required Set<String> descendantsIncludingSelf,
  }) {
    for (final id in childIds) {
      if (ancestorsIncludingSelf.contains(id)) return true;
    }
    for (final id in parentIds) {
      if (descendantsIncludingSelf.contains(id)) return true;
    }
    for (final id in spouseIds) {
      if (ancestorsIncludingSelf.contains(id) ||
          descendantsIncludingSelf.contains(id)) {
        return true;
      }
    }
    return false;
  }
}

/// Hasil layout: posisi node, garis, ukuran kanvas.
class PedigreeLayout {
  const PedigreeLayout({
    required this.nodeTopLeft,
    required this.segments,
    required this.canvasSize,
    required this.focalPersonId,
    this.detachedSpouseIds = const {},
  });

  final Map<String, Offset> nodeTopLeft;
  final List<PedigreeSegment> segments;
  final Size canvasSize;
  final String focalPersonId;

  /// Pasangan yang kartunya terpisah orang lain di baris yang sama (mis.
  /// leluhur yang muncul lewat dua cabang). Garisnya tidak digambar supaya
  /// tidak memotong kartu lain; kartu diberi penanda pasangan saja.
  final Map<String, List<String>> detachedSpouseIds;

  Offset nodeCenter(String personId) {
    final topLeft = nodeTopLeft[personId];
    if (topLeft == null) return Offset.zero;
    return topLeft +
        const Offset(kPedigreeNodeWidth / 2, kPedigreeNodeHeight / 2);
  }
}

/// Penempatan generasi + garis relasi dari [PedigreeGraphData].
class PedigreeLayoutEngine {
  PedigreeLayoutEngine._();

  static const defaultCanvas = Size(800, 600);

  /// Celah antar generasi. Cukup untuk garis keturunan terbaca.
  static const _vGap = 16.0;
  static const _canvasMargin = 12.0;

  static double get _rowPitch => kPedigreeNodeHeight + _vGap;

  static PedigreeLayout? build({
    required PedigreeGraphData graph,
    required String focalPersonId,
  }) {
    if (graph.nodes.isEmpty) return null;
    if (!graph.containsPerson(focalPersonId)) return null;

    final parentToChildren = pedigreeParentToChildren(graph);
    final childToParents = pedigreeChildToParents(graph);
    final spousesOf = _spousesOf(graph.families);
    final generations = _assignGenerations(
      graph: graph,
      focalPersonId: focalPersonId,
      parentToChildren: parentToChildren,
      childToParents: childToParents,
      spousesOf: spousesOf,
    );
    final kinPairs = pedigreeKinMarriageKeys(
      graph,
      childToParents: childToParents,
    );
    final layoutSpouses = _spousesExcept(spousesOf, kinPairs);

    final layoutParentsOf = <String, List<String>>{};
    for (final id in graph.nodes.keys) {
      final parents = _layoutParentIds(id, graph, kinPairs, childToParents);
      if (parents.isNotEmpty) layoutParentsOf[id] = parents;
    }

    final rows = _rowsByGeneration(
      graph,
      generations,
      layoutSpouses,
      layoutParentsOf,
    );
    if (rows.isEmpty) return null;

    final minGen = generations.values.reduce((a, b) => a < b ? a : b);
    final nodeTopLeft = _placeCompact(
      focalPersonId: focalPersonId,
      generations: generations,
      rows: rows,
      minGen: minGen,
      layoutParentsOf: layoutParentsOf,
      spousesOf: layoutSpouses,
    );

    var maxRight = _canvasMargin;
    var maxBottom = _canvasMargin;
    for (final tl in nodeTopLeft.values) {
      final right = tl.dx + kPedigreeNodeWidth;
      final bottom = tl.dy + kPedigreeNodeHeight;
      if (right > maxRight) maxRight = right;
      if (bottom > maxBottom) maxBottom = bottom;
    }

    final canvasWidth = maxRight + _canvasMargin;
    final canvasHeight = maxBottom + _canvasMargin;

    final detached = <String, List<String>>{};
    final segments = _buildSegments(
      graph: graph,
      nodeTopLeft: nodeTopLeft,
      parentToChildren: parentToChildren,
      spousesOf: layoutSpouses,
      layoutParentsOf: layoutParentsOf,
      detachedSpouses: detached,
    );

    return PedigreeLayout(
      nodeTopLeft: nodeTopLeft,
      segments: segments,
      canvasSize: Size(canvasWidth, canvasHeight),
      focalPersonId: focalPersonId,
      detachedSpouseIds: detached,
    );
  }

  /// Satu blok keluarga: pasangan rapat, anak di bawahnya, cabang tidak saling tumpuk.
  static Map<String, Offset> _placeCompact({
    required String focalPersonId,
    required Map<String, int> generations,
    required Map<int, List<String>> rows,
    required int minGen,
    required Map<String, List<String>> layoutParentsOf,
    required Map<String, List<String>> spousesOf,
  }) {
    final order = <String, int>{};
    for (final row in rows.values) {
      for (var i = 0; i < row.length; i++) {
        order[row[i]] = i;
      }
    }

    final kidsByUnit = <String, List<String>>{};
    for (final entry in layoutParentsOf.entries) {
      kidsByUnit
          .putIfAbsent(_parentUnitKey(entry.value), () => [])
          .add(entry.key);
    }
    for (final kids in kidsByUnit.values) {
      kids.sort((a, b) => (order[a] ?? 0).compareTo(order[b] ?? 0));
    }

    final memo = <String, _LaidBlock>{};

    List<String> chainFrom(String start) {
      final seen = <String>{};
      final queue = <String>[start];
      final out = <String>[];
      while (queue.isNotEmpty) {
        final id = queue.removeAt(0);
        if (!seen.add(id)) continue;
        if (id != start && layoutParentsOf.containsKey(id)) continue;
        out.add(id);
        for (final spouse in spousesOf[id] ?? const <String>[]) {
          if (generations[spouse] != generations[id]) continue;
          if (spouse != start && layoutParentsOf.containsKey(spouse)) continue;
          queue.add(spouse);
        }
      }
      out.sort((a, b) => (order[a] ?? 0).compareTo(order[b] ?? 0));
      if (out.length < 3) return out;
      String? hub;
      var links = 0;
      for (final id in out) {
        final count = (spousesOf[id] ?? const <String>[])
            .where(out.contains)
            .length;
        if (count > links) {
          links = count;
          hub = id;
        }
      }
      if (hub == null || links < 2) return out;
      final wings = out.where((id) => id != hub).toList();
      return [wings.first, hub, ...wings.skip(1)];
    }

    _LaidBlock layoutChain(List<String> chain, [String? primary]) {
      final memoKey = (List<String>.of(chain)..sort()).join('|');
      final cached = memo[memoKey];
      if (cached != null) return cached;

      final x = <String, double>{};
      var cursor = 0.0;
      for (var i = 0; i < chain.length; i++) {
        final id = chain[i];
        x[id] = cursor;
        if (i + 1 >= chain.length) break;
        final next = chain[i + 1];
        final gap = (spousesOf[id] ?? const <String>[]).contains(next)
            ? kPedigreeSpouseGap
            : kPedigreeSiblingGap;
        cursor += kPedigreeNodeWidth + gap;
      }
      var width = chain.isEmpty ? 0.0 : x[chain.last]! + kPedigreeNodeWidth;
      var usedRight = 0.0;

      final units = <List<String>>[];
      final seenUnits = <String>{};
      for (var i = 0; i < chain.length; i++) {
        for (var j = i + 1; j < chain.length; j++) {
          final a = chain[i];
          final b = chain[j];
          if (!(spousesOf[a] ?? const <String>[]).contains(b)) continue;
          final key = _parentUnitKey([a, b]);
          if (seenUnits.add(key) && (kidsByUnit[key]?.isNotEmpty ?? false)) {
            units.add([a, b]);
          }
        }
        final solo = chain[i];
        if (seenUnits.add(solo) && (kidsByUnit[solo]?.isNotEmpty ?? false)) {
          units.add([solo]);
        }
      }
      units.sort((a, b) {
        final ax = a.map((id) => x[id] ?? 0).reduce((p, q) => p < q ? p : q);
        final bx = b.map((id) => x[id] ?? 0).reduce((p, q) => p < q ? p : q);
        return ax.compareTo(bx);
      });

      double unitMid(List<String> parents) {
        var lo = double.infinity;
        var hi = double.negativeInfinity;
        for (final id in parents) {
          final v = x[id]!;
          if (v < lo) lo = v;
          if (v + kPedigreeNodeWidth > hi) hi = v + kPedigreeNodeWidth;
        }
        return (lo + hi) / 2;
      }

      for (var u = 0; u < units.length; u++) {
        final parents = units[u];
        final kids = kidsByUnit[_parentUnitKey(parents)] ?? const <String>[];
        if (kids.isEmpty) continue;
        final childBlocks = <_LaidBlock>[];
        for (final kid in kids) {
          childBlocks.add(layoutChain(chainFrom(kid), kid));
        }
        final origins = <double>[];
        var pack = 0.0;
        for (final block in childBlocks) {
          origins.add(pack);
          pack += block.width + kPedigreeSiblingGap;
        }
        final packedWidth = pack - kPedigreeSiblingGap;
        final firstAnchor = origins.first + childBlocks.first.anchor;
        final lastAnchor = origins.last + childBlocks.last.anchor;
        final anchorsMid = (firstAnchor + lastAnchor) / 2;
        final parentLeft = parents
            .map((id) => x[id]!)
            .reduce((a, b) => a < b ? a : b);
        final parentRight = parents
            .map((id) => x[id]! + kPedigreeNodeWidth)
            .reduce((a, b) => a > b ? a : b);
        final parentMid = (parentLeft + parentRight) / 2;
        // Kartu anak (bukan kotak seluruh keturunan) yang duduk di tengah ortu.
        var delta = parentMid - anchorsMid;
        // Pernikahan berikutnya turun di titik tengahnya sendiri. Anak
        // pernikahan ini jangan melewati titik itu, supaya bus tidak menumpuk.
        if (u + 1 < units.length) {
          final limit = unitMid(units[u + 1]) - kPedigreeNodeWidth / 2;
          if (lastAnchor + delta > limit) delta = limit - lastAnchor;
        }
        var rowLeft = delta;
        final gapAfterPriorUnit =
            u > 0 ? kPedigreeParentUnitGap : kPedigreeSiblingGap;
        if (usedRight > 0 && rowLeft < usedRight + gapAfterPriorUnit) {
          final extra = usedRight + gapAfterPriorUnit - rowLeft;
          delta += extra;
          rowLeft += extra;
        }
        if (rowLeft < 0) {
          final shift = -rowLeft;
          for (final id in x.keys.toList()) {
            x[id] = x[id]! + shift;
          }
          delta += shift;
          rowLeft = 0;
          usedRight += shift;
        }
        for (var i = 0; i < childBlocks.length; i++) {
          final at = origins[i] + delta;
          for (final entry in childBlocks[i].x.entries) {
            x[entry.key] = at + entry.value;
          }
        }
        usedRight = rowLeft + packedWidth;
        if (usedRight > width) width = usedRight;
      }

      var right = 0.0;
      for (final entry in x.entries) {
        final edge = entry.value + kPedigreeNodeWidth;
        if (edge > right) right = edge;
      }
      if (right > width) width = right;
      final focus = primary ?? (chain.isEmpty ? null : chain.first);
      final anchor = focus == null
          ? 0.0
          : (x[focus] ?? 0) + kPedigreeNodeWidth / 2;
      final laid = _LaidBlock(width, anchor, x);
      memo[memoKey] = laid;
      return laid;
    }

    final nodeTopLeft = <String, Offset>{};
    var left = _canvasMargin;
    var placedRoot = false;

    double commit(Map<String, double> x) {
      var minX = double.infinity;
      var maxX = double.negativeInfinity;
      for (final value in x.values) {
        if (value < minX) minX = value;
        if (value + kPedigreeNodeWidth > maxX) {
          maxX = value + kPedigreeNodeWidth;
        }
      }
      if (x.isEmpty) return 0;
      if (placedRoot) left += kPedigreeCousinFamilyGap;
      for (final entry in x.entries) {
        final gen = generations[entry.key] ?? minGen;
        final y = _canvasMargin + (gen - minGen) * _rowPitch;
        nodeTopLeft[entry.key] = Offset(left + entry.value - minX, y);
      }
      left += maxX - minX;
      placedRoot = true;
      return maxX - minX;
    }

    // Jam pasir: leluhur langsung naik di atas, keturunan turun di bawah.
    // Garis ayah ke kiri, garis ibu ke kanan, jadi jalur tidak bisa silang.
    final focalParents = layoutParentsOf[focalPersonId] ?? const <String>[];
    if (focalParents.isNotEmpty) {
      final claimed = <String>{focalPersonId};

      Map<int, List<double>> contour(Map<String, double> x) {
        final out = <int, List<double>>{};
        for (final entry in x.entries) {
          final gen = generations[entry.key] ?? 0;
          final right = entry.value + kPedigreeNodeWidth;
          final span = out[gen];
          if (span == null) {
            out[gen] = [entry.value, right];
          } else {
            if (entry.value < span[0]) span[0] = entry.value;
            if (right > span[1]) span[1] = right;
          }
        }
        return out;
      }

      late _AncestorBlock Function(String id) withAncestors;

      _AncestorBlock? above(List<String> parentIds) {
        final parents = parentIds.where((p) => !claimed.contains(p)).toList();
        if (parents.isEmpty) return null;
        claimed.addAll(parents);
        final blocks = [for (final p in parents) withAncestors(p)];
        if (blocks.length == 1) {
          return _AncestorBlock(blocks.first.x, blocks.first.anchor, true);
        }
        final b1 = blocks[0];
        final b2 = blocks[1];
        final rowGen = generations[parents[0]] ?? 0;
        final c1 = contour(b1.x);
        final c2 = contour(b2.x);
        double? offset;
        for (final entry in c1.entries) {
          if (entry.key >= rowGen) continue;
          final other = c2[entry.key];
          if (other == null) continue;
          final need = entry.value[1] + kPedigreeCousinFamilyGap - other[0];
          if (offset == null || need > offset) offset = need;
        }
        final shift = offset ?? 0;
        final x = <String, double>{...b1.x};
        for (final entry in b2.x.entries) {
          x[entry.key] = entry.value + shift;
        }
        const pairWidth = kPedigreeNodeWidth + kPedigreeSpouseGap;
        final a1 = b1.anchor;
        final a2 = b2.anchor + shift;
        final double mid;
        if (b1.pinned && b2.pinned) {
          mid = (a1 + a2) / 2;
        } else if (b1.pinned) {
          mid = a1 + pairWidth / 2;
        } else if (b2.pinned) {
          mid = a2 - pairWidth / 2;
        } else {
          mid = pairWidth / 2;
        }
        x[parents[0]] = mid - kPedigreeSpouseGap / 2 - kPedigreeNodeWidth;
        x[parents[1]] = mid + kPedigreeSpouseGap / 2;
        return _AncestorBlock(x, mid, true);
      }

      withAncestors = (id) {
        final up = above(layoutParentsOf[id] ?? const <String>[]);
        if (up == null) {
          return _AncestorBlock({id: 0}, kPedigreeNodeWidth / 2, false);
        }
        return _AncestorBlock(
          {...up.x, id: up.anchor - kPedigreeNodeWidth / 2},
          up.anchor,
          true,
        );
      };

      final up = above(focalParents);
      if (up != null) {
        final mainKey = _parentUnitKey(focalParents);
        final leftUnits = <String>[];
        final rightUnits = <String>[];
        for (final key in kidsByUnit.keys) {
          if (key == mainKey) continue;
          final unit = key.split('|');
          if (unit.contains(focalParents.first)) {
            leftUnits.add(key);
          } else if (focalParents.length > 1 &&
              unit.contains(focalParents[1])) {
            rightUnits.add(key);
          }
        }
        final blocks = <_LaidBlock>[];
        final units = <String>[];
        for (final key in [...leftUnits, mainKey, ...rightUnits]) {
          for (final kid in kidsByUnit[key] ?? const <String>[]) {
            blocks.add(layoutChain(chainFrom(kid), kid));
            units.add(key);
          }
        }
        final origins = <double>[];
        var pack = 0.0;
        for (var i = 0; i < blocks.length; i++) {
          if (i > 0) {
            pack += units[i] == units[i - 1]
                ? kPedigreeSiblingGap
                : kPedigreeParentUnitGap;
          }
          origins.add(pack);
          pack += blocks[i].width;
        }
        final first = units.indexOf(mainKey);
        final last = units.lastIndexOf(mainKey);
        final anchorsMid =
            (origins[first] +
                blocks[first].anchor +
                origins[last] +
                blocks[last].anchor) /
            2;
        final delta = up.anchor - anchorsMid;
        final x = <String, double>{...up.x};
        for (var i = 0; i < blocks.length; i++) {
          for (final entry in blocks[i].x.entries) {
            x[entry.key] = origins[i] + delta + entry.value;
          }
        }
        _seatOuterSpouses(
          x: x,
          couple: focalParents,
          spousesOf: spousesOf,
          generations: generations,
        );
        commit(x);
      }
    }

    final roots = <String>[];
    for (final row in rows.values) {
      for (final id in row) {
        if (!layoutParentsOf.containsKey(id)) roots.add(id);
      }
    }
    final seenRoots = <String>{};
    for (final id in roots) {
      if (seenRoots.contains(id) || nodeTopLeft.containsKey(id)) continue;
      final chain = chainFrom(id);
      final hangsOffAChild = chain.any(
        (member) => (spousesOf[member] ?? const <String>[]).any(
          (spouse) =>
              generations[spouse] == generations[member] &&
              layoutParentsOf.containsKey(spouse),
        ),
      );
      if (hangsOffAChild) continue;
      for (final member in chain) {
        seenRoots.add(member);
      }
      final block = layoutChain(chain);
      if (block.x.keys.any(nodeTopLeft.containsKey)) continue;
      commit(block.x);
    }

    for (final row in rows.values) {
      for (final id in row) {
        if (nodeTopLeft.containsKey(id)) continue;
        final gen = generations[id] ?? minGen;
        final y = _canvasMargin + (gen - minGen) * _rowPitch;
        nodeTopLeft[id] = Offset(left + kPedigreeCousinFamilyGap, y);
        left += kPedigreeNodeWidth + kPedigreeSiblingGap;
      }
    }
    return nodeTopLeft;
  }

  /// Suami atau istri lain duduk di sisi luar pasangannya, satu baris.
  /// Ayah-ibu yang sudah ada di [x] tidak digeser.
  static void _seatOuterSpouses({
    required Map<String, double> x,
    required List<String> couple,
    required Map<String, List<String>> spousesOf,
    required Map<String, int> generations,
  }) {
    final seated = couple.where(x.containsKey).toList();
    if (seated.isEmpty) return;
    seated.sort((a, b) => x[a]!.compareTo(x[b]!));

    void place(String personId, {required bool toTheRight}) {
      final extras = (spousesOf[personId] ?? const <String>[])
          .where((id) => !x.containsKey(id))
          .toList();
      if (extras.isEmpty) return;
      final parentGen = generations[personId];
      if (toTheRight) {
        var cursor = x[personId]! + kPedigreeNodeWidth + kPedigreeSpouseGap;
        for (final id in extras) {
          x[id] = cursor;
          if (parentGen != null) generations[id] = parentGen;
          cursor += kPedigreeNodeWidth + kPedigreeSpouseGap;
        }
      } else {
        var cursor = x[personId]!;
        for (final id in extras) {
          cursor -= kPedigreeNodeWidth + kPedigreeSpouseGap;
          x[id] = cursor;
          if (parentGen != null) generations[id] = parentGen;
        }
      }
    }

    if (seated.length == 1) {
      place(seated.single, toTheRight: true);
      return;
    }
    place(seated.first, toTheRight: false);
    place(seated.last, toTheRight: true);
  }

  static String _pairKey(String a, String b) =>
      a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';

  static Map<String, List<String>> _spousesOf(
    List<PedigreeFamilyData> families,
  ) {
    final map = <String, List<String>>{};
    void add(String a, String b) {
      final list = map.putIfAbsent(a, () => []);
      if (!list.contains(b)) list.add(b);
    }

    for (final family in families) {
      final p1 = family.partner1Id;
      final p2 = family.partner2Id;
      if (p1 == null || p2 == null) continue;
      add(p1, p2);
      add(p2, p1);
    }
    return map;
  }

  static Map<String, List<String>> _spousesExcept(
    Map<String, List<String>> spousesOf,
    Set<String> kinPairs,
  ) {
    if (kinPairs.isEmpty) return spousesOf;
    final out = <String, List<String>>{};
    for (final entry in spousesOf.entries) {
      final kept = entry.value
          .where((other) => !kinPairs.contains(_pairKey(entry.key, other)))
          .toList();
      if (kept.isNotEmpty) out[entry.key] = kept;
    }
    return out;
  }

  /// Anak perkawinan kerabat ikut cabang partner1, supaya dua keluarga tidak diseret jadi satu.
  static List<String> _layoutParentIds(
    String personId,
    PedigreeGraphData graph,
    Set<String> kinPairs,
    Map<String, List<String>> childToParents,
  ) {
    final parents = childToParents[personId] ?? const <String>[];
    if (parents.length < 2) return parents;
    if (!kinPairs.contains(_pairKey(parents[0], parents[1]))) return parents;
    return [_kinHomeParent(graph, parents[0], parents[1])];
  }

  static String _kinHomeParent(PedigreeGraphData graph, String a, String b) {
    for (final family in graph.families) {
      final p1 = family.partner1Id;
      final p2 = family.partner2Id;
      if (p1 == null || p2 == null) continue;
      final match = (p1 == a && p2 == b) || (p1 == b && p2 == a);
      if (match) return p1;
    }
    return a.compareTo(b) < 0 ? a : b;
  }

  static Map<String, int> _assignGenerations({
    required PedigreeGraphData graph,
    required String focalPersonId,
    required Map<String, List<String>> parentToChildren,
    required Map<String, List<String>> childToParents,
    required Map<String, List<String>> spousesOf,
  }) {
    final gen = <String, int>{focalPersonId: 0};
    final passes = (graph.nodes.length + 4).clamp(1, 64);
    for (var i = 0; i < passes; i++) {
      var changed = false;
      for (final id in graph.nodes.keys) {
        final g = gen[id];
        if (g == null) continue;

        for (final spouse in spousesOf[id] ?? const <String>[]) {
          if (gen[spouse] != g) {
            gen[spouse] = g;
            changed = true;
          }
        }

        for (final childId in parentToChildren[id] ?? const []) {
          final target = g + 1;
          if (gen[childId] != target) {
            gen[childId] = target;
            changed = true;
          }
        }

        for (final parentId in childToParents[id] ?? const <String>[]) {
          final target = g - 1;
          if (gen[parentId] != target) {
            gen[parentId] = target;
            changed = true;
          }
        }
      }
      if (!changed) break;
    }

    _inferGenerationsFromParents(
      gen: gen,
      graph: graph,
      parentToChildren: parentToChildren,
      childToParents: childToParents,
    );
    _syncSiblingGenerations(gen: gen, parentToChildren: parentToChildren);
    _syncSpouseGenerations(
      gen: gen,
      spousesOf: spousesOf,
      childToParents: childToParents,
    );
    _syncSiblingGenerations(gen: gen, parentToChildren: parentToChildren);

    var maxAssigned = gen.values.fold<int>(0, (a, b) => a > b ? a : b);

    final fresh = <String>{};
    for (final id in graph.nodes.keys) {
      if (gen.containsKey(id)) continue;
      gen[id] = maxAssigned + 1;
      maxAssigned++;
      fresh.add(id);
    }
    for (final id in fresh) {
      final spouses = spousesOf[id] ?? const <String>[];
      int? target;
      for (final spouse in spouses) {
        if (!fresh.contains(spouse)) {
          target = gen[spouse];
          break;
        }
      }
      if (target == null) {
        for (final spouse in spouses) {
          final other = gen[spouse];
          if (other == null) continue;
          final mine = gen[id]!;
          target = mine < other ? mine : other;
          gen[spouse] = target;
        }
      }
      if (target != null) gen[id] = target;
    }

    return gen;
  }

  static void _inferGenerationsFromParents({
    required Map<String, int> gen,
    required PedigreeGraphData graph,
    required Map<String, List<String>> parentToChildren,
    required Map<String, List<String>> childToParents,
  }) {
    final maxPasses = graph.nodes.length.clamp(1, 64);
    for (var pass = 0; pass < maxPasses; pass++) {
      var changed = false;
      for (final id in graph.nodes.keys) {
        if (gen.containsKey(id)) continue;
        final parents = childToParents[id] ?? const <String>[];
        final known = parents.where((p) => gen.containsKey(p)).toList();
        if (known.isEmpty) continue;
        final parentGen = known
            .map((p) => gen[p]!)
            .reduce((a, b) => a > b ? a : b);
        gen[id] = parentGen + 1;
        changed = true;
      }
      if (!changed) break;
      for (final entry in parentToChildren.entries) {
        final g = gen[entry.key];
        if (g == null) continue;
        for (final childId in entry.value) {
          if (!gen.containsKey(childId)) {
            gen[childId] = g + 1;
          }
        }
      }
    }
  }

  static void _syncSiblingGenerations({
    required Map<String, int> gen,
    required Map<String, List<String>> parentToChildren,
  }) {
    for (final entry in parentToChildren.entries) {
      final parentGen = gen[entry.key];
      if (parentGen == null) continue;
      final target = parentGen + 1;
      for (final childId in entry.value) {
        gen[childId] = target;
      }
    }
  }

  /// Pasangan yang barisnya tertarik ke generasi lain (karena punya orang tua)
  /// menarik pasangannya ke baris yang sama. Kartu tetap satu, garis tidak
  /// meloncat satu generasi.
  static void _syncSpouseGenerations({
    required Map<String, int> gen,
    required Map<String, List<String>> spousesOf,
    required Map<String, List<String>> childToParents,
  }) {
    final ids = gen.keys.toList();
    final maxPasses = ids.length.clamp(1, 64);
    for (var pass = 0; pass < maxPasses; pass++) {
      var changed = false;
      for (final id in ids) {
        final g = gen[id];
        if (g == null) continue;
        for (final spouse in spousesOf[id] ?? const <String>[]) {
          final other = gen[spouse];
          if (other == null || other == g) continue;
          final target = _sharedSpouseGeneration(
            id,
            spouse,
            gen,
            childToParents,
          );
          if (gen[id] != target) {
            gen[id] = target;
            changed = true;
          }
          if (gen[spouse] != target) {
            gen[spouse] = target;
            changed = true;
          }
        }
      }
      if (!changed) break;
    }
  }

  static int _sharedSpouseGeneration(
    String a,
    String b,
    Map<String, int> gen,
    Map<String, List<String>> childToParents,
  ) {
    final aParents = (childToParents[a] ?? const <String>[]).length;
    final bParents = (childToParents[b] ?? const <String>[]).length;
    if (aParents > bParents) return gen[a]!;
    if (bParents > aParents) return gen[b]!;
    final ga = gen[a]!;
    final gb = gen[b]!;
    return ga < gb ? ga : gb;
  }

  static Map<int, List<String>> _rowsByGeneration(
    PedigreeGraphData graph,
    Map<String, int> generations,
    Map<String, List<String>> spousesOf,
    Map<String, List<String>> layoutParentsOf,
  ) {
    final byGen = <int, List<String>>{};
    for (final id in graph.nodes.keys) {
      final g = generations[id] ?? 0;
      byGen.putIfAbsent(g, () => []).add(id);
    }

    final parentGroupKey = <String, String>{};
    for (final id in graph.nodes.keys) {
      final parents = layoutParentsOf[id];
      if (parents == null || parents.isEmpty) {
        parentGroupKey[id] = '\uFFFF|$id';
      } else {
        final sorted = List<String>.of(parents)..sort();
        parentGroupKey[id] = sorted.join('\u0001');
      }
    }

    for (final g in byGen.keys.toList()) {
      final ids = byGen[g]!;
      ids.sort((a, b) {
        final byParents = parentGroupKey[a]!.compareTo(parentGroupKey[b]!);
        if (byParents != 0) return byParents;
        final ka = graph.nodeById(a)?.effectiveSortKey ?? a;
        final kb = graph.nodeById(b)?.effectiveSortKey ?? b;
        return ka.compareTo(kb);
      });

      final placed = <String>{};
      final ordered = <String>[];

      void place(String start) {
        if (placed.contains(start)) return;
        final queue = <String>[start];
        while (queue.isNotEmpty) {
          final id = queue.removeAt(0);
          if (!placed.add(id)) continue;
          ordered.add(id);
          for (final spouse in spousesOf[id] ?? const <String>[]) {
            if (generations[spouse] == g && !placed.contains(spouse)) {
              queue.add(spouse);
            }
          }
        }
      }

      for (final id in ids) {
        place(id);
      }
      byGen[g] = ordered;
    }

    return Map.fromEntries(
      byGen.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
  }

  /// Kunci `a|b` (a < b) untuk pasangan yang sudah bercerai.
  static Set<String> _dissolvedSpouseKeys(PedigreeGraphData graph) {
    final keys = <String>{};
    for (final family in graph.families) {
      final a = family.partner1Id;
      final b = family.partner2Id;
      if (a == null || b == null || !family.dissolved) continue;
      keys.add(a.compareTo(b) < 0 ? '$a|$b' : '$b|$a');
    }
    return keys;
  }

  static List<PedigreeSegment> _buildSegments({
    required PedigreeGraphData graph,
    required Map<String, Offset> nodeTopLeft,
    required Map<String, List<String>> parentToChildren,
    required Map<String, List<String>> spousesOf,
    required Map<String, List<String>> layoutParentsOf,
    required Map<String, List<String>> detachedSpouses,
  }) {
    final segments = <PedigreeSegment>[];
    final xsByRow = <double, List<double>>{};
    for (final tl in nodeTopLeft.values) {
      xsByRow.putIfAbsent(tl.dy, () => []).add(tl.dx);
    }

    bool someoneBetween(Offset a, Offset b) {
      if ((a.dy - b.dy).abs() > 0.5) return false;
      final lo = a.dx < b.dx ? a.dx : b.dx;
      final hi = a.dx < b.dx ? b.dx : a.dx;
      return (xsByRow[a.dy] ?? const <double>[]).any(
        (x) => x > lo + 0.5 && x < hi - 0.5,
      );
    }

    final drawnSpouse = <String>{};
    final dissolvedSpouse = _dissolvedSpouseKeys(graph);
    final avatarHalfW = kPedigreeAvatarOuterSize / 2;
    final avatarMidY = kPedigreeAvatarBandHeight / 2;

    double avatarCenterX(String id) {
      final tl = nodeTopLeft[id];
      if (tl == null) return 0;
      return tl.dx + kPedigreeNodeWidth / 2;
    }

    Offset nodeTopCenter(String id) {
      final tl = nodeTopLeft[id];
      if (tl == null) return Offset.zero;
      return Offset(avatarCenterX(id), tl.dy);
    }

    Offset nodeBottomCenter(String id) {
      final tl = nodeTopLeft[id];
      if (tl == null) return Offset.zero;
      return Offset(avatarCenterX(id), tl.dy + kPedigreeNodeHeight);
    }

    Offset avatarMidLeft(String id) {
      final tl = nodeTopLeft[id];
      if (tl == null) return Offset.zero;
      return Offset(avatarCenterX(id) - avatarHalfW, tl.dy + avatarMidY);
    }

    Offset avatarMidRight(String id) {
      final tl = nodeTopLeft[id];
      if (tl == null) return Offset.zero;
      return Offset(avatarCenterX(id) + avatarHalfW, tl.dy + avatarMidY);
    }

    for (final entry in spousesOf.entries) {
      for (final b in entry.value) {
        final a = entry.key;
        final key = a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';
        if (drawnSpouse.contains(key)) continue;
        if (nodeTopLeft[a] == null || nodeTopLeft[b] == null) continue;
        drawnSpouse.add(key);
        final sameRow = (nodeTopLeft[a]!.dy - nodeTopLeft[b]!.dy).abs() <= 0.5;
        if (!sameRow || someoneBetween(nodeTopLeft[a]!, nodeTopLeft[b]!)) {
          detachedSpouses.putIfAbsent(a, () => []).add(b);
          detachedSpouses.putIfAbsent(b, () => []).add(a);
          continue;
        }
        final dissolved = dissolvedSpouse.contains(key);
        final leftPerson = nodeTopLeft[a]!.dx <= nodeTopLeft[b]!.dx ? a : b;
        final rightPerson = leftPerson == a ? b : a;
        segments.add(
          PedigreeSegment(
            avatarMidRight(leftPerson),
            avatarMidLeft(rightPerson),
            spouseIds: [leftPerson, rightPerson],
            dissolved: dissolved,
          ),
        );
      }
    }

    final childrenByFamilyUnit = <String, Set<String>>{};
    for (final c in graph.childLinks) {
      final parents = layoutParentsOf[c.personId] ?? const <String>[];
      final unitKey = _parentUnitKey(parents);
      childrenByFamilyUnit.putIfAbsent(unitKey, () => {}).add(c.personId);
    }

    for (final entry in childrenByFamilyUnit.entries) {
      final childIds = entry.value
          .where((id) => nodeTopLeft.containsKey(id))
          .toList();
      if (childIds.isEmpty) continue;

      childIds.sort();
      final parentIds = entry.key == '_none'
          ? <String>[]
          : entry.key.split('|');

      Offset? anchorBottom;
      Offset? marriageJoint;
      if (parentIds.length == 2 &&
          (spousesOf[parentIds[0]] ?? const <String>[]).contains(
            parentIds[1],
          ) &&
          nodeTopLeft.containsKey(parentIds[0]) &&
          nodeTopLeft.containsKey(parentIds[1]) &&
          (detachedSpouses[parentIds[0]]?.contains(parentIds[1]) ?? false)) {
        // Ortu terpisah: turun dari ortu yang paling dekat dengan anaknya.
        final kidsMid =
            childIds.map(avatarCenterX).reduce((a, b) => a + b) /
            childIds.length;
        final near =
            (avatarCenterX(parentIds[0]) - kidsMid).abs() <=
                (avatarCenterX(parentIds[1]) - kidsMid).abs()
            ? parentIds[0]
            : parentIds[1];
        anchorBottom = nodeBottomCenter(near);
      } else if (parentIds.length == 2 &&
          (spousesOf[parentIds[0]] ?? const <String>[]).contains(
            parentIds[1],
          ) &&
          nodeTopLeft.containsKey(parentIds[0]) &&
          nodeTopLeft.containsKey(parentIds[1])) {
        final p0 = nodeBottomCenter(parentIds[0]);
        final p1 = nodeBottomCenter(parentIds[1]);
        anchorBottom = Offset((p0.dx + p1.dx) / 2, p0.dy);
        final tl = nodeTopLeft[parentIds[0]]!;
        marriageJoint = Offset(
          (avatarCenterX(parentIds[0]) + avatarCenterX(parentIds[1])) / 2,
          tl.dy + avatarMidY,
        );
      } else if (parentIds.length == 1 &&
          nodeTopLeft.containsKey(parentIds.single)) {
        anchorBottom = nodeBottomCenter(parentIds.single);
      }

      if (anchorBottom == null) {
        for (final pid in parentIds) {
          if (!nodeTopLeft.containsKey(pid)) continue;
          for (final cid in childIds) {
            _linkParentToChild(
              segments,
              nodeBottomCenter(pid),
              nodeTopCenter(cid),
              parentIds: [pid],
              childIds: [cid],
            );
          }
        }
        continue;
      }

      if (marriageJoint != null && marriageJoint.dy < anchorBottom.dy - 0.5) {
        final joint = marriageJoint;
        segments.add(
          PedigreeSegment(
            joint,
            Offset(joint.dx, anchorBottom.dy),
            parentIds: parentIds,
            childIds: childIds,
          ),
        );
      }

      final childTops = childIds.map(nodeTopCenter).toList();
      final busY = anchorBottom.dy + (childTops.first.dy - anchorBottom.dy) / 2;
      _emitFamilyBus(
        segments,
        anchor: anchorBottom,
        childTops: childTops,
        busY: busY,
        parentIds: parentIds,
        childIds: childIds,
      );
    }

    return segments;
  }

  static String _parentUnitKey(List<String> parentIds) {
    if (parentIds.isEmpty) return '_none';
    if (parentIds.length >= 2) {
      final a = parentIds[0];
      final b = parentIds[1];
      return a.compareTo(b) < 0 ? '$a|$b' : '$b|$a';
    }
    return parentIds.single;
  }

  /// Ortu ke anak: turun, bus mendatar sekeluarga, lalu turun ke tiap anak.
  static void _linkParentToChild(
    List<PedigreeSegment> segments,
    Offset fromBottom,
    Offset toTop, {
    required List<String> parentIds,
    required List<String> childIds,
  }) {
    PedigreeSegment seg(Offset a, Offset b) =>
        PedigreeSegment(a, b, parentIds: parentIds, childIds: childIds);
    if ((fromBottom.dx - toTop.dx).abs() < 1.5) {
      segments.add(seg(fromBottom, toTop));
      return;
    }
    final y = fromBottom.dy + (toTop.dy - fromBottom.dy) / 2;
    segments
      ..add(seg(fromBottom, Offset(fromBottom.dx, y)))
      ..add(seg(Offset(fromBottom.dx, y), Offset(toTop.dx, y)))
      ..add(seg(Offset(toTop.dx, y), toTop));
  }

  static void _emitFamilyBus(
    List<PedigreeSegment> segments, {
    required Offset anchor,
    required List<Offset> childTops,
    required double busY,
    required List<String> parentIds,
    required List<String> childIds,
  }) {
    if (childTops.length == 1) {
      _linkParentToChild(
        segments,
        anchor,
        childTops.first,
        parentIds: parentIds,
        childIds: childIds,
      );
      return;
    }
    PedigreeSegment seg(Offset a, Offset b) =>
        PedigreeSegment(a, b, parentIds: parentIds, childIds: childIds);
    final left = childTops.map((o) => o.dx).reduce((a, b) => a < b ? a : b);
    final right = childTops.map((o) => o.dx).reduce((a, b) => a > b ? a : b);
    segments
      ..add(seg(anchor, Offset(anchor.dx, busY)))
      ..add(seg(Offset(left, busY), Offset(right, busY)))
      ..add(
        seg(
          Offset(anchor.dx, busY),
          Offset(anchor.dx.clamp(left, right), busY),
        ),
      );
    for (final top in childTops) {
      segments.add(seg(Offset(top.dx, busY), top));
    }
  }
}

/// Lajur garis dalam satu koridor generasi. Rentang yang bertumpuk atau
/// berdekatan tidak boleh satu lajur, supaya bus sepupu tidak menyatu.
List<int> pedigreeAssignLineLanes(List<({double left, double right})> spans) {
  const pad = 10.0;
  final order = List<int>.generate(spans.length, (i) => i)
    ..sort((a, b) => spans[a].left.compareTo(spans[b].left));
  final laneRight = <double>[];
  final laneOf = List<int>.filled(spans.length, 0);
  for (final index in order) {
    final span = spans[index];
    var lane = 0;
    while (lane < laneRight.length && span.left <= laneRight[lane] + pad) {
      lane++;
    }
    if (lane == laneRight.length) {
      laneRight.add(span.right);
    } else {
      laneRight[lane] = span.right;
    }
    laneOf[index] = lane;
  }
  return laneOf;
}

class _AncestorBlock {
  const _AncestorBlock(this.x, this.anchor, this.pinned);

  final Map<String, double> x;

  /// Titik tengah tempat anak harus duduk di bawahnya.
  final double anchor;

  /// False kalau orang ini tanpa leluhur, jadi bebas digeser ke pasangannya.
  final bool pinned;
}

class _LaidBlock {
  const _LaidBlock(this.width, this.anchor, this.x);

  final double width;

  /// Titik tengah kartu orang yang harus duduk di bawah orang tuanya.
  final double anchor;
  final Map<String, double> x;
}
