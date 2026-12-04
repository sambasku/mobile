import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

PedigreeGraphData _threeGenTree() {
  //        GF  GM
  //         \ /
  //          F   M
  //           \ /
  //            X
  return const PedigreeGraphData(
    nodes: {
      'x': PedigreeNodeData(id: 'x', primaryLabel: 'X'),
      'f': PedigreeNodeData(id: 'f', primaryLabel: 'F'),
      'm': PedigreeNodeData(id: 'm', primaryLabel: 'M'),
      'gf': PedigreeNodeData(id: 'gf', primaryLabel: 'GF'),
      'gm': PedigreeNodeData(id: 'gm', primaryLabel: 'GM'),
    },
    families: [
      PedigreeFamilyData(id: 'parents', partner1Id: 'f', partner2Id: 'm'),
      PedigreeFamilyData(id: 'paternal', partner1Id: 'gf', partner2Id: 'gm'),
    ],
    childLinks: [
      PedigreeChildLinkData(familyId: 'parents', personId: 'x'),
      PedigreeChildLinkData(familyId: 'paternal', personId: 'f'),
    ],
  );
}

void main() {
  test('generations 4/5/6 punya kapasitas slot 31/63/127', () {
    expect(PedigreeFanLayout.slotCapacity(4), 31);
    expect(PedigreeFanLayout.slotCapacity(5), 63);
    expect(PedigreeFanLayout.slotCapacity(6), 127);
  });

  test('build menempatkan fokus + leluhur; bukan keturunan', () {
    final layout = PedigreeFanLayout.build(
      graph: _threeGenTree(),
      focalPersonId: 'x',
      generations: 4,
    );
    expect(layout, isNotNull);
    expect(layout!.centers.containsKey('x'), isTrue);
    expect(layout.centers.containsKey('f'), isTrue);
    expect(layout.centers.containsKey('m'), isTrue);
    expect(layout.centers.containsKey('gf'), isTrue);
    expect(layout.centers.containsKey('gm'), isTrue);
    // Tidak ada orang di luar jalur leluhur.
    expect(layout.centers.length, 5);
  });

  test('radius naik tiap generasi; fokus paling dalam', () {
    final layout = PedigreeFanLayout.build(
      graph: _threeGenTree(),
      focalPersonId: 'x',
      generations: 4,
    )!;
    final origin = layout.origin;
    double dist(String id) => (layout.centers[id]! - origin).distance;

    expect(dist('x'), lessThan(dist('f')));
    expect(dist('f'), lessThan(dist('gf') + 0.01));
    // Ortu sejajar radius.
    expect((dist('f') - dist('m')).abs(), lessThan(1.0));
  });

  test('semua pusat di dalam canvasBounds', () {
    final layout = PedigreeFanLayout.build(
      graph: _threeGenTree(),
      focalPersonId: 'x',
      generations: 6,
    )!;
    final b = layout.canvasBounds;
    expect(b.width, greaterThan(0));
    expect(b.height, greaterThan(0));
    for (final c in layout.centers.values) {
      expect(c.dx, inInclusiveRange(b.left, b.right));
      expect(c.dy, inInclusiveRange(b.top, b.bottom));
    }
  });

  test('sudut leluhur di setengah lingkaran atas (±90° dari atas)', () {
    final layout = PedigreeFanLayout.build(
      graph: _threeGenTree(),
      focalPersonId: 'x',
      generations: 4,
    )!;
    final origin = layout.origin;
    for (final id in ['f', 'm', 'gf', 'gm']) {
      final v = layout.centers[id]! - origin;
      // atan2: 0 = kanan, -pi/2 = atas. Fan kita dari kiri (-pi) ke kanan (0)
      // lewat atas (-pi/2), atau dari -pi .. 0.
      final angle = math.atan2(v.dy, v.dx);
      expect(angle, inInclusiveRange(-math.pi - 0.01, 0.01));
    }
  });

  test('focal tidak ada → null', () {
    expect(
      PedigreeFanLayout.build(
        graph: _threeGenTree(),
        focalPersonId: 'missing',
        generations: 4,
      ),
      isNull,
    );
  });

  test('generations di luar 4..6 dilimit', () {
    final low = PedigreeFanLayout.build(
      graph: _threeGenTree(),
      focalPersonId: 'x',
      generations: 2,
    )!;
    final high = PedigreeFanLayout.build(
      graph: _threeGenTree(),
      focalPersonId: 'x',
      generations: 99,
    )!;
    expect(low.generations, 4);
    expect(high.generations, 6);
  });
}
