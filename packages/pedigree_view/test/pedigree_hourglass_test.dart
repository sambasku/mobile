import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

/// Leluhur [depth] generasi di atas `f`. Tiap pasangan leluhur juga punya
/// dua anak lain (kerabat samping) yang menikah dan punya dua anak.
PedigreeGraphData _hourglass({int depth = 4}) {
  final nodes = <String, PedigreeNodeData>{};
  final families = <PedigreeFamilyData>[];
  final links = <PedigreeChildLinkData>[];

  void person(String id) =>
      nodes[id] = PedigreeNodeData(id: id, primaryLabel: id);

  void family(String id, String? a, String? b, List<String> kids) {
    families.add(PedigreeFamilyData(id: id, partner1Id: a, partner2Id: b));
    for (final kid in kids) {
      links.add(PedigreeChildLinkData(familyId: id, personId: kid));
    }
  }

  void up(String id, int level) {
    if (level == 0) return;
    final fa = '${id}_fa';
    final mo = '${id}_mo';
    person(fa);
    person(mo);
    final sibs = ['${id}_sib0', '${id}_sib1'];
    for (final sib in sibs) {
      person(sib);
      person('${sib}_sp');
      person('${sib}_k0');
      person('${sib}_k1');
      family('fam_$sib', sib, '${sib}_sp', ['${sib}_k0', '${sib}_k1']);
    }
    family('fam_$id', fa, mo, [id, ...sibs]);
    up(fa, level - 1);
    up(mo, level - 1);
  }

  person('f');
  person('f_sp');
  for (final kid in ['c0', 'c1', 'c2', 'c1_w1', 'c1_w2']) {
    person(kid);
  }
  family('fam_f', 'f', 'f_sp', ['c0', 'c1', 'c2']);
  final first = ['g0', 'g1', 'g2', 'g3'];
  final second = ['h0', 'h1', 'h2'];
  for (final kid in [...first, ...second]) {
    person(kid);
  }
  family('fam_c1a', 'c1_w1', 'c1', first);
  family('fam_c1b', 'c1', 'c1_w2', second);
  up('f', depth);

  return PedigreeGraphData(nodes: nodes, families: families, childLinks: links);
}

bool _cross(PedigreeSegment a, PedigreeSegment b) {
  double lo(double x, double y) => x < y ? x : y;
  double hi(double x, double y) => x > y ? x : y;
  final ah = (a.a.dy - a.b.dy).abs() < 0.01;
  final bh = (b.a.dy - b.b.dy).abs() < 0.01;
  if (ah && bh) {
    if ((a.a.dy - b.a.dy).abs() > 0.01) return false;
    return lo(a.a.dx, a.b.dx) < hi(b.a.dx, b.b.dx) - 0.5 &&
        lo(b.a.dx, b.b.dx) < hi(a.a.dx, a.b.dx) - 0.5;
  }
  if (!ah && !bh) {
    if ((a.a.dx - b.a.dx).abs() > 0.01) return false;
    return lo(a.a.dy, a.b.dy) < hi(b.a.dy, b.b.dy) - 0.5 &&
        lo(b.a.dy, b.b.dy) < hi(a.a.dy, a.b.dy) - 0.5;
  }
  final h = ah ? a : b;
  final v = ah ? b : a;
  return v.a.dx > lo(h.a.dx, h.b.dx) + 0.5 &&
      v.a.dx < hi(h.a.dx, h.b.dx) - 0.5 &&
      h.a.dy > lo(v.a.dy, v.b.dy) + 0.5 &&
      h.a.dy < hi(v.a.dy, v.b.dy) - 0.5;
}

bool _sameFamily(PedigreeSegment a, PedigreeSegment b) {
  String key(List<String> ids) => (List.of(ids)..sort()).join(',');
  if (a.spouseIds.isNotEmpty || b.spouseIds.isNotEmpty) {
    return a.spouseIds.isNotEmpty && key(a.spouseIds) == key(b.spouseIds);
  }
  return key(a.parentIds) == key(b.parentIds) &&
      key(a.childIds) == key(b.childIds);
}

void main() {
  final graph = _hourglass();
  final view = PedigreeFocalVisibility.compute(
    graph: graph,
    focalPersonId: 'f',
  );
  final sub = PedigreeFocalVisibility.subgraph(
    graph: graph,
    visiblePersonIds: view.visiblePersonIds,
  );
  final layout = PedigreeLayoutEngine.build(graph: sub, focalPersonId: 'f')!;
  final tl = layout.nodeTopLeft;

  test('kerabat samping leluhur dilipat jadi chip', () {
    expect(view.visiblePersonIds, containsAll(['f_sib0', 'f_sib0_k0']));
    expect(view.visiblePersonIds, isNot(contains('f_fa_sib0')));
    expect(view.visiblePersonIds, isNot(contains('f_fa_fa_sib1_k1')));
    // Kakek dari ayah: 2 anak lain + 4 cucu dari mereka.
    expect(view.hiddenDescendantsByPersonId['f_fa_fa'], 6);
    expect(view.hiddenDescendantsByPersonId.containsKey('f_fa'), isFalse);
    expect(view.hiddenDescendantsByPersonId.containsKey('f'), isFalse);
  });

  test('garis jam pasir tidak saling potong', () {
    final segs = layout.segments;
    for (var i = 0; i < segs.length; i++) {
      for (var j = i + 1; j < segs.length; j++) {
        if (_sameFamily(segs[i], segs[j])) continue;
        expect(_cross(segs[i], segs[j]), isFalse, reason: 'segmen $i x $j');
      }
    }
  });

  test('pasangan rapat dan kartu tidak bertumpuk', () {
    for (final s in layout.segments.where((s) => s.spouseIds.isNotEmpty)) {
      // Foto selebar kartu, jadi konektor pasangan = celah antar pasangan.
      final photoGap =
          kPedigreeNodeWidth - kPedigreeAvatarOuterSize + kPedigreeSpouseGap;
      expect(
        (s.b.dx - s.a.dx).abs(),
        closeTo(photoGap, 0.5),
        reason: '${s.spouseIds}',
      );
    }
    final ids = tl.keys.toList();
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = tl[ids[i]]!;
        final b = tl[ids[j]]!;
        final overlap =
            (a.dy - b.dy).abs() < 0.5 &&
            (a.dx - b.dx).abs() < kPedigreeNodeWidth - 0.5;
        expect(overlap, isFalse, reason: '${ids[i]} x ${ids[j]}');
      }
    }
  });

  test('garis ayah di kiri, garis ibu di kanan', () {
    final paternal = tl.keys.where((id) => id.startsWith('f_fa'));
    final maternal = tl.keys.where((id) => id.startsWith('f_mo'));
    final paternalRight = paternal
        .map((id) => tl[id]!.dx)
        .reduce((a, b) => a > b ? a : b);
    final maternalLeft = maternal
        .map((id) => tl[id]!.dx)
        .reduce((a, b) => a < b ? a : b);
    expect(paternalRight, lessThan(maternalLeft));
    expect(tl['f_fa']!.dy, lessThan(tl['f']!.dy));
  });
}
