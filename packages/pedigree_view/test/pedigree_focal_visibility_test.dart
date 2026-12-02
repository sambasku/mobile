import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

void main() {
  test('focal badol hides jini parents shows hint on jini', () {
    final graph = PedigreeGraphData(
      nodes: {
        'badol': const PedigreeNodeData(id: 'badol', primaryLabel: 'Badol'),
        'jini': const PedigreeNodeData(id: 'jini', primaryLabel: 'Jini'),
        'bdad': const PedigreeNodeData(id: 'bdad', primaryLabel: 'Ayah Badol'),
        'jmom': const PedigreeNodeData(id: 'jmom', primaryLabel: 'Ibu Jini'),
      },
      families: const [
        PedigreeFamilyData(id: 'f1', partner1Id: 'badol', partner2Id: 'jini'),
        PedigreeFamilyData(id: 'f2', partner1Id: 'bdad', partner2Id: null),
        PedigreeFamilyData(id: 'f3', partner1Id: 'jmom', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f2', personId: 'badol'),
        PedigreeChildLinkData(familyId: 'f3', personId: 'jini'),
      ],
    );

    final view = PedigreeFocalVisibility.compute(
      graph: graph,
      focalPersonId: 'badol',
    );

    expect(view.visiblePersonIds, containsAll(['badol', 'jini', 'bdad']));
    expect(view.visiblePersonIds, isNot(contains('jmom')));
    expect(view.collapsedBranchesByPersonId['jini']?.pivotPersonId, 'jini');

    final display = PedigreeFocalVisibility.subgraph(
      graph: graph,
      visiblePersonIds: view.visiblePersonIds,
    );
    expect(display.containsPerson('jmom'), isFalse);
    expect(display.containsPerson('bdad'), isTrue);
  });

  test('focal view includes siblings of focal', () {
    final graph = PedigreeGraphData(
      nodes: {
        'focal': const PedigreeNodeData(id: 'focal', primaryLabel: 'Fokus'),
        'sib': const PedigreeNodeData(id: 'sib', primaryLabel: 'Saudara'),
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
      },
      families: const [
        PedigreeFamilyData(id: 'f', partner1Id: 'dad', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'f', personId: 'focal'),
        PedigreeChildLinkData(familyId: 'f', personId: 'sib'),
      ],
    );

    final view = PedigreeFocalVisibility.compute(
      graph: graph,
      focalPersonId: 'focal',
    );

    expect(view.visiblePersonIds, containsAll(['focal', 'sib', 'dad']));
  });

  test('focal hides siblings of spouse', () {
    final graph = PedigreeGraphData(
      nodes: {
        'ibnul': const PedigreeNodeData(id: 'ibnul', primaryLabel: 'Ibnul'),
        'ayu': const PedigreeNodeData(id: 'ayu', primaryLabel: 'Ayu'),
        'randy': const PedigreeNodeData(id: 'randy', primaryLabel: 'Randy'),
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah Ayu'),
      },
      families: const [
        PedigreeFamilyData(
          id: 'couple',
          partner1Id: 'ibnul',
          partner2Id: 'ayu',
        ),
        PedigreeFamilyData(id: 'ayuHome', partner1Id: 'dad', partner2Id: null),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'ayuHome', personId: 'ayu'),
        PedigreeChildLinkData(familyId: 'ayuHome', personId: 'randy'),
      ],
    );

    final view = PedigreeFocalVisibility.compute(
      graph: graph,
      focalPersonId: 'ibnul',
    );

    expect(view.visiblePersonIds, containsAll(['ibnul', 'ayu']));
    expect(view.visiblePersonIds, isNot(contains('randy')));
    expect(view.visiblePersonIds, isNot(contains('dad')));
    expect(view.collapsedBranchesByPersonId['ayu']?.pivotPersonId, 'ayu');
  });

  test('sibling children and the second spouse stay visible', () {
    final graph = PedigreeGraphData(
      nodes: {
        'ayu': const PedigreeNodeData(id: 'ayu', primaryLabel: 'Ayu'),
        'rara': const PedigreeNodeData(id: 'rara', primaryLabel: 'Rara'),
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
        'candra': const PedigreeNodeData(id: 'candra', primaryLabel: 'Candra'),
        'istri2': const PedigreeNodeData(id: 'istri2', primaryLabel: 'Istri 2'),
        'anak': const PedigreeNodeData(id: 'anak', primaryLabel: 'Anak'),
        'anak2': const PedigreeNodeData(id: 'anak2', primaryLabel: 'Anak 2'),
      },
      families: const [
        PedigreeFamilyData(id: 'home', partner1Id: 'dad', partner2Id: null),
        PedigreeFamilyData(id: 'm1', partner1Id: 'rara', partner2Id: 'candra'),
        PedigreeFamilyData(
          id: 'm2',
          partner1Id: 'candra',
          partner2Id: 'istri2',
        ),
      ],
      childLinks: const [
        PedigreeChildLinkData(familyId: 'home', personId: 'ayu'),
        PedigreeChildLinkData(familyId: 'home', personId: 'rara'),
        PedigreeChildLinkData(familyId: 'm1', personId: 'anak'),
        PedigreeChildLinkData(familyId: 'm2', personId: 'anak2'),
      ],
    );

    final fromAyu = PedigreeFocalVisibility.compute(
      graph: graph,
      focalPersonId: 'ayu',
    );
    expect(
      fromAyu.visiblePersonIds,
      containsAll(['rara', 'candra', 'istri2', 'anak', 'anak2']),
    );

    final fromIbnul = PedigreeGraphData(
      nodes: {
        ...graph.nodes,
        'ibnul': const PedigreeNodeData(id: 'ibnul', primaryLabel: 'Ibnul'),
      },
      families: [
        ...graph.families,
        const PedigreeFamilyData(
          id: 'couple',
          partner1Id: 'ibnul',
          partner2Id: 'ayu',
        ),
      ],
      childLinks: graph.childLinks,
    );
    final ibnulView = PedigreeFocalVisibility.compute(
      graph: fromIbnul,
      focalPersonId: 'ibnul',
    );
    expect(ibnulView.visiblePersonIds, contains('ayu'));
    expect(ibnulView.visiblePersonIds, isNot(contains('rara')));
    expect(ibnulView.visiblePersonIds, isNot(contains('anak')));
    expect(ibnulView.visiblePersonIds, isNot(contains('anak2')));
  });
}
