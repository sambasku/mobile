import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_graph_rules.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';

void main() {
  test('tolak siklus orang tua-anak', () {
    const families = [
      BejelujorFamily(
        id: 'f1',
        treeId: 't1',
        partner1Id: 'p1',
        partner2Id: null,
        updatedAt: 'x',
      ),
    ];
    const children = [
      BejelujorFamilyChild(
        familyId: 'f1',
        personId: 'c1',
        pedigree: BejelujorPedigree.birth,
        sortOrder: 0,
      ),
    ];

    expect(
      bejelujorWouldCreateParentCycle(
        childId: 'c1',
        proposedParentId: 'p1',
        families: families,
        childrenLinks: children,
      ),
      isFalse,
    );

    expect(
      bejelujorWouldCreateParentCycle(
        childId: 'p1',
        proposedParentId: 'c1',
        families: families,
        childrenLinks: children,
      ),
      isTrue,
    );
  });
}