import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

/// Kasus: Bidol dan Gima bersaudara. Bidol punya anak Hati, Gima punya anak
/// Remo. Hati dan Remo itu sepupu, jadi kartunya tidak boleh rapat seperti
/// saudara kandung.
PedigreeGraphData _cousinGraph() => PedigreeGraphData(
  nodes: {
    for (final id in [
      'kakek',
      'nenek',
      'bidol',
      'gima',
      'wati',
      'yanti',
      'hati',
      'remo',
    ])
      id: PedigreeNodeData(id: id, primaryLabel: id),
  },
  families: const [
    PedigreeFamilyData(id: 'g', partner1Id: 'kakek', partner2Id: 'nenek'),
    PedigreeFamilyData(id: 'fb', partner1Id: 'bidol', partner2Id: 'wati'),
    PedigreeFamilyData(id: 'fg', partner1Id: 'gima', partner2Id: 'yanti'),
  ],
  childLinks: const [
    PedigreeChildLinkData(familyId: 'g', personId: 'bidol'),
    PedigreeChildLinkData(familyId: 'g', personId: 'gima'),
    PedigreeChildLinkData(familyId: 'fb', personId: 'hati'),
    PedigreeChildLinkData(familyId: 'fg', personId: 'remo'),
  ],
);

void main() {
  test('sepupu dari keluarga berbeda tidak rapat seperti saudara', () {
    final layout = PedigreeLayoutEngine.build(
      graph: _cousinGraph(),
      focalPersonId: 'bidol',
    )!;

    final hati = layout.nodeTopLeft['hati']!;
    final remo = layout.nodeTopLeft['remo']!;
    final gap = remo.dx - (hati.dx + kPedigreeNodeWidth);

    expect(
      gap,
      greaterThanOrEqualTo(40),
      reason: 'kartu sepupu terlalu rapat',
    );
    expect(gap, greaterThan(kPedigreeSiblingGap));

    final bidolSide = [
      layout.nodeTopLeft['bidol']!.dx,
      layout.nodeTopLeft['wati']!.dx,
    ].reduce((a, b) => a > b ? a : b);
    final gimaSide = [
      layout.nodeTopLeft['gima']!.dx,
      layout.nodeTopLeft['yanti']!.dx,
    ].reduce((a, b) => a < b ? a : b);
    expect(
      gimaSide - (bidolSide + kPedigreeNodeWidth),
      lessThanOrEqualTo(kPedigreeSiblingGap + 4),
      reason: 'saudara kandung terlalu jauh',
    );
  });

  test('garis Remo turun dari pasangan Gima, tidak masuk ke area Hati', () {
    final layout = PedigreeLayoutEngine.build(
      graph: _cousinGraph(),
      focalPersonId: 'bidol',
    )!;

    final hati = layout.nodeTopLeft['hati']!;
    final remo = layout.nodeTopLeft['remo']!;
    final hatiRight = hati.dx + kPedigreeNodeWidth;

    final remoSegments = layout.segments.where(
      (s) => s.childIds.contains('remo'),
    );
    for (final s in remoSegments) {
      for (final p in [s.a, s.b]) {
        expect(
          p.dx,
          greaterThan(hatiRight),
          reason: 'segmen Remo menyentuh kolom Hati',
        );
      }
    }
    expect(remo.dx, greaterThan(hatiRight));
  });

  test('saudara kandung tetap rapat dalam satu keluarga', () {
    final graph = PedigreeGraphData(
      nodes: {
        for (final id in ['ayah', 'ibu', 'a1', 'a2'])
          id: PedigreeNodeData(id: id, primaryLabel: id),
      },
      families: const [
        PedigreeFamilyData(id: 'f', partner1Id: 'ayah', partner2Id: 'ibu'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f', personId: 'a1'),
        PedigreeChildLinkData(familyId: 'f', personId: 'a2'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'a1',
    )!;

    final a1 = layout.nodeTopLeft['a1']!;
    final a2 = layout.nodeTopLeft['a2']!;
    final gap = (a1.dx - a2.dx).abs() - kPedigreeNodeWidth;

    expect(gap, lessThanOrEqualTo(20));
    expect(gap, closeTo(kPedigreeSiblingGap, 4));
  });

  test('bus yang rentangnya bertumpuk dapat lajur berbeda', () {
    final lanes = pedigreeAssignLineLanes([
      (left: 0, right: 200),
      (left: 40, right: 80),
      (left: 220, right: 300),
    ]);
    expect(lanes[0], 0);
    expect(lanes[1], isNot(lanes[0]));
    expect(lanes[2], 0);
  });

  test('garis sepupu, cucu, dan cicit tidak saling potong', () {
    final graph = PedigreeGraphData(
      nodes: {
        for (final id in [
          'gp',
          'gm',
          'p1',
          's1',
          'p2',
          's2',
          'c1',
          'c2',
          'g1',
          'g2',
          'gg1',
          'gg2',
        ])
          id: PedigreeNodeData(id: id, primaryLabel: id),
      },
      families: const [
        PedigreeFamilyData(id: 'g', partner1Id: 'gp', partner2Id: 'gm'),
        PedigreeFamilyData(id: 'a', partner1Id: 'p1', partner2Id: 's1'),
        PedigreeFamilyData(id: 'b', partner1Id: 'p2', partner2Id: 's2'),
        PedigreeFamilyData(id: 'c1', partner1Id: 'c1'),
        PedigreeFamilyData(id: 'c2', partner1Id: 'c2'),
        PedigreeFamilyData(id: 'g1', partner1Id: 'g1'),
        PedigreeFamilyData(id: 'g2', partner1Id: 'g2'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'g', personId: 'p1'),
        PedigreeChildLinkData(familyId: 'g', personId: 'p2'),
        PedigreeChildLinkData(familyId: 'a', personId: 'c1'),
        PedigreeChildLinkData(familyId: 'b', personId: 'c2'),
        PedigreeChildLinkData(familyId: 'c1', personId: 'g1'),
        PedigreeChildLinkData(familyId: 'c2', personId: 'g2'),
        PedigreeChildLinkData(familyId: 'g1', personId: 'gg1'),
        PedigreeChildLinkData(familyId: 'g2', personId: 'gg2'),
      ],
    );
    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'p1',
    )!;
    final segments = layout.segments;
    for (var i = 0; i < segments.length; i++) {
      for (var j = i + 1; j < segments.length; j++) {
        final a = segments[i];
        final b = segments[j];
        if (_sameLineFamily(a, b)) continue;
        expect(
          _linesCross(a, b),
          isFalse,
          reason: 'segmen $i memotong segmen $j',
        );
      }
    }
  });
}

bool _sameLineFamily(PedigreeSegment a, PedigreeSegment b) {
  if (a.parentIds.isNotEmpty &&
      a.childIds.isNotEmpty &&
      _sameIds(a.parentIds, b.parentIds) &&
      _sameIds(a.childIds, b.childIds)) {
    return true;
  }
  return a.spouseIds.isNotEmpty && _sameIds(a.spouseIds, b.spouseIds);
}

bool _sameIds(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  final left = [...a]..sort();
  final right = [...b]..sort();
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) return false;
  }
  return true;
}

