import 'package:pedigree_view/pedigree_view.dart';

import '../../domain/bejelujor_pedigree_graph.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_person_lifespan.dart';
import '../../../../l10n/app_localizations.dart';

/// Konversi snapshot Bejelujor ke graph generik [PedigreeGraphData].
PedigreeGraphData bejelujorToPedigreeGraphData(
  BejelujorGraphSnapshot snapshot,
  AppLocalizations l10n,
) {
  final birthByPerson = <String, BejelujorEvent>{};
  final deathByPerson = <String, BejelujorEvent>{};
  for (final ev in snapshot.events) {
    final pid = ev.personId;
    if (pid == null) continue;
    if (ev.type == BejelujorEventType.birth) {
      birthByPerson.putIfAbsent(pid, () => ev);
    } else if (ev.type == BejelujorEventType.death) {
      deathByPerson.putIfAbsent(pid, () => ev);
    }
  }

  final nodes = <String, PedigreeNodeData>{};
  for (final person in snapshot.persons) {
    final lifespan = bejelujorCanvasLifespanLine(
      l10n,
      person,
      birthByPerson[person.id],
      deathByPerson[person.id],
    );
    nodes[person.id] = PedigreeNodeData(
      id: person.id,
      primaryLabel: person.displayLabel(l10n.bejelujorPersonUnknown),
      secondaryLabel: lifespan,
      sortKey: (person.name ?? person.id).trim().toLowerCase(),
    );
  }

  return bejelujorPedigreeGraphData(snapshot, nodes);
}

/// Re-export untuk test.
List<PedigreeChildLinkData> bejelujorPedigreeChildLinksForLayout(
  BejelujorGraphSnapshot snapshot,
) => bejelujorCanonicalPedigreeChildLinks(snapshot);
