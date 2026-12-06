import 'dart:io';
import 'dart:typed_data';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_pdf.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_descendant_book.dart';
import '../../domain/bejelujor_living.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_person_lifespan.dart';
import '../bejelujor_export_living_sheet.dart';
import 'bejelujor_add_relation_flow.dart';
import 'bejelujor_delete_person_flow.dart';
import 'bejelujor_kinship_flow.dart';
import 'bejelujor_merge_flow.dart';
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
              FTileGroup(
                children: [
                  FTile(
                    prefix: const Icon(FLucideIcons.pencil, size: 18),
                    title: Text(l10n.bejelujorPersonMenuEdit),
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
                          graph: graph,
                          allPersons: graph.persons,
                          primaryPhotoPath:
                              graph.primaryPhotoByPersonId[person.id],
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
                          personTitles: graph.personTitlesOf(person.id),
                          personClans: graph.personClansOf(person.id),
                          onChanged: onGraphChanged,
                        ),
                      );
                    },
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.userPlus, size: 18),
                    title: Text(l10n.bejelujorAddRelation),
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
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.gitBranch, size: 18),
                    title: Text(l10n.bejelujorKinshipAction),
                    onPress: () async {
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      await openBejelujorKinshipFlow(
                        context,
                        graph: graph,
                        from: person,
                      );
                    },
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.fileUser, size: 18),
                    title: Text(l10n.bejelujorPersonProfilePdfAction),
                    onPress: () async {
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      await _sharePersonProfile(
                        context,
                        ref,
                        treeId: treeId,
                        graph: graph,
                        person: person,
                      );
                    },
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.bookOpen, size: 18),
                    title: Text(l10n.bejelujorDescendantBookAction),
                    onPress: () async {
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      await _shareDescendantBook(
                        context,
                        graph: graph,
                        person: person,
                      );
                    },
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.chartPie, size: 18),
                    title: Text(l10n.bejelujorFanChartAction),
                    onPress: () {
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      context.push(
                        BejelujorRouter.fanPath(treeId, person.id),
                      );
                    },
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.merge, size: 18),
                    title: Text(l10n.bejelujorMergeAction),
                    onPress: () async {
                      Navigator.pop(sheetContext);
                      if (!context.mounted) return;
                      await showBejelujorMergeCandidatesSheet(
                        context,
                        ref,
                        treeId: treeId,
                        graph: graph,
                        focusPersonId: person.id,
                        onMerged: onGraphChanged,
                      );
                    },
                  ),
                  FTile(
                    prefix: Icon(
                      FLucideIcons.trash2,
                      size: 18,
                      color: theme.colors.destructive,
                    ),
                    title: Text(
                      l10n.bejelujorDeletePerson,
                      style: TextStyle(color: theme.colors.destructive),
                    ),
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
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _shareDescendantBook(
  BuildContext context, {
  required BejelujorGraphSnapshot graph,
  required BejelujorPerson person,
}) async {
  final l10n = AppLocalizations.of(context);
  final includeLiving = await showBejelujorExportLivingSheet(context: context);
  if (includeLiving == null || !context.mounted) return;
  try {
    final masked = maskBejelujorGraphForExport(
      graph,
      includeLiving: includeLiving,
    );
    if (masked.personById(person.id) == null) {
      showFToast(
        context: context,
        title: Text(l10n.bejelujorExportLivingEmpty),
      );
      return;
    }
    final name = person.displayLabel(l10n.bejelujorPersonUnknown);
    final md = BejelujorDescendantBook.toMarkdown(
      focusId: person.id,
      graph: masked,
      unknownLabel: l10n.bejelujorPersonUnknown,
    );
    final bytes = await BejelujorPdf.descendantBook(
      markdown: md,
      title: '${l10n.bejelujorDescendantBookAction}: $name',
    );
    final safe = name.replaceAll(RegExp(r'[^\w\-]+'), '_');
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'keturunan_$safe.pdf',
    );
  } catch (e) {
    if (!context.mounted) return;
    await showAppErrorSheet(
      context,
      message: l10n.bejelujorPdfShareFailed,
    );
  }
}