bool _linesCross(PedigreeSegment a, PedigreeSegment b) {
  final o1 = _orient(a.a, a.b, b.a);
  final o2 = _orient(a.a, a.b, b.b);
  final o3 = _orient(b.a, b.b, a.a);
  final o4 = _orient(b.a, b.b, a.b);
  if (o1 == 0 && o2 == 0 && o3 == 0 && o4 == 0) {
    final horizontal = (a.a.dy - a.b.dy).abs() < 0.5;
    if (horizontal) {
      return _rangesOverlap(a.a.dx, a.b.dx, b.a.dx, b.b.dx) &&
          (a.a.dy - b.a.dy).abs() < 0.5;
    }
    return _rangesOverlap(a.a.dy, a.b.dy, b.a.dy, b.b.dy) &&
        (a.a.dx - b.a.dx).abs() < 0.5;
  }
  if (_pointOnSegment(a.a, b) ||
      _pointOnSegment(a.b, b) ||
      _pointOnSegment(b.a, a) ||
      _pointOnSegment(b.b, a)) {
    return false;
  }
  return o1 != o2 && o3 != o4;
}

bool _pointOnSegment(Offset p, PedigreeSegment s) {
  if (_orient(s.a, s.b, p) != 0) return false;
  final minX = s.a.dx < s.b.dx ? s.a.dx : s.b.dx;
  final maxX = s.a.dx > s.b.dx ? s.a.dx : s.b.dx;
  final minY = s.a.dy < s.b.dy ? s.a.dy : s.b.dy;
  final maxY = s.a.dy > s.b.dy ? s.a.dy : s.b.dy;
  return p.dx >= minX - 0.5 &&
      p.dx <= maxX + 0.5 &&
      p.dy >= minY - 0.5 &&
      p.dy <= maxY + 0.5;
}

int _orient(Offset a, Offset b, Offset c) {
  final value = (b.dx - a.dx) * (c.dy - a.dy) - (b.dy - a.dy) * (c.dx - a.dx);
  if (value.abs() < 0.01) return 0;
  return value > 0 ? 1 : -1;
}

bool _rangesOverlap(double a1, double a2, double b1, double b2) {
  final left = a1 < a2 ? a1 : a2;
  final right = a1 > a2 ? a1 : a2;
  final otherLeft = b1 < b2 ? b1 : b2;
  final otherRight = b1 > b2 ? b1 : b2;
  return left < otherRight - 0.5 && otherLeft < right - 0.5;
}
