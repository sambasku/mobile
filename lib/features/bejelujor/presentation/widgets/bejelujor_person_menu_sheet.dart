import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_person_lifespan.dart';
import 'bejelujor_add_relation_flow.dart';
import 'bejelujor_delete_person_flow.dart';
import 'bejelujor_kinship_flow.dart';
import 'bejelujor_person_photo.dart';
import 'bejelujor_person_sheet.dart';

Future<void> showBejelujorPersonMenu(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorGraphSnapshot graph,
  required BejelujorPerson person,
  required VoidCallback onGraphChanged,
  String? focalPersonId,
  Future<void> Function(BejelujorPerson person)? onShiftFocal,
}) async {
  final l10n = AppLocalizations.of(context);
  final lifespan = bejelujorCanvasLifespanLine(
    l10n,
    person,
    graph.personEvent(person.id, BejelujorEventType.birth),
    graph.personEvent(person.id, BejelujorEventType.death),
  );

  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: BejelujorPersonPhoto(
                  size: 72,
                  localPath: graph.primaryPhotoByPersonId[person.id],
                  semanticsLabel: l10n.bejelujorPrimaryPhoto,
                  sex: person.sex,
                ),
              ),
              const Gap(8),
              Text(
                person.displayLabel(l10n.bejelujorPersonUnknown),
                textAlign: TextAlign.center,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (lifespan != null) ...[
                const Gap(4),
                Text(
                  lifespan,
                  textAlign: TextAlign.center,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
              const Gap(16),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () async {
                  Navigator.pop(sheetContext);
                  if (!context.mounted) return;
                  await showModalBottomSheet<void>(
                    context: context,
                    useRootNavigator: true,
                    isScrollControlled: true,
                    builder: (ctx) => BejelujorPersonSheet(
                      treeId: treeId,
                      person: person,
                      allPersons: graph.persons,
                      primaryPhotoPath: graph.primaryPhotoByPersonId[person.id],
                      birthEvent: graph.personEvent(
                        person.id,
                        BejelujorEventType.birth,
                      ),
                      deathEvent: graph.personEvent(
                        person.id,
                        BejelujorEventType.death,
                      ),
                      spouses: graph.spousesOf(person.id),
                      marriages: graph.marriagesOf(person.id),
                      contacts: graph.contactsOf(person.id),
                      appellations: graph.appellationsOf(person.id),
                      onChanged: onGraphChanged,
                    ),
                  );
                },
                child: Text(l10n.bejelujorPersonMenuEdit),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () async {
                  Navigator.pop(sheetContext);
                  if (!context.mounted) return;
                  await openBejelujorAddRelation(
                    context,
                    ref,
                    treeId: treeId,
                    from: person,
                    allPersons: graph.persons,
                    focalPersonId: focalPersonId,
                    onChanged: onGraphChanged,
                    onShiftFocal: onShiftFocal,
                  );
                },
                child: Text(l10n.bejelujorAddRelation),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () async {
                  Navigator.pop(sheetContext);
                  if (!context.mounted) return;
                  await openBejelujorKinshipFlow(
                    context,
                    graph: graph,
                    from: person,
                  );
                },
                child: Text(l10n.bejelujorKinshipAction),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.destructive,
                onPress: () async {
                  Navigator.pop(sheetContext);
                  if (!context.mounted) return;
                  final deleted = await confirmBejelujorDeletePerson(
                    context,
                    ref,
                    treeId: treeId,
                    graph: graph,
                    person: person,
                  );
                  if (deleted) onGraphChanged();
                },
                child: Text(l10n.bejelujorDeletePerson),
              ),
            ],
          ),
        ),
      );
    },
  );
}