Future<void> _sharePersonProfile(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorGraphSnapshot graph,
  required BejelujorPerson person,
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    final unknown = l10n.bejelujorPersonUnknown;
    final name = person.displayLabel(unknown);
    final birth = graph.personEvent(person.id, BejelujorEventType.birth);
    final death = graph.personEvent(person.id, BejelujorEventType.death);
    final sexLabel = switch (person.sex) {
      BejelujorSex.male => l10n.bejelujorSexMale,
      BejelujorSex.female => l10n.bejelujorSexFemale,
      BejelujorSex.unknown => l10n.bejelujorSexUnknown,
    };
    final livingLabel = person.isLiving == false
        ? l10n.bejelujorPdfDeceased
        : l10n.bejelujorLivingStatus;

    final identity = <({String label, String value})>[
      (label: l10n.bejelujorPdfFieldSex, value: sexLabel),
      (label: l10n.bejelujorPdfFieldLiving, value: livingLabel),
      if (birth?.dateText?.trim().isNotEmpty == true)
        (
          label: l10n.bejelujorEventBirth,
          value: [
            birth!.dateText!.trim(),
            if (birth.place?.trim().isNotEmpty == true) birth.place!.trim(),
          ].join(' · '),
        ),
      if (death?.dateText?.trim().isNotEmpty == true)
        (
          label: l10n.bejelujorEventDeath,
          value: [
            death!.dateText!.trim(),
            if (death.place?.trim().isNotEmpty == true) death.place!.trim(),
          ].join(' · '),
        ),
    ];

    final spouses = <String>[];
    for (final s in graph.spousesOf(person.id)) {
      final spouseName = s.person.displayLabel(unknown);
      final marr = graph.marriageEventOf(person.id, s.person.id);
      final kindLabel = switch (s.marriageKind) {
        BejelujorMarriageKind.resmi => l10n.bejelujorMarriageKindResmi,
        BejelujorMarriageKind.adat => l10n.bejelujorMarriageKindAdat,
        BejelujorMarriageKind.siri => l10n.bejelujorMarriageKindSiri,
        BejelujorMarriageKind.kawinLari => l10n.bejelujorMarriageKindKawinLari,
        BejelujorMarriageKind.tidakTercatat =>
          l10n.bejelujorMarriageKindTidakTercatat,
        null => null,
      };
      final bits = <String>[
        l10n.bejelujorPdfMarriageWith(spouseName),
        if (marr?.dateText?.trim().isNotEmpty == true) marr!.dateText!.trim(),
        ?kindLabel,
        if (s.divorced) l10n.bejelujorDivorced,
      ];
      spouses.add(bits.join(' · '));
    }

    final eventRows = <({String label, String value})>[];
    for (final e in graph.lifeEventsOf(person.id)) {
      final label = switch (e.type) {
        BejelujorEventType.graduation => l10n.bejelujorEventGraduation,
        BejelujorEventType.occupation => l10n.bejelujorEventOccupation,
        BejelujorEventType.even =>
          (e.title?.trim().isNotEmpty ?? false)
              ? e.title!.trim()
              : l10n.bejelujorEventOther,
        BejelujorEventType.marriage => l10n.bejelujorEventMarriage,
        BejelujorEventType.birth => l10n.bejelujorEventBirth,
        BejelujorEventType.death => l10n.bejelujorEventDeath,
      };
      final value = [
        if (e.type != BejelujorEventType.even &&
            e.title?.trim().isNotEmpty == true)
          e.title!.trim(),
        if (e.structuredDate.formatWire().trim().isNotEmpty)
          e.structuredDate.formatWire().trim()
        else if (e.dateText?.trim().isNotEmpty == true)
          e.dateText!.trim(),
        if (e.place?.trim().isNotEmpty == true) e.place!.trim(),
      ].join(' · ');
      if (value.isEmpty && e.type != BejelujorEventType.even) continue;
      eventRows.add((
        label: label,
        value: value.isEmpty ? '-' : value,
      ));
    }

    String contactLabel(BejelujorContactKind kind) => switch (kind) {
      BejelujorContactKind.phone => l10n.bejelujorContactPhone,
      BejelujorContactKind.email => l10n.bejelujorContactEmail,
      BejelujorContactKind.whatsapp => l10n.bejelujorContactWhatsapp,
      BejelujorContactKind.instagram => l10n.bejelujorContactInstagram,
      BejelujorContactKind.facebook => l10n.bejelujorContactFacebook,
      BejelujorContactKind.tiktok => l10n.bejelujorContactTiktok,
      BejelujorContactKind.youtube => l10n.bejelujorContactYoutube,
      BejelujorContactKind.website => l10n.bejelujorContactWebsite,
      BejelujorContactKind.other => l10n.bejelujorContactOther,
    };

    final contacts = [
      for (final c in graph.contactsOf(person.id))
        (label: contactLabel(c.kind), value: c.value),
    ];

    final appellations = [
      for (final a in graph.appellationsOf(person.id))
        if (a.value.trim().isNotEmpty) a.value.trim(),
    ];

    final repo = await ref.read(bejelujorRepositoryProvider.future);
    final media = await repo.listPersonMedia(
      treeId: treeId,
      personId: person.id,
    );
    final gallery = <Uint8List>[];
    for (final m in media) {
      if (m.kind != BejelujorMediaKind.image) continue;
      final file = File(m.localPath);
      if (!await file.exists()) continue;
      gallery.add(await file.readAsBytes());
      if (gallery.length >= 8) break;
    }

    final bytes = await BejelujorPdf.personProfile(
      BejelujorPersonProfilePdfInput(
        documentTitle: '${l10n.bejelujorPersonProfilePdfAction}: $name',
        personName: name,
        identityRows: identity,
        parents: [
          for (final p in graph.parentsOf(person.id)) p.displayLabel(unknown),
        ],
        spouses: spouses,
        children: [
          for (final c in graph.childrenOf(person.id)) c.displayLabel(unknown),
        ],
        events: eventRows,
        contacts: contacts,
        appellations: appellations,
        galleryBytes: gallery,
        sectionIdentity: l10n.bejelujorPdfSectionIdentity,
        sectionParents: l10n.bejelujorPdfSectionParents,
        sectionSpouses: l10n.bejelujorPdfSectionSpouses,
        sectionChildren: l10n.bejelujorPdfSectionChildren,
        sectionEvents: l10n.bejelujorPdfSectionEvents,
        sectionContacts: l10n.bejelujorPdfSectionContacts,
        sectionAppellations: l10n.bejelujorPdfSectionAppellations,
        sectionGallery: l10n.bejelujorPdfSectionGallery,
        emptySection: l10n.bejelujorPdfEmptySection,
      ),
    );
    final safe = name.replaceAll(RegExp(r'[^\w\-]+'), '_');
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'profil_$safe.pdf',
    );
  } catch (e) {
    if (!context.mounted) return;
    await showAppErrorSheet(
      context,
      message: l10n.bejelujorPdfShareFailed,
    );
  }
}
