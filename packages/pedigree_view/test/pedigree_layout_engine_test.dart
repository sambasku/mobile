import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

void main() {
  test('ayu pov cards do not cover each other', () {
    final graph = PedigreeGraphData(
      nodes: {
        'muzaitun': const PedigreeNodeData(
          id: 'muzaitun',
          primaryLabel: 'Muzaitun',
        ),
        'aspahani': const PedigreeNodeData(
          id: 'aspahani',
          primaryLabel: 'Aspahani',
        ),
        'ayu': const PedigreeNodeData(id: 'ayu', primaryLabel: 'Ayu'),
        'rara': const PedigreeNodeData(id: 'rara', primaryLabel: 'Rara'),
        'randi': const PedigreeNodeData(id: 'randi', primaryLabel: 'Randi'),
        'ibnul': const PedigreeNodeData(id: 'ibnul', primaryLabel: 'Ibnul'),
        'isa': const PedigreeNodeData(id: 'isa', primaryLabel: 'Isa'),
        'dzaki': const PedigreeNodeData(id: 'dzaki', primaryLabel: 'Dzaki'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'parents',
          partner1Id: 'muzaitun',
          partner2Id: 'aspahani',
        ),
        PedigreeFamilyData(
          id: 'couple',
          partner1Id: 'ibnul',
          partner2Id: 'ayu',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'parents', personId: 'ayu'),
        PedigreeChildLinkData(familyId: 'parents', personId: 'rara'),
        PedigreeChildLinkData(familyId: 'parents', personId: 'randi'),
        PedigreeChildLinkData(familyId: 'couple', personId: 'isa'),
        PedigreeChildLinkData(familyId: 'couple', personId: 'dzaki'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'ayu',
    );
    expect(layout, isNotNull);
    final boxes = layout!.nodeTopLeft.entries
        .map((e) {
          return '${e.key} @ ${e.value.dx.toStringAsFixed(0)},${e.value.dy.toStringAsFixed(0)}';
        })
        .join('\n');
    final ids = layout.nodeTopLeft.keys.toList();
    final overlaps = <String>[];
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = layout.nodeTopLeft[ids[i]]!;
        final b = layout.nodeTopLeft[ids[j]]!;
        final ax2 = a.dx + kPedigreeNodeWidth;
        final ay2 = a.dy + kPedigreeNodeHeight;
        final bx2 = b.dx + kPedigreeNodeWidth;
        final by2 = b.dy + kPedigreeNodeHeight;
        final overlap = a.dx < bx2 && ax2 > b.dx && a.dy < by2 && ay2 > b.dy;
        if (overlap) overlaps.add('${ids[i]} x ${ids[j]}');
      }
    }
    expect(overlaps, isEmpty, reason: '$boxes\n$overlaps');
  });

  testWidgets('ayu pov tap hits every person', (tester) async {
    final graph = PedigreeGraphData(
      nodes: {
        'muzaitun': const PedigreeNodeData(
          id: 'muzaitun',
          primaryLabel: 'Muzaitun',
        ),
        'aspahani': const PedigreeNodeData(
          id: 'aspahani',
          primaryLabel: 'Aspahani',
        ),
        'ayu': const PedigreeNodeData(id: 'ayu', primaryLabel: 'Ayu'),
        'rara': const PedigreeNodeData(id: 'rara', primaryLabel: 'Rara'),
        'randi': const PedigreeNodeData(id: 'randi', primaryLabel: 'Randi'),
        'ibnul': const PedigreeNodeData(id: 'ibnul', primaryLabel: 'Ibnul'),
        'isa': const PedigreeNodeData(id: 'isa', primaryLabel: 'Isa'),
        'dzaki': const PedigreeNodeData(id: 'dzaki', primaryLabel: 'Dzaki'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'parents',
          partner1Id: 'muzaitun',
          partner2Id: 'aspahani',
        ),
        PedigreeFamilyData(
          id: 'couple',
          partner1Id: 'ibnul',
          partner2Id: 'ayu',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'parents', personId: 'ayu'),
        PedigreeChildLinkData(familyId: 'parents', personId: 'rara'),
        PedigreeChildLinkData(familyId: 'parents', personId: 'randi'),
        PedigreeChildLinkData(familyId: 'couple', personId: 'isa'),
        PedigreeChildLinkData(familyId: 'couple', personId: 'dzaki'),
      ],
    );
    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'ayu',
    )!;
    final transform = TransformationController();
    final selected = ValueNotifier<String?>('ayu');
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: PedigreeInteractiveCanvas(
          graph: graph,
          focalPersonId: 'ayu',
          theme: PedigreeViewTheme.material(ThemeData.light()),
          transform: transform,
          selectionListenable: selected,
          onTogglePersonSelected: (id) => selected.value = id,
          nodeBuilder: (context, node) {
            return PedigreeDefaultNodeCard(
              theme: PedigreeViewTheme.material(ThemeData.light()),
              node: node,
              avatarBuilder: (_, _, size) =>
                  SizedBox(width: size.width, height: size.height),
            );
          },
        ),
      ),
    );
    pedigreeFocusOnFocal(
      controller: transform,
      viewportSize: const Size(360, 800),
      layout: layout,
      gutter: PedigreeViewportGutter.bejelujor,
    );
    await tester.pump();

    final missed = <String>[];
    var hitBeyondViewportWidth = false;
    for (final name in [
      'Aspahani',
      'Muzaitun',
      'Randi',
      'Rara',
      'Isa',
      'Dzaki',
      'Ibnul',
      'Ayu',
    ]) {
      final center = tester.getCenter(find.text(name));
      final onScreen =
          center.dx >= 0 &&
          center.dx <= 360 &&
          center.dy >= 0 &&
          center.dy <= 800;
      if (!onScreen) continue;
      selected.value = 'ayu';
      await tester.pump();
      await tester.tapAt(center);
      await tester.pump();
      if (selected.value != name.toLowerCase()) {
        missed.add('$name -> ${selected.value}');
      } else if (name != 'Aspahani' && name != 'Dzaki' && name != 'Ayu') {
        hitBeyondViewportWidth = true;
      }
    }
    expect(missed, isEmpty, reason: missed.join(', '));
    expect(hitBeyondViewportWidth, isTrue);
  });

  test('layout engine renders all persons in graph', () {
    final graph = PedigreeGraphData(
      nodes: {
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
        'mom': const PedigreeNodeData(id: 'mom', primaryLabel: 'Ibu'),
        'child': const PedigreeNodeData(id: 'child', primaryLabel: 'Anak'),
        'other': const PedigreeNodeData(id: 'other', primaryLabel: 'Lain'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'f_marriage',
          partner1Id: 'dad',
          partner2Id: 'mom',
        ),
        PedigreeFamilyData(id: 'f_birth', partner1Id: 'dad', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_birth', personId: 'child'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'child',
    );

    expect(layout, isNotNull);
    expect(layout!.nodeTopLeft.length, 4);
    expect(layout.segments, isNotEmpty);
  });

  test('child card sits on the parent midpoint, not the subtree edge', () {
    final graph = PedigreeGraphData(
      nodes: {
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
        'mom': const PedigreeNodeData(id: 'mom', primaryLabel: 'Ibu'),
        'child': const PedigreeNodeData(id: 'child', primaryLabel: 'Anak'),
        'spouse': const PedigreeNodeData(
          id: 'spouse',
          primaryLabel: 'Pasangan',
        ),
        'g1': const PedigreeNodeData(id: 'g1', primaryLabel: 'Cucu 1'),
        'g2': const PedigreeNodeData(id: 'g2', primaryLabel: 'Cucu 2'),
        'g3': const PedigreeNodeData(id: 'g3', primaryLabel: 'Cucu 3'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'f_parents',
          partner1Id: 'dad',
          partner2Id: 'mom',
        ),
        PedigreeFamilyData(
          id: 'f_child',
          partner1Id: 'child',
          partner2Id: 'spouse',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_parents', personId: 'child'),
        PedigreeChildLinkData(familyId: 'f_child', personId: 'g1'),
        PedigreeChildLinkData(familyId: 'f_child', personId: 'g2'),
        PedigreeChildLinkData(familyId: 'f_child', personId: 'g3'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'child',
    )!;
    final tl = layout.nodeTopLeft;
    final parentMid =
        (tl['dad']!.dx + tl['mom']!.dx) / 2 + kPedigreeNodeWidth / 2;
    final childCenter = tl['child']!.dx + kPedigreeNodeWidth / 2;
    expect((childCenter - parentMid).abs(), lessThan(1));
  });

  test('parent-child vertical spine uses node box top/bottom', () {
    final graph = PedigreeGraphData(
      nodes: {
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
        'mom': const PedigreeNodeData(id: 'mom', primaryLabel: 'Ibu'),
        'child': const PedigreeNodeData(id: 'child', primaryLabel: 'Anak'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'f_couple',
          partner1Id: 'dad',
          partner2Id: 'mom',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_couple', personId: 'child'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'child',
    );
    expect(layout, isNotNull);

    final dadTl = layout!.nodeTopLeft['dad']!;
    final childTl = layout.nodeTopLeft['child']!;
    final expectedAnchorY = dadTl.dy + kPedigreeNodeHeight;
    final expectedChildTopY = childTl.dy;

    final hasVerticalDown = layout.segments.any(
      (s) =>
          (s.a.dy - expectedAnchorY).abs() < 0.01 &&
          s.b.dy > s.a.dy &&
          (s.a.dx - s.b.dx).abs() < 0.01,
    );
    final hasDropToChild = layout.segments.any(
      (s) => (s.b.dy - expectedChildTopY).abs() < 0.01 && s.b.dy > s.a.dy,
    );
    expect(hasVerticalDown, isTrue, reason: 'spine down from parent card');
    expect(hasDropToChild, isTrue, reason: 'drop to child card top');

    final couple = layout.segments.where((s) => s.spouseIds.isNotEmpty);
    expect(couple, isNotEmpty);
    expect(
      couple.every((s) => (s.a.dy - s.b.dy).abs() < 0.01),
      isTrue,
      reason: 'spouse link is horizontal',
    );

    final descent = layout.segments.where(
      (s) => s.flowSignFor('child') != 0 || s.flowSignFor('dad') != 0,
    );
    expect(descent, isNotEmpty);
    expect(descent.every((s) => s.flowSignFor('dad') == 1), isTrue);
    expect(descent.every((s) => s.flowSignFor('child') == -1), isTrue);
    expect(descent.every((s) => s.flowSignFor('mom') == 1), isTrue);

    final ancestors = pedigreeAncestorIds(graph, 'child');
    final descendants = pedigreeDescendantIds(graph, 'child');
    final coupleLine = layout.segments.where((s) => s.spouseIds.isNotEmpty);
    expect(coupleLine, isNotEmpty);
    expect(
      coupleLine.every(
        (s) => s.flowsOnLineage(
          ancestorsIncludingSelf: ancestors,
          descendantsIncludingSelf: descendants,
        ),
      ),
      isTrue,
    );
  });

  test('descendant flow is one way and includes grandchildren', () {
    final graph = PedigreeGraphData(
      nodes: {
        'gp': const PedigreeNodeData(id: 'gp', primaryLabel: 'Nenek'),
        'parent': const PedigreeNodeData(id: 'parent', primaryLabel: 'Ayah'),
        'child': const PedigreeNodeData(id: 'child', primaryLabel: 'Anak'),
        'grand': const PedigreeNodeData(id: 'grand', primaryLabel: 'Cucu'),
      },
      families: const [
        PedigreeFamilyData(id: 'f_gp', partner1Id: 'gp'),
        PedigreeFamilyData(id: 'f_parent', partner1Id: 'parent'),
        PedigreeFamilyData(id: 'f_child', partner1Id: 'child'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_gp', personId: 'parent'),
        PedigreeChildLinkData(familyId: 'f_parent', personId: 'child'),
        PedigreeChildLinkData(familyId: 'f_child', personId: 'grand'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'parent',
    );
    expect(layout, isNotNull);

    final fromGrand = pedigreeAncestorIds(graph, 'grand');
    final downFromGrand = pedigreeDescendantIds(graph, 'grand');
    expect(fromGrand, containsAll(['grand', 'child', 'parent', 'gp']));

    final flowing = layout!.segments.where(
      (s) => s.flowsOnLineage(
        ancestorsIncludingSelf: fromGrand,
        descendantsIncludingSelf: downFromGrand,
      ),
    );
    expect(flowing.any((s) => s.childIds.contains('grand')), isTrue);
    expect(flowing.any((s) => s.childIds.contains('child')), isTrue);
    expect(flowing.any((s) => s.childIds.contains('parent')), isTrue);
  });

  test('in-law parent units sit above their child not merged', () {
    final graph = PedigreeGraphData(
      nodes: {
        'badol': const PedigreeNodeData(id: 'badol', primaryLabel: 'Badol'),
        'wife': const PedigreeNodeData(id: 'wife', primaryLabel: 'Istri'),
        'bdad': const PedigreeNodeData(id: 'bdad', primaryLabel: 'Ayah Badol'),
        'bmom': const PedigreeNodeData(id: 'bmom', primaryLabel: 'Ibu Badol'),
        'wdad': const PedigreeNodeData(id: 'wdad', primaryLabel: 'Ayah istri'),
        'wmom': const PedigreeNodeData(id: 'wmom', primaryLabel: 'Ibu istri'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'f_couple',
          partner1Id: 'badol',
          partner2Id: 'wife',
        ),
        PedigreeFamilyData(
          id: 'f_badol_p',
          partner1Id: 'bdad',
          partner2Id: 'bmom',
        ),
        PedigreeFamilyData(
          id: 'f_wife_p',
          partner1Id: 'wdad',
          partner2Id: 'wmom',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_badol_p', personId: 'badol'),
        PedigreeChildLinkData(familyId: 'f_wife_p', personId: 'wife'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'badol',
    );
    expect(layout, isNotNull);

    double centerX(String id) =>
        layout!.nodeTopLeft[id]!.dx + kPedigreeNodeWidth / 2;
    final badolX = centerX('badol');
    final wifeX = centerX('wife');
    final bdadX = centerX('bdad');
    final wdadX = centerX('wdad');

    expect((bdadX - badolX).abs(), lessThan(kPedigreeNodeWidth));
    expect((wdadX - wifeX).abs(), lessThan(kPedigreeNodeWidth));
    expect((bdadX - wdadX).abs(), greaterThan(kPedigreeNodeWidth + 4));
  });

  test('siblings share one row under shared parent', () {
    final graph = PedigreeGraphData(
      nodes: {
        'jokol': const PedigreeNodeData(id: 'jokol', primaryLabel: 'Jokol'),
        'badol': const PedigreeNodeData(id: 'badol', primaryLabel: 'Badol'),
        'bidol': const PedigreeNodeData(id: 'bidol', primaryLabel: 'Bidol'),
      },
      families: const [
        PedigreeFamilyData(id: 'f_all', partner1Id: 'jokol', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_all', personId: 'badol'),
        PedigreeChildLinkData(familyId: 'f_all', personId: 'bidol'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'badol',
    );
    expect(layout, isNotNull);
    expect(layout!.nodeTopLeft['badol']!.dy, layout.nodeTopLeft['bidol']!.dy);
    expect(
      layout.nodeTopLeft['jokol']!.dy < layout.nodeTopLeft['badol']!.dy,
      isTrue,
    );
  });

  test('siblings with sortKey sit older-left then unknown', () {
    final graph = PedigreeGraphData(
      nodes: {
        'ayah': const PedigreeNodeData(id: 'ayah', primaryLabel: 'Ayah'),
        'muda': const PedigreeNodeData(
          id: 'muda',
          primaryLabel: 'Muda',
          sortKey: '0\u00011980-01-01\u0001muda\u0001muda',
        ),
        'tua': const PedigreeNodeData(
          id: 'tua',
          primaryLabel: 'Tua',
          sortKey: '0\u00011950-01-01\u0001tua\u0001tua',
        ),
        'tanpa': const PedigreeNodeData(
          id: 'tanpa',
          primaryLabel: 'Tanpa',
          sortKey: '1\u0001tanpa\u0001tanpa',
        ),
      },
      families: const [
        PedigreeFamilyData(id: 'f', partner1Id: 'ayah', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f', personId: 'muda'),
        PedigreeChildLinkData(familyId: 'f', personId: 'tanpa'),
        PedigreeChildLinkData(familyId: 'f', personId: 'tua'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'tua',
    );
    expect(layout, isNotNull);
    final xTua = layout!.nodeTopLeft['tua']!.dx;
    final xMuda = layout.nodeTopLeft['muda']!.dx;
    final xTanpa = layout.nodeTopLeft['tanpa']!.dx;
    expect(xTua < xMuda, isTrue);
    expect(xMuda < xTanpa, isTrue);
  });

  test('child with known parent is not orphaned to extra row', () {
    final graph = PedigreeGraphData(
      nodes: {
        'jokol': const PedigreeNodeData(id: 'jokol', primaryLabel: 'Jokol'),
        'badol': const PedigreeNodeData(id: 'badol', primaryLabel: 'Badol'),
        'bidol': const PedigreeNodeData(id: 'bidol', primaryLabel: 'Bidol'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'f_couple',
          partner1Id: 'jokol',
          partner2Id: 'ibu',
        ),
        PedigreeFamilyData(id: 'f_solo', partner1Id: 'jokol', partner2Id: null),
        PedigreeFamilyData(id: 'f_ibu', partner1Id: 'ibu', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_couple', personId: 'badol'),
        PedigreeChildLinkData(familyId: 'f_solo', personId: 'bidol'),
        PedigreeChildLinkData(familyId: 'f_couple', personId: 'bidol'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'badol',
    );
    expect(layout, isNotNull);
    expect(layout!.nodeTopLeft['bidol']!.dy, layout.nodeTopLeft['badol']!.dy);
  });

  test('children of each marriage sit under that couple', () {
    final graph = PedigreeGraphData(
      nodes: {
        'rara': const PedigreeNodeData(id: 'rara', primaryLabel: 'Rara'),
        'candra': const PedigreeNodeData(id: 'candra', primaryLabel: 'Candra'),
        'istri': const PedigreeNodeData(id: 'istri', primaryLabel: 'Istri 2'),
        'a1': const PedigreeNodeData(id: 'a1', primaryLabel: 'Anak 1'),
        'a2': const PedigreeNodeData(id: 'a2', primaryLabel: 'Anak 2'),
        'b1': const PedigreeNodeData(id: 'b1', primaryLabel: 'Anak B'),
      },
      families: const [
        PedigreeFamilyData(id: 'm1', partner1Id: 'rara', partner2Id: 'candra'),
        PedigreeFamilyData(id: 'm2', partner1Id: 'candra', partner2Id: 'istri'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'm1', personId: 'a1'),
        PedigreeChildLinkData(familyId: 'm1', personId: 'a2'),
        PedigreeChildLinkData(familyId: 'm2', personId: 'b1'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'candra',
    );
    expect(layout, isNotNull);

    double center(String id) =>
        layout!.nodeTopLeft[id]!.dx + kPedigreeNodeWidth / 2;

    expect(center('rara') < center('candra'), isTrue);
    expect(center('candra') < center('istri'), isTrue);
    expect(layout!.nodeTopLeft['rara']!.dy, layout.nodeTopLeft['istri']!.dy);
    expect(layout.nodeTopLeft['a1']!.dy, layout.nodeTopLeft['b1']!.dy);
    expect(
      layout.nodeTopLeft['a1']!.dy > layout.nodeTopLeft['candra']!.dy,
      isTrue,
    );

    final mid1 = (center('rara') + center('candra')) / 2;
    final mid2 = (center('candra') + center('istri')) / 2;
    final kids1 = (center('a1') + center('a2')) / 2;
    expect((kids1 - mid1).abs(), lessThan((kids1 - mid2).abs()));
    expect((center('b1') - mid2).abs(), lessThan((center('b1') - mid1).abs()));

    final coupleGap =
        layout.nodeTopLeft['candra']!.dx -
        layout.nodeTopLeft['rara']!.dx -
        kPedigreeNodeWidth;
    final secondGap =
        layout.nodeTopLeft['istri']!.dx -
        layout.nodeTopLeft['candra']!.dx -
        kPedigreeNodeWidth;
    expect(secondGap, lessThan(coupleGap + 32));

    final ids = layout.nodeTopLeft.keys.toList();
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = layout.nodeTopLeft[ids[i]]!;
        final b = layout.nodeTopLeft[ids[j]]!;
        final overlap =
            a.dx < b.dx + kPedigreeNodeWidth &&
            a.dx + kPedigreeNodeWidth > b.dx &&
            a.dy < b.dy + kPedigreeNodeHeight &&
            a.dy + kPedigreeNodeHeight > b.dy;
        expect(overlap, isFalse, reason: '${ids[i]} x ${ids[j]}');
      }
    }
  });

  test('cousin marriage stays in each birth family', () {
    final graph = PedigreeGraphData(
      nodes: {
        'gp': const PedigreeNodeData(id: 'gp', primaryLabel: 'Kakek'),
        'rara': const PedigreeNodeData(id: 'rara', primaryLabel: 'Rara'),
        'randi': const PedigreeNodeData(id: 'randi', primaryLabel: 'Randi'),
        'a1': const PedigreeNodeData(id: 'a1', primaryLabel: 'Anak Rara'),
        'cousinA': const PedigreeNodeData(
          id: 'cousinA',
          primaryLabel: 'Sepupu A',
        ),
        'cousinB': const PedigreeNodeData(
          id: 'cousinB',
          primaryLabel: 'Sepupu B',
        ),
        'b2': const PedigreeNodeData(id: 'b2', primaryLabel: 'Anak Randi'),
      },
      families: const [
        PedigreeFamilyData(id: 'f_gp', partner1Id: 'gp'),
        PedigreeFamilyData(id: 'f_rara', partner1Id: 'rara'),
        PedigreeFamilyData(id: 'f_randi', partner1Id: 'randi'),
        PedigreeFamilyData(
          id: 'f_kin',
          partner1Id: 'cousinA',
          partner2Id: 'cousinB',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_gp', personId: 'rara'),
        PedigreeChildLinkData(familyId: 'f_gp', personId: 'randi'),
        PedigreeChildLinkData(familyId: 'f_rara', personId: 'a1'),
        PedigreeChildLinkData(familyId: 'f_rara', personId: 'cousinA'),
        PedigreeChildLinkData(familyId: 'f_randi', personId: 'cousinB'),
        PedigreeChildLinkData(familyId: 'f_randi', personId: 'b2'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'gp',
    );
    expect(layout, isNotNull);
    final placed = layout!;
    expect(pedigreeKinMarriageKeys(graph), contains('cousinA|cousinB'));
    expect(pedigreeKinSpouseIds(graph)['cousinA'], contains('cousinB'));

    final rowY = placed.nodeTopLeft['cousinA']!.dy;
    final order =
        placed.nodeTopLeft.entries
            .where((e) => (e.value.dy - rowY).abs() < 0.5)
            .map((e) => e.key)
            .toList()
          ..sort(
            (a, b) =>
                placed.nodeTopLeft[a]!.dx.compareTo(placed.nodeTopLeft[b]!.dx),
          );
    int at(String id) => order.indexOf(id);
    expect((at('a1') - at('cousinA')).abs(), 1);
    expect((at('cousinB') - at('b2')).abs(), 1);

    final spouseLine = placed.segments.any(
      (s) =>
          s.parentIds.isEmpty &&
          s.childIds.isEmpty &&
          (s.a.dx - s.b.dx).abs() > kPedigreeNodeWidth,
    );
    expect(spouseLine, isFalse);
  });

  test('childless sibling couple sits next to its sibling, no wide gap', () {
    final graph = PedigreeGraphData(
      nodes: {
        'gp': const PedigreeNodeData(id: 'gp', primaryLabel: 'Ortu'),
        'rara': const PedigreeNodeData(id: 'rara', primaryLabel: 'Rara'),
        'randi': const PedigreeNodeData(id: 'randi', primaryLabel: 'Randi'),
        'istri_randi': const PedigreeNodeData(
          id: 'istri_randi',
          primaryLabel: 'Istri Randi',
        ),
        'candra': const PedigreeNodeData(id: 'candra', primaryLabel: 'Candra'),
        'istri2': const PedigreeNodeData(id: 'istri2', primaryLabel: 'Istri 2'),
        'k1': const PedigreeNodeData(id: 'k1', primaryLabel: 'Anak 1'),
        'k2': const PedigreeNodeData(id: 'k2', primaryLabel: 'Anak 2'),
        'k3': const PedigreeNodeData(id: 'k3', primaryLabel: 'Anak 3'),
      },
      families: const [
        PedigreeFamilyData(id: 'f_gp', partner1Id: 'gp'),
        PedigreeFamilyData(
          id: 'm_randi',
          partner1Id: 'randi',
          partner2Id: 'istri_randi',
        ),
        PedigreeFamilyData(id: 'm1', partner1Id: 'rara', partner2Id: 'candra'),
        PedigreeFamilyData(
          id: 'm2',
          partner1Id: 'candra',
          partner2Id: 'istri2',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f_gp', personId: 'rara'),
        PedigreeChildLinkData(familyId: 'f_gp', personId: 'randi'),
        PedigreeChildLinkData(familyId: 'm1', personId: 'k1'),
        PedigreeChildLinkData(familyId: 'm1', personId: 'k2'),
        PedigreeChildLinkData(familyId: 'm2', personId: 'k3'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'rara',
    );
    expect(layout, isNotNull);
    final tl = layout!.nodeTopLeft;

    final row = ['rara', 'candra', 'istri2', 'randi', 'istri_randi']
      ..sort((a, b) => tl[a]!.dx.compareTo(tl[b]!.dx));
    for (var i = 1; i < row.length; i++) {
      final gap = tl[row[i]]!.dx - tl[row[i - 1]]!.dx - kPedigreeNodeWidth;
      final sameFamily =
          (row[i] == 'randi' || row[i] == 'istri_randi') &&
          (row[i - 1] == 'randi' || row[i - 1] == 'istri_randi');
      if (sameFamily) continue;
      expect(
        gap,
        lessThan(kPedigreeNodeWidth),
        reason: '${row[i - 1]} -> ${row[i]}',
      );
    }

    final randiGroup = ['randi', 'istri_randi']
      ..sort((a, b) => tl[a]!.dx.compareTo(tl[b]!.dx));
    final others = row.where((id) => !randiGroup.contains(id)).toList();
    final left = tl[randiGroup.first]!.dx;
    final right = tl[randiGroup.last]!.dx + kPedigreeNodeWidth;

    var nearest = double.infinity;
    for (final id in others) {
      final o = tl[id]!.dx;
      final gap = o >= right ? o - right : left - (o + kPedigreeNodeWidth);
      if (gap < nearest) nearest = gap;
    }
    expect(nearest, lessThan(kPedigreeNodeWidth / 2));
  });

  test('divorced couple line is flagged dissolved, married line is not', () {
    final graph = PedigreeGraphData(
      nodes: {
        'ibnul': const PedigreeNodeData(id: 'ibnul', primaryLabel: 'Ibnul'),
        'ayu': const PedigreeNodeData(id: 'ayu', primaryLabel: 'Ayu'),
        'budi': const PedigreeNodeData(id: 'budi', primaryLabel: 'Budi'),
        'siti': const PedigreeNodeData(id: 'siti', primaryLabel: 'Siti'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'f_divorced',
          partner1Id: 'ibnul',
          partner2Id: 'ayu',
          dissolved: true,
        ),
        PedigreeFamilyData(
          id: 'f_married',
          partner1Id: 'budi',
          partner2Id: 'siti',
        ),
      ],
      childLinks: const [],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'ibnul',
    );
    final spouseSegments = layout!.segments
        .where((s) => s.spouseIds.isNotEmpty)
        .toList();
    final divorced = spouseSegments.singleWhere(
      (s) => s.spouseIds.toSet().containsAll({'ibnul', 'ayu'}),
    );
    final married = spouseSegments.singleWhere(
      (s) => s.spouseIds.toSet().containsAll({'budi', 'siti'}),
    );
    expect(divorced.dissolved, isTrue);
    expect(married.dissolved, isFalse);
  });

  test(
    'one wife two husbands: children of each marriage never share a bus',
    () {
      final graph = PedigreeGraphData(
        nodes: {
          'w': const PedigreeNodeData(id: 'w', primaryLabel: 'W'),
          'h1': const PedigreeNodeData(id: 'h1', primaryLabel: 'H1'),
          'h2': const PedigreeNodeData(id: 'h2', primaryLabel: 'H2'),
          'c1': const PedigreeNodeData(id: 'c1', primaryLabel: 'C1'),
          'c2': const PedigreeNodeData(id: 'c2', primaryLabel: 'C2'),
          'c3': const PedigreeNodeData(id: 'c3', primaryLabel: 'C3'),
        },
        families: const [
          PedigreeFamilyData(id: 'f1', partner1Id: 'h1', partner2Id: 'w'),
          PedigreeFamilyData(id: 'f2', partner1Id: 'h2', partner2Id: 'w'),
        ],
        childLinks: const [
          PedigreeChildLinkData(familyId: 'f1', personId: 'c1'),
          PedigreeChildLinkData(familyId: 'f1', personId: 'c2'),
          PedigreeChildLinkData(familyId: 'f2', personId: 'c3'),
        ],
      );

      for (final focal in ['w', 'c1', 'c3']) {
        final layout = PedigreeLayoutEngine.build(
          graph: graph,
          focalPersonId: focal,
        )!;
        for (final seg in layout.segments) {
          final kids = seg.childIds.toSet();
          expect(
            kids.containsAll({'c1', 'c3'}),
            isFalse,
            reason: 'focal $focal: bus joins children of two husbands',
          );
          expect(
            kids.containsAll({'c2', 'c3'}),
            isFalse,
            reason: 'focal $focal: bus joins children of two husbands',
          );
        }
      }
    },
  );

  test('polygamy: half-siblings get parent-unit gap, full siblings tighter', () {
    final graph = PedigreeGraphData(
      nodes: {
        for (final id in ['ayah', 'ibuA', 'ibuB', 'anakA1', 'anakA2', 'anakB1'])
          id: PedigreeNodeData(id: id, primaryLabel: id),
      },
      families: const [
        PedigreeFamilyData(id: 'mA', partner1Id: 'ayah', partner2Id: 'ibuA'),
        PedigreeFamilyData(id: 'mB', partner1Id: 'ayah', partner2Id: 'ibuB'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'mA', personId: 'anakA1'),
        PedigreeChildLinkData(familyId: 'mA', personId: 'anakA2'),
        PedigreeChildLinkData(familyId: 'mB', personId: 'anakB1'),
      ],
    );
    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'ayah',
    )!;
    final tl = layout.nodeTopLeft;
    final fullSiblingGap =
        (tl['anakA2']!.dx - tl['anakA1']!.dx).abs() - kPedigreeNodeWidth;
    final childRow = ['anakA1', 'anakA2', 'anakB1']
      ..sort((a, b) => tl[a]!.dx.compareTo(tl[b]!.dx));
    final adjacentHalfGap =
        tl[childRow[2]]!.dx -
        tl[childRow[1]]!.dx -
        kPedigreeNodeWidth;

    expect(fullSiblingGap, lessThanOrEqualTo(20));
    expect(
      adjacentHalfGap,
      greaterThanOrEqualTo(kPedigreeParentUnitGap - 8),
    );
    expect(adjacentHalfGap, greaterThan(fullSiblingGap));
  });

  test('cousins keep a wider gap than siblings', () {
    final graph = PedigreeGraphData(
      nodes: {
        for (final id in ['gp', 'p1', 'p2', 's1', 'c1', 'c2'])
          id: PedigreeNodeData(id: id, primaryLabel: id),
      },
      families: const [
        PedigreeFamilyData(id: 'g', partner1Id: 'gp'),
        PedigreeFamilyData(id: 'a', partner1Id: 'p1', partner2Id: 's1'),
        PedigreeFamilyData(id: 'b', partner1Id: 'p2'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'g', personId: 'p1'),
        PedigreeChildLinkData(familyId: 'g', personId: 'p2'),
        PedigreeChildLinkData(familyId: 'a', personId: 'c1'),
        PedigreeChildLinkData(familyId: 'b', personId: 'c2'),
      ],
    );
    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'p1',
    )!;
    final tl = layout.nodeTopLeft;
    final cousinGap = (tl['c1']!.dx - tl['c2']!.dx).abs() - kPedigreeNodeWidth;
    expect(cousinGap, greaterThanOrEqualTo(40));
    expect(cousinGap, greaterThan(kPedigreeSiblingGap));

    final ids = tl.keys.toList();
    for (var i = 0; i < ids.length; i++) {
      for (var j = i + 1; j < ids.length; j++) {
        final a = tl[ids[i]]!;
        final b = tl[ids[j]]!;
        final overlap =
            a.dx < b.dx + kPedigreeNodeWidth &&
            a.dx + kPedigreeNodeWidth > b.dx &&
            a.dy < b.dy + kPedigreeNodeHeight &&
            a.dy + kPedigreeNodeHeight > b.dy;
        expect(overlap, isFalse, reason: '${ids[i]} x ${ids[j]}');
      }
    }
  });

  test('two husbands sit beside the wife, lines touch the photos', () {
    final graph = PedigreeGraphData(
      nodes: {
        'h1': const PedigreeNodeData(id: 'h1', primaryLabel: 'Sukarni'),
        'w': const PedigreeNodeData(id: 'w', primaryLabel: 'Nurjanah'),
        'h2': const PedigreeNodeData(id: 'h2', primaryLabel: 'Komar'),
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
        'c1': const PedigreeNodeData(id: 'c1', primaryLabel: 'Rafif'),
        'c2': const PedigreeNodeData(id: 'c2', primaryLabel: 'Tiri'),
      },
      families: const [
        PedigreeFamilyData(id: 'f1', partner1Id: 'h1', partner2Id: 'w'),
        PedigreeFamilyData(id: 'f2', partner1Id: 'h2', partner2Id: 'w'),
        PedigreeFamilyData(id: 'f_dad', partner1Id: 'dad'),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f1', personId: 'c1'),
        PedigreeChildLinkData(familyId: 'f2', personId: 'c2'),
        PedigreeChildLinkData(familyId: 'f_dad', personId: 'h1'),
      ],
    );

    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'c1',
    )!;
    final tl = layout.nodeTopLeft;
    final row = ['h1', 'w', 'h2']
      ..sort((a, b) => tl[a]!.dx.compareTo(tl[b]!.dx));
    expect(row[1], 'w');
    expect((tl['h1']!.dy - tl['w']!.dy).abs(), lessThan(0.5));
    expect((tl['h2']!.dy - tl['w']!.dy).abs(), lessThan(0.5));
    expect(tl['dad']!.dy, lessThan(tl['h1']!.dy));
    final dadCenter = tl['dad']!.dx + kPedigreeNodeWidth / 2;
    final h1Center = tl['h1']!.dx + kPedigreeNodeWidth / 2;
    expect((dadCenter - h1Center).abs(), lessThan(kPedigreeNodeWidth));

    double avatarCenter(String id) => tl[id]!.dx + kPedigreeNodeWidth / 2;
    final half = kPedigreeAvatarOuterSize / 2;
    final midY = kPedigreeAvatarBandHeight / 2;

    for (final pair in [
      ['h1', 'w'],
      ['h2', 'w'],
    ]) {
      final seg = layout.segments.singleWhere(
        (s) => s.spouseIds.toSet().containsAll(pair),
      );
      expect((seg.a.dy - seg.b.dy).abs(), lessThan(0.5));
      final left = tl[pair[0]]!.dx <= tl[pair[1]]!.dx ? pair[0] : pair[1];
      final right = left == pair[0] ? pair[1] : pair[0];
      expect(seg.a.dx, closeTo(avatarCenter(left) + half, 0.1));
      expect(seg.b.dx, closeTo(avatarCenter(right) - half, 0.1));
      expect(seg.a.dy, closeTo(tl[left]!.dy + midY, 0.1));
    }

    for (final seg in layout.segments.where((s) => s.spouseIds.isNotEmpty)) {
      expect((seg.a.dy - seg.b.dy).abs(), lessThan(0.5));
    }
    for (final seg in layout.segments) {
      final kids = seg.childIds.toSet();
      expect(kids.containsAll({'c1', 'c2'}), isFalse);
    }
  });

  test('photo fills the card width and height matches the content', () {
    expect(kPedigreeNodeWidth, 104);
    expect(kPedigreeAvatarOuterSize, kPedigreeNodeWidth);
    expect(
      kPedigreeNodeHeight,
      kPedigreeAvatarBandHeight +
          kPedigreeContentPaddingV +
          kPedigreePrimaryLabelHeight +
          kPedigreeLabelGap +
          kPedigreeMetaRowHeight +
          kPedigreeContentPaddingV +
          kPedigreeAccentStripeHeight,
    );
  });
}
