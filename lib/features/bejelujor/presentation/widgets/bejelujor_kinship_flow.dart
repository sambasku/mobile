import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_relationship.dart';

String bejelujorKinshipLabel(
  AppLocalizations l10n, {
  required BejelujorKinship kinship,
  required String nameA,
  required String nameB,
}) {
  switch (kinship.kind) {
    case BejelujorKinshipKind.self:
      return l10n.bejelujorKinshipSelf;
    case BejelujorKinshipKind.ancestor:
      return l10n.bejelujorKinshipAncestor(nameA, nameB, kinship.upFromB);
    case BejelujorKinshipKind.descendant:
      return l10n.bejelujorKinshipDescendant(nameA, nameB, kinship.upFromA);
    case BejelujorKinshipKind.sibling:
      return l10n.bejelujorKinshipSibling;
    case BejelujorKinshipKind.halfSibling:
      return l10n.bejelujorKinshipHalfSibling;
    case BejelujorKinshipKind.cousin:
      final hint = kinship.cousinDegree == 1
          ? l10n.bejelujorKinshipCousinMisanHint
          : kinship.cousinDegree == 2
          ? l10n.bejelujorKinshipCousinMindoanHint
          : '';
      final removed = kinship.removed == 0
          ? ''
          : l10n.bejelujorKinshipCousinRemoved(kinship.removed);
      return l10n.bejelujorKinshipCousin(
        kinship.cousinDegree,
        '$hint$removed',
      );
    case BejelujorKinshipKind.unrelated:
      return l10n.bejelujorKinshipUnrelated;
  }
}

/// Pilih orang kedua, lalu tampilkan hasil hubungan.
Future<void> openBejelujorKinshipFlow(
  BuildContext context, {
  required BejelujorGraphSnapshot graph,
  required BejelujorPerson from,
}) async {
  final l10n = AppLocalizations.of(context);
  final unknown = l10n.bejelujorPersonUnknown;
  final others = [
    for (final p in graph.persons)
      if (p.id != from.id) p,
  ]..sort(
    (a, b) => a
        .displayLabel(unknown)
        .toLowerCase()
        .compareTo(b.displayLabel(unknown).toLowerCase()),
  );

  final other = await showModalBottomSheet<BejelujorPerson>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bejelujorKinshipPickTitle,
                style: sheetContext.theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.5,
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: others.length,
                  itemBuilder: (context, i) {
                    final person = others[i];
                    return FTile(
                      title: Text(person.displayLabel(unknown)),
                      onPress: () => Navigator.pop(sheetContext, person),
                    );
                  },
                ),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.pop(sheetContext),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (!context.mounted || other == null) return;

  final kinship = bejelujorKinship(
    personA: from.id,
    personB: other.id,
    families: graph.families,
    children: graph.children,
  );
  final label = bejelujorKinshipLabel(
    l10n,
    kinship: kinship,
    nameA: from.displayLabel(unknown),
    nameB: other.displayLabel(unknown),
  );

  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) {
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.bejelujorKinshipResultTitle),
                    subtitle: Text(
                      '${from.displayLabel(unknown)} · ${other.displayLabel(unknown)}',
                    ),
                  ),
                  FTile(title: Text(label)),
                ],
              ),
              const Gap(8),
              FButton(
                onPress: () => Navigator.pop(sheetContext),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        ),
      );
    },
  );
}
