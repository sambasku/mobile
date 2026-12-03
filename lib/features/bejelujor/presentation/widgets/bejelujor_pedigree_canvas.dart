import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pedigree_view/pedigree_view.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_pedigree_layout.dart';
import '../pedigree/bejelujor_pedigree_graph_adapter.dart';
import '../pedigree/bejelujor_pedigree_layout_facade.dart';
import '../pedigree/bejelujor_pedigree_theme.dart';
import 'bejelujor_pedigree_node_card.dart';

/// Facade: kanvas silsilah Bejelujor di atas [PedigreeInteractiveCanvas].
class BejelujorPedigreeCanvas extends StatelessWidget {
  const BejelujorPedigreeCanvas({
    super.key,
    required this.snapshot,
    this.display,
    this.layout,
    this.personById,
    required this.transform,
    required this.selectionListenable,
    required this.onTogglePersonSelected,
    this.onClearSelection,
    required this.onPersonAddRelation,
    required this.onPersonEdit,
    required this.onPersonDelete,
    required this.onPersonSetFocal,
  });

  final BejelujorGraphSnapshot snapshot;
  final BejelujorPedigreeDisplay? display;
  final BejelujorPedigreeLayout? layout;
  final Map<String, BejelujorPerson>? personById;
  final TransformationController transform;
  final ValueListenable<String?> selectionListenable;
  final void Function(String personId) onTogglePersonSelected;
  final VoidCallback? onClearSelection;
  final void Function(BejelujorPerson person) onPersonAddRelation;
  final void Function(BejelujorPerson person) onPersonEdit;
  final void Function(BejelujorPerson person) onPersonDelete;
  final void Function(BejelujorPerson person) onPersonSetFocal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pedigreeTheme = bejelujorPedigreeViewTheme(context);

    if (snapshot.persons.isEmpty) {
      return Center(child: Text(l10n.bejelujorEmptyTrees));
    }

    final focalId = snapshot.tree.focalPersonId ?? snapshot.persons.first.id;

    final resolvedDisplay =
        display ??
        (layout != null
            ? null
            : BejelujorPedigreeLayoutEngine.buildDisplay(
                snapshot: snapshot,
                focalPersonId: focalId,
                l10n: l10n,
              ));

    final resolvedLayout = layout ?? resolvedDisplay?.layout;
    final graph =
        resolvedDisplay?.displayGraph ??
        bejelujorToPedigreeGraphData(snapshot, l10n);
    final collapsedBranches =
        resolvedDisplay?.focalView.collapsedBranchesByPersonId ?? const {};
    final personsMap =
        personById ?? {for (final p in snapshot.persons) p.id: p};

    return PedigreeInteractiveCanvas(
      graph: graph,
      focalPersonId: focalId,
      theme: pedigreeTheme,
      layout: resolvedLayout,
      transform: transform,
      selectionListenable: selectionListenable,
      onTogglePersonSelected: onTogglePersonSelected,
      onClearSelection: onClearSelection,
      collapsedBranchesByPersonId: collapsedBranches,
      hiddenDescendantsByPersonId:
          resolvedDisplay?.focalView.hiddenDescendantsByPersonId ?? const {},
      onCollapsedBranchPress: (pivotPersonId) {
        final person = personsMap[pivotPersonId];
        if (person != null) onPersonSetFocal(person);
      },
      emptyWidget: Center(child: Text(l10n.bejelujorEmptyTrees)),
      preparingWidget: _PedigreePlaceholder(l10n: l10n),
      nodeBuilder: (context, node) {
        final person = personsMap[node.personId];
        if (person == null) return const SizedBox.shrink();
        return BejelujorPedigreeNodeCard(
          node: node,
          person: person,
          l10n: l10n,
          snapshot: snapshot,
          pedigreeTheme: pedigreeTheme,
          onEdit: () => onPersonEdit(person),
          onAddRelation: () => onPersonAddRelation(person),
          onKinSpouseSetFocal: onPersonSetFocal,
          collapsedParentsLabel: node.collapsedParentCount == null
              ? null
              : l10n.bejelujorPedigreeCollapsedParents(
                  node.collapsedParentCount!,
                ),
        );
      },
    );
  }
}

class _PedigreePlaceholder extends StatelessWidget {
  const _PedigreePlaceholder({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              FLucideIcons.usersRound,
              size: 40,
              color: theme.colors.mutedForeground,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.bejelujorPedigreeCanvasPreparing,
              textAlign: TextAlign.center,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
