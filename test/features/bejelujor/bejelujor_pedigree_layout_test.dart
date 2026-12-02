import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';

void main() {
  test('Bejelujor fixture via PedigreeGraphData', () {
    final graph = PedigreeGraphData(
      nodes: {
        'dad': const PedigreeNodeData(id: 'dad', primaryLabel: 'Ayah'),
        'mom': const PedigreeNodeData(id: 'mom', primaryLabel: 'Ibu'),
        'child': const PedigreeNodeData(id: 'child', primaryLabel: 'Anak'),
        'other': const PedigreeNodeData(id: 'other', primaryLabel: 'Lain'),
      },
      families: const [
        PedigreeFamilyData(id: 'f_marriage', partner1Id: 'dad', partner2Id: 'mom'),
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
    expect(layout.nodeTopLeft.containsKey('dad'), isTrue);
    expect(layout.segments, isNotEmpty);
  });
}