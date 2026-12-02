import 'package:pedigree_view/pedigree_view.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_pedigree_graph_adapter.dart';

export 'package:pedigree_view/pedigree_view.dart'
    show
        PedigreeFocalView,
        PedigreeFocalVisibility,
        PedigreeLayout,
        PedigreeLayoutEngine,
        PedigreeSegment,
        kPedigreeAvatarBandHeight,
        kPedigreeNodeHeight,
        kPedigreeNodeWidth,
        pedigreeFitScale,
        pedigreeFocusOnFocal,
        pedigreeFocusOnPerson,
        pedigreeFocusViewport;

typedef BejelujorPedigreeLayout = PedigreeLayout;
typedef BejelujorPedigreeSegment = PedigreeSegment;
typedef BejelujorPedigreeFocalView = PedigreeFocalView;

/// Hasil layout + cabang tersembunyi untuk sudut pandang focal.
class BejelujorPedigreeDisplay {
  const BejelujorPedigreeDisplay({
    required this.fullGraph,
    required this.displayGraph,
    required this.focalView,
    required this.layout,
  });

  final PedigreeGraphData fullGraph;
  final PedigreeGraphData displayGraph;
  final PedigreeFocalView focalView;
  final BejelujorPedigreeLayout? layout;
}

const kBejelujorPedigreeNodeWidth = kPedigreeNodeWidth;
const kBejelujorPedigreeNodeHeight = kPedigreeNodeHeight;
const kBejelujorPedigreeAvatarBandHeight = kPedigreeAvatarBandHeight;

/// Facade layout: graph Bejelujor, engine di package [pedigree_view].
class BejelujorPedigreeLayoutEngine {
  BejelujorPedigreeLayoutEngine._();

  static const defaultCanvas = PedigreeLayoutEngine.defaultCanvas;

  static BejelujorPedigreeLayout? build({
    required BejelujorGraphSnapshot snapshot,
    required String focalPersonId,
    required AppLocalizations l10n,
  }) => buildDisplay(
    snapshot: snapshot,
    focalPersonId: focalPersonId,
    l10n: l10n,
  )?.layout;

  static BejelujorPedigreeDisplay? buildDisplay({
    required BejelujorGraphSnapshot snapshot,
    required String focalPersonId,
    required AppLocalizations l10n,
  }) {
    if (snapshot.persons.isEmpty) return null;
    if (snapshot.personById(focalPersonId) == null) return null;

    final fullGraph = bejelujorToPedigreeGraphData(snapshot, l10n);
    final focalView = PedigreeFocalVisibility.compute(
      graph: fullGraph,
      focalPersonId: focalPersonId,
    );
    final displayGraph = PedigreeFocalVisibility.subgraph(
      graph: fullGraph,
      visiblePersonIds: focalView.visiblePersonIds,
    );
    final layout = PedigreeLayoutEngine.build(
      graph: displayGraph,
      focalPersonId: focalPersonId,
    );
    return BejelujorPedigreeDisplay(
      fullGraph: fullGraph,
      displayGraph: displayGraph,
      focalView: focalView,
      layout: layout,
    );
  }
}
