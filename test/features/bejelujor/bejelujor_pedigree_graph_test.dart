import 'package:flutter_test/flutter_test.dart';
import 'package:pedigree_view/pedigree_view.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_pedigree_graph.dart';

BejelujorGraphSnapshot _snapshot({
  required List<BejelujorFamily> families,
  required List<BejelujorFamilyChild> children,
  List<BejelujorPerson> persons = const [],
}) {
  return BejelujorGraphSnapshot(
    tree: BejelujorTree(
      id: 't',
      title: 'Test',
      createdAt: '',
      updatedAt: '',
    ),
    persons: persons,
    families: families,
    children: children,
    events: const [],
    primaryPhotoByPersonId: const {},
  );
}

void main() {
  test('solo-child joins best couple family cohort', () {
    const snapshot = BejelujorGraphSnapshot(
      tree: BejelujorTree(
        id: 't',
        title: 'Test',
        createdAt: '',
        updatedAt: '',
      ),
      persons: const [],
      families: [
        BejelujorFamily(
          id: 'f_solo',
          treeId: 't',
          partner1Id: 'jokol',
          partner2Id: null,
          updatedAt: '',
        ),
        BejelujorFamily(
          id: 'f_couple',
          treeId: 't',
          partner1Id: 'jokol',
          partner2Id: 'ibu',
          updatedAt: '',
        ),
      ],
      children: [
        BejelujorFamilyChild(
          familyId: 'f_couple',
          personId: 'badol',
          pedigree: BejelujorPedigree.birth,
          sortOrder: 0,
        ),
        BejelujorFamilyChild(
          familyId: 'f_solo',
          personId: 'bidol',
          pedigree: BejelujorPedigree.birth,
          sortOrder: 0,
        ),
      ],
      events: const [],
      primaryPhotoByPersonId: const {},
    );

    final links = bejelujorCanonicalPedigreeChildLinks(snapshot);
    expect(
      links.any((l) => l.personId == 'bidol' && l.familyId == 'f_couple'),
      isTrue,
    );
    expect(
      links.where((l) => l.personId == 'bidol').length,
      lessThanOrEqualTo(2),
    );
  });

  test('canonical links yield sibling row in layout', () {
    final snapshot = _snapshot(
      persons: const [
        BejelujorPerson(
          id: 'jokol',
          treeId: 't',
          name: 'Jokol',
          sex: BejelujorSex.male,
          updatedAt: '',
        ),
        BejelujorPerson(
          id: 'badol',
          treeId: 't',
          name: 'Badol',
          sex: BejelujorSex.male,
          updatedAt: '',
        ),
        BejelujorPerson(
          id: 'bidol',
          treeId: 't',
          name: 'Bidol',
          sex: BejelujorSex.male,
          updatedAt: '',
        ),
      ],
      families: const [
        BejelujorFamily(
          id: 'f',
          treeId: 't',
          partner1Id: 'jokol',
          partner2Id: null,
          updatedAt: '',
        ),
      ],
      children: [
        const BejelujorFamilyChild(
          familyId: 'f',
          personId: 'badol',
          pedigree: BejelujorPedigree.birth,
          sortOrder: 0,
        ),
        const BejelujorFamilyChild(
          familyId: 'f',
          personId: 'bidol',
          pedigree: BejelujorPedigree.birth,
          sortOrder: 1,
        ),
      ],
    );

    final nodes = {
      for (final p in snapshot.persons)
        p.id: PedigreeNodeData(id: p.id, primaryLabel: p.name ?? p.id),
    };
    final graph = bejelujorPedigreeGraphData(snapshot, nodes);
    final layout = PedigreeLayoutEngine.build(
      graph: graph,
      focalPersonId: 'badol',
    );
    expect(layout, isNotNull);
    expect(layout!.nodeTopLeft['badol']!.dy, layout.nodeTopLeft['bidol']!.dy);
  });
}