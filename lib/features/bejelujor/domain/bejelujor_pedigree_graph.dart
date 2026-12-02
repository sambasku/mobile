import 'package:pedigree_view/pedigree_view.dart';

import 'bejelujor_graph_rules.dart';
import 'bejelujor_models.dart';

/// Link anak untuk kanvas, sudah dikonsolidasi (satu anak = satu family utama).
List<PedigreeChildLinkData> bejelujorCanonicalPedigreeChildLinks(
  BejelujorGraphSnapshot snapshot,
) {
  final plan = bejelujorPlanChildLinks(snapshot.families, snapshot.children);
  return [
    for (final l in plan.keep)
      PedigreeChildLinkData(familyId: l.familyId, personId: l.personId),
  ];
}

/// Graph generik untuk [PedigreeInteractiveCanvas] dari snapshot Bejelujor.
PedigreeGraphData bejelujorPedigreeGraphData(
  BejelujorGraphSnapshot snapshot,
  Map<String, PedigreeNodeData> nodes,
) {
  return PedigreeGraphData(
    nodes: nodes,
    families: [
      for (final f in snapshot.families)
        PedigreeFamilyData(
          id: f.id,
          partner1Id: f.partner1Id,
          partner2Id: f.partner2Id,
          dissolved: f.divorced,
        ),
    ],
    childLinks: bejelujorCanonicalPedigreeChildLinks(snapshot),
  );
}
