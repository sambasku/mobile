import 'dart:async';
import 'dart:io';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../../shared/utils/image_sheet_drawer.dart';
import '../../../../shared/widgets/image_crop_page.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_repository.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_storage_mode.dart';
import '../../domain/bejelujor_person_timeline.dart';
import 'bejelujor_child_couple_sheet.dart';
import 'bejelujor_event_date_field.dart';
import 'bejelujor_history_sheet.dart';
import 'bejelujor_person_list_compact.dart';
import 'bejelujor_person_photo.dart';
import 'bejelujor_person_tile.dart';
import 'bejelujor_person_timeline_section.dart';
import 'bejelujor_place_field.dart';
import 'bejelujor_select_chips.dart';

class BejelujorPersonSheet extends HookConsumerWidget {
  const BejelujorPersonSheet({
    super.key,
    required this.treeId,
    required this.person,
    required this.graph,
    required this.allPersons,
    this.primaryPhotoPath,
    this.birthEvent,
    this.deathEvent,
    required this.spouses,
    this.marriages = const {},
    this.contacts = const [],
    this.appellations = const [],
    this.personTitles = const [],
    this.personClans = const [],
    required this.onChanged,
    this.scrollController,
  });

  final String treeId;
  final BejelujorPerson person;
  final BejelujorGraphSnapshot graph;
  final List<BejelujorPerson> allPersons;
  final String? primaryPhotoPath;
  final BejelujorEvent? birthEvent;
  final BejelujorEvent? deathEvent;

  /// Pasangan orang ini: status cerai + cara kawin family-nya.
  final List<
    ({
      BejelujorPerson person,
      bool divorced,
      BejelujorMarriageKind? marriageKind,
    })
  >
  spouses;

  /// Event nikah per pasangan. Kunci = id pasangan.
  final Map<String, BejelujorEvent> marriages;

  /// Kontak yang sudah tersimpan. Diedit sebagai teks, bukan buku telepon.
  final List<BejelujorContact> contacts;

  /// Petuturan panggilan kekerabatan (free text, detail-only).
  final List<BejelujorAppellation> appellations;

  /// Gelar adat (Phase 6C). Multi-baris; tanpa chip kartu.
  final List<BejelujorPersonTitle> personTitles;

  /// Link marga orang ini (Phase 6D). Katalog dari [graph.clans].
  final List<BejelujorPersonClan> personClans;
  final VoidCallback onChanged;

  /// Dari [DraggableScrollableSheet] supaya swipe-turun di seluruh isi menutup sheet.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = useTextEditingController(
      text: person.structuredName.formatDisplay(unknown: ''),
    );
    final givenCtrl = useTextEditingController(text: person.given ?? '');
    final surnameCtrl = useTextEditingController(text: person.surname ?? '');
    final prefixCtrl = useTextEditingController(text: person.prefix ?? '');
    final suffixCtrl = useTextEditingController(text: person.suffix ?? '');
    final nicknameCtrl = useTextEditingController(text: person.nickname ?? '');
    final namePartsOpen = useState(person.structuredName.hasStructuredParts);
    final birthDateRead = useRef<BejelujorEventDate Function()>(
      () => birthEvent?.structuredDate ?? const BejelujorEventDate(),
    );
    final birthPlace = useState(
      BejelujorPlaceValue(
        text: birthEvent?.place ?? '',
        placeId: birthEvent?.placeId,
      ),
    );
    final deathDateRead = useRef<BejelujorEventDate Function()>(
      () => deathEvent?.structuredDate ?? const BejelujorEventDate(),
    );
    final deathPlace = useState(
      BejelujorPlaceValue(
        text: deathEvent?.place ?? '',
        placeId: deathEvent?.placeId,
      ),
    );
    final busy = useState(false);
    final photoPath = useState<String?>(primaryPhotoPath);
    final living = useState(_startsLiving(person, deathEvent));
    final sex = useState(person.sex);
    final divorced = useState<Map<String, bool>>({
      for (final s in spouses) s.person.id: s.divorced,
    });
    final marriageKinds = useState<Map<String, BejelujorMarriageKind?>>({
      for (final s in spouses) s.person.id: s.marriageKind,
    });
    final readContacts =
        useRef<List<({BejelujorContactKind kind, String value})> Function()?>(
          null,
        );
    final readAppellations = useRef<List<String> Function()?>(null);
    final readPersonTitles =
        useRef<
          List<
            ({
              String? id,
              String title,
              String? grantedBy,
              String? note,
              String? dateText,
              String? dateKind,
              String? dateFrom,
              String? dateTo,
            })
          >
          Function()?
        >(null);
    final readPersonClans =
        useRef<
          List<
            ({
              String? id,
              String clanId,
              BejelujorClanAcquiredKind acquiredKind,
            })
          >
          Function()?
        >(null);
    final readLifeEvents =
        useRef<
          List<
            ({
              String? id,
              BejelujorEventType type,
              String? title,
              String? dateText,
              String? dateKind,
              String? dateFrom,
              String? dateTo,
              String? place,
              String? placeId,
            })
          >
          Function()?
        >(null);

    final album = useState<List<BejelujorMedia>>(const []);
    final marriageReaders = useRef(
      <
        String,
        ({
          BejelujorEventDate Function() date,
          BejelujorPlaceValue Function() place,
        })
      >{},
    );
    final showMore = useState(false);

    Future<void> reloadAlbum() async {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      final items = await repo.listPersonMedia(
        treeId: treeId,
        personId: person.id,
      );
      if (!context.mounted) return;
      album.value = items;
      String? primary;
      for (final media in items) {
        if (media.isPrimary) primary = media.localPath;
      }
      photoPath.value = primary;
    }

    useEffect(() {
      reloadAlbum();
      return null;
    }, const []);

    /// Jalankan perubahan foto, lalu segarkan album dan kanvas.
    Future<void> runPhotoAction(
      Future<void> Function(BejelujorRepository repo) action,
    ) async {
      busy.value = true;
      try {
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        await action(repo);
        await reloadAlbum();
        onChanged();
      } catch (e) {
        if (context.mounted) {
          await showAppErrorSheet(context, message: e.toString());
        }
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    void pickPhoto({required bool setPrimary}) {
      showImageSheetDrawer(
        context,
        galleryPicker: true,
        cameraPicker: true,
        filePicker: false,
        mediaExplorerPicker: false,
        lockedAspectRatio: kCropAspectRatioSquare,
        onPicked: (file) async {
          if (!context.mounted) return;
          await runPhotoAction((repo) async {
            final mediaId = await repo.addPersonPhoto(
              treeId: treeId,
              personId: person.id,
              source: file,
              setPrimary: setPrimary,
            );
            final tree = await repo.getTree(treeId);
            if (tree?.storageMode != BejelujorStorageMode.online) return;
            final media = await repo.getMedia(treeId: treeId, mediaId: mediaId);
            if (media == null) return;
            await repo.markMediaUploading(treeId: treeId, mediaId: mediaId);
            try {
              final api = ref.read(bejelujorMediaUploadApiProvider);
              final uploaded = await api.upload(
                treeId: treeId,
                mediaId: mediaId,
                file: File(media.localPath),
              );
              await repo.markMediaUploaded(
                treeId: treeId,
                mediaId: mediaId,
                publicId: uploaded.publicId,
                width: uploaded.width,
                height: uploaded.height,
                sizeBytes: uploaded.bytes,
              );
            } catch (_) {
              await repo.markMediaUploadFailed(
                treeId: treeId,
                mediaId: mediaId,
              );
            }
          });
        },
      );
    }

    Future<bool?> confirmDeletePhoto() {
      return showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        builder: (sheetContext) {
          final bottom = MediaQuery.paddingOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FTileGroup(
                  children: [
                    FTile(
                      title: Text(l10n.bejelujorAlbumDeleteTitle),
                      subtitle: Text(l10n.bejelujorAlbumDeleteBody),
                    ),
                  ],
                ),
                const Gap(8),
                FButton(
                  variant: FButtonVariant.destructive,
                  onPress: () => Navigator.pop(sheetContext, true),
                  child: Text(l10n.bejelujorAlbumDeleteConfirm),
                ),
                const Gap(8),
                FButton(
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.pop(sheetContext, false),
                  child: Text(l10n.bejelujorCancel),
                ),
              ],
            ),
          );
        },
      );
    }

    Future<void> deleteOpenPhoto() async {
      BejelujorMedia? current;
      for (final media in album.value) {
        if (media.localPath == photoPath.value) {
          current = media;
          if (media.isPrimary) break;
        }
      }
      if (current == null) {
        for (final media in album.value) {
          if (media.isPrimary) {
            current = media;
            break;
          }
        }
      }
      if (current == null || !context.mounted) return;
      final mediaId = current.id;
      final confirmed = await confirmDeletePhoto();
      if (!context.mounted || confirmed != true) return;
      await runPhotoAction((repo) async {
        await repo.deletePersonPhoto(
          treeId: treeId,
          personId: person.id,
          mediaId: mediaId,
        );
      });
    }

    Future<void> editMediaMeta(BejelujorMedia media) async {
      final captionCtrl = TextEditingController(text: media.caption ?? '');
      final sourceCtrl = TextEditingController(text: media.source ?? '');
      final placeCtrl = TextEditingController(text: media.placeText ?? '');
      BejelujorEventDate Function() readTaken = () => media.takenDate;
      final saved = await showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          final bottom = MediaQuery.paddingOf(sheetContext).bottom;
          final keyboard = MediaQuery.viewInsetsOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom + keyboard),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.bejelujorMediaMetaTitle,
                    style: context.theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(12),
                  FTextField(
                    control: FTextFieldControl.managed(
                      controller: captionCtrl,
                      onChange: (_) {},
                    ),
                    label: Text(l10n.bejelujorMediaCaptionLabel),
                    hint: l10n.bejelujorMediaCaptionHint,
                  ),
                  const Gap(8),
                  FTextField(
                    control: FTextFieldControl.managed(
                      controller: sourceCtrl,
                      onChange: (_) {},
                    ),
                    label: Text(l10n.bejelujorMediaSourceLabel),
                    hint: l10n.bejelujorMediaSourceHint,
                  ),
                  const Gap(8),
                  FTextField(
                    control: FTextFieldControl.managed(
                      controller: placeCtrl,
                      onChange: (_) {},
                    ),
                    label: Text(l10n.bejelujorMediaPlaceLabel),
                    hint: l10n.bejelujorMediaPlaceHint,
                  ),
                  const Gap(8),
                  BejelujorEventDateField(
                    initial: media.takenDate,
                    enabled: true,
                    hint: l10n.bejelujorMediaTakenHint,
                    bind: (read) => readTaken = read,
                  ),
                  const Gap(12),
                  FButton(
                    onPress: () => Navigator.pop(sheetContext, true),
                    child: Text(l10n.bejelujorMediaMetaSave),
                  ),
                  const Gap(8),
                  FButton(
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.pop(sheetContext, false),
                    child: Text(l10n.bejelujorCancel),
                  ),
                ],
              ),
            ),
          );
        },
      );
      final caption = captionCtrl.text;
      final source = sourceCtrl.text;
      final place = placeCtrl.text;
      final taken = readTaken();
      captionCtrl.dispose();
      sourceCtrl.dispose();
      placeCtrl.dispose();
      if (!context.mounted || saved != true) return;
      await runPhotoAction((repo) async {
        await repo.updateMediaMeta(
          treeId: treeId,
          mediaId: media.id,
          caption: caption,
          source: source,
          placeText: place,
          takenAt: taken.from ?? taken.primaryIso(),
          takenKind: taken.kind,
        );
      });
    }

    Future<void> editMediaTags(BejelujorMedia media) async {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      final existing = await repo.listMediaTags(
        treeId: treeId,
        mediaId: media.id,
      );
      if (!context.mounted) return;
      final selected = {for (final t in existing) t.personId};
      final saved = await showModalBottomSheet<Set<String>>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          return _MediaTagPickerSheet(
            title: l10n.bejelujorMediaTagsTitle,
            saveLabel: l10n.bejelujorMediaTagsSave,
            cancelLabel: l10n.bejelujorCancel,
            graph: graph,
            persons: allPersons,
            initialSelected: selected,
          );
        },
      );
      if (!context.mounted || saved == null) return;
      await runPhotoAction((r) async {
        await r.replaceMediaTags(
          treeId: treeId,
          mediaId: media.id,
          personIds: saved.toList(),
        );
      });
    }

    Future<void> openAlbumPhotoActions(BejelujorMedia media) async {
      final action = await showModalBottomSheet<_AlbumPhotoAction>(
        context: context,
        useRootNavigator: true,
        builder: (sheetContext) {
          final bottom = MediaQuery.paddingOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
            child: FTileGroup(
              children: [
                if (!media.isPrimary)
                  FTile(
                    title: Text(l10n.bejelujorAlbumSetPrimary),
                    onPress: () => Navigator.pop(
                      sheetContext,
                      _AlbumPhotoAction.setPrimary,
                    ),
                  ),
                FTile(
                  title: Text(l10n.bejelujorMediaMetaAction),
                  onPress: () => Navigator.pop(
                    sheetContext,
                    _AlbumPhotoAction.editMeta,
                  ),
                ),
                FTile(
                  title: Text(l10n.bejelujorMediaTagsAction),
                  onPress: () => Navigator.pop(
                    sheetContext,
                    _AlbumPhotoAction.editTags,
                  ),
                ),
                FTile(
                  title: Text(l10n.bejelujorAlbumDelete),
                  onPress: () =>
                      Navigator.pop(sheetContext, _AlbumPhotoAction.delete),
                ),
              ],
            ),
          );
        },
      );
      if (!context.mounted || action == null) return;
      switch (action) {
        case _AlbumPhotoAction.setPrimary:
          await runPhotoAction((repo) async {
            await repo.setPersonPhotoPrimary(
              treeId: treeId,
              personId: person.id,
              mediaId: media.id,
            );
          });
        case _AlbumPhotoAction.editMeta:
          await editMediaMeta(media);
        case _AlbumPhotoAction.editTags:
          await editMediaTags(media);
        case _AlbumPhotoAction.delete:
          final confirmed = await confirmDeletePhoto();
          if (!context.mounted || confirmed != true) return;
          await runPhotoAction((repo) async {
            await repo.deletePersonPhoto(
              treeId: treeId,
              personId: person.id,
              mediaId: media.id,
            );
          });
      }
    }

    Future<void> save() async {
      busy.value = true;
      try {
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        final next = person.copyWithUpdated(
          DateTime.now().toUtc().toIso8601String(),
        );
        final given = _trimOrNull(givenCtrl.text);
        final surname = _trimOrNull(surnameCtrl.text);
        final prefix = _trimOrNull(prefixCtrl.text);
        final suffix = _trimOrNull(suffixCtrl.text);
        final nickname = _trimOrNull(nicknameCtrl.text);
        final structured = BejelujorPersonName(
          given: given,
          surname: surname,
          prefix: prefix,
          suffix: suffix,
          nickname: nickname,
          displayFallback: _trimOrNull(nameCtrl.text),
        );
        final displayName = structured.hasStructuredParts
            ? structured.formatDisplay(unknown: '')
            : _trimOrNull(nameCtrl.text);
        await repo.upsertPerson(
          BejelujorPerson(
            id: next.id,
            treeId: next.treeId,
            name: displayName?.isEmpty ?? true ? null : displayName,
            given: given,
            surname: surname,
            prefix: prefix,
            suffix: suffix,
            nickname: nickname,
            sex: sex.value,
            isLiving: living.value,
            notes: next.notes,
            linkedUserId: next.linkedUserId,
            layoutDx: next.layoutDx,
            layoutDy: next.layoutDy,
            updatedAt: next.updatedAt,
          ),
        );
        final birth = birthDateRead.value();
        await repo.upsertPersonEvent(
          treeId: treeId,
          personId: person.id,
          type: BejelujorEventType.birth,
          dateText: birth.dateText,
          dateKind: birth.kind?.wire,
          dateFrom: birth.from,
          dateTo: birth.to,
          place: birthPlace.value.text,
          placeId: birthPlace.value.placeId,
        );
        final death = living.value
            ? const BejelujorEventDate()
            : deathDateRead.value();
        await repo.upsertPersonEvent(
          treeId: treeId,
          personId: person.id,
          type: BejelujorEventType.death,
          dateText: living.value ? '' : death.dateText,
          dateKind: living.value ? null : death.kind?.wire,
          dateFrom: living.value ? null : death.from,
          dateTo: living.value ? null : death.to,
          place: living.value ? '' : deathPlace.value.text,
          placeId: living.value ? null : deathPlace.value.placeId,
        );
        for (final s in spouses) {
          final next = divorced.value[s.person.id] ?? s.divorced;
          if (next == s.divorced) continue;
          await repo.setCoupleDivorced(
            treeId: treeId,
            personA: person.id,
            personB: s.person.id,
            divorced: next,
          );
        }
        for (final s in spouses) {
          final nextKind = marriageKinds.value[s.person.id];
          if (nextKind == s.marriageKind) continue;
          await repo.setCoupleMarriageKind(
            treeId: treeId,
            personA: person.id,
            personB: s.person.id,
            kind: nextKind,
          );
        }
        for (final s in spouses) {
          final reader = marriageReaders.value[s.person.id];
          if (reader == null) continue;
          final marr = reader.date();
          final marrPlace = reader.place();
          await repo.setCoupleMarriage(
            treeId: treeId,
            personA: person.id,
            personB: s.person.id,
            dateText: marr.dateText,
            dateKind: marr.kind?.wire,
            dateFrom: marr.from,
            dateTo: marr.to,
            place: marrPlace.text,
            placeId: marrPlace.placeId,
          );
        }
        await repo.replacePersonContacts(
          treeId: treeId,
          personId: person.id,
          contacts: readContacts.value?.call() ?? const [],
        );
        await repo.replacePersonAppellations(
          treeId: treeId,
          personId: person.id,
          values: readAppellations.value?.call() ?? const [],
        );
        await repo.replacePersonTitles(
          treeId: treeId,
          personId: person.id,
          titles: readPersonTitles.value?.call() ?? const [],
        );
        await repo.replacePersonClans(
          treeId: treeId,
          personId: person.id,
          links: readPersonClans.value?.call() ?? const [],
        );
        final lifeItems = readLifeEvents.value?.call() ?? const [];
        for (final item in lifeItems) {
          if (item.type == BejelujorEventType.even &&
              (item.title == null || item.title!.trim().isEmpty)) {
            if (!context.mounted) return;
            await showAppErrorSheet(
              context,
              message: l10n.bejelujorLifeEventTitleRequired,
            );
            return;
          }
        }
        await repo.replacePersonLifeEvents(
          treeId: treeId,
          personId: person.id,
          items: lifeItems,
        );
        onChanged();
        if (context.mounted) Navigator.pop(context);
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        children: [
          const SizedBox(height: 8),
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.theme.colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
              child: const SizedBox(width: 36, height: 4),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (notice) {
                    final more =
                        notice.metrics.maxScrollExtent > 8 &&
                        notice.metrics.pixels <
                            notice.metrics.maxScrollExtent - 8;
                    if (showMore.value != more) showMore.value = more;
                    return false;
                  },
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Semantics(
                              button: true,
                              label: l10n.bejelujorChangePrimaryPhoto,
                              child: GestureDetector(
                                onTap: busy.value
                                    ? null
                                    : () => pickPhoto(setPrimary: true),
                                child: SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      BejelujorPersonPhoto(
                                        size: 120,
                                        localPath: photoPath.value,
                                        sex: sex.value,
                                      ),
                                      Positioned(
                                        top: 4,
                                        left: 4,
                                        child: photoPath.value == null
                                            ? const SizedBox.shrink()
                                            : Semantics(
                                                button: true,
                                                label:
                                                    l10n.bejelujorAlbumDelete,
                                                child: GestureDetector(
                                                  onTap: busy.value
                                                      ? null
                                                      : deleteOpenPhoto,
                                                  child: DecoratedBox(
                                                    decoration: BoxDecoration(
                                                      color: context
                                                          .theme
                                                          .colors
                                                          .background,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                            3,
                                                          ),
                                                      child: Icon(
                                                        FLucideIcons.trash2,
                                                        size: 12,
                                                        color: context
                                                            .theme
                                                            .colors
                                                            .destructive,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: IgnorePointer(
                                          child: Opacity(
                                            opacity: 0.45,
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: context
                                                    .theme
                                                    .colors
                                                    .background,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  3,
                                                ),
                                                child: Icon(
                                                  FLucideIcons.pencil,
                                                  size: 12,
                                                  color: context
                                                      .theme
                                                      .colors
                                                      .foreground,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const Gap(8),
                          Text(
                            l10n.bejelujorAlbumSection,
                            style: context.theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Gap(4),
                          SizedBox(
                            height: 56,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final media in album.value)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: GestureDetector(
                                      onTap: busy.value
                                          ? null
                                          : () => openAlbumPhotoActions(media),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: media.isPrimary
                                              ? Border.all(
                                                  color: context
                                                      .theme
                                                      .colors
                                                      .primary,
                                                  width: 2,
                                                )
                                              : null,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(2),
                                          child: BejelujorPersonPhoto(
                                            size: 48,
                                            localPath: media.localPath,
                                            sex: sex.value,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                Semantics(
                                  button: true,
                                  label: l10n.bejelujorAlbumAdd,
                                  child: GestureDetector(
                                    onTap: busy.value
                                        ? null
                                        : () => pickPhoto(setPrimary: false),
                                    child: SizedBox(
                                      width: 52,
                                      height: 52,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          border: Border.all(
                                            color: context.theme.colors.border,
                                          ),
                                        ),
                                        child: Icon(
                                          FLucideIcons.plus,
                                          size: 20,
                                          color: context.theme.colors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Gap(12),
                          BejelujorPersonTimelineSection(
                            items: bejelujorPersonTimeline(
                              personId: person.id,
                              graph: graph,
                              media: album.value,
                            ),
                            personLabelOf: (id) {
                              for (final p in allPersons) {
                                if (p.id == id) {
                                  return p.displayLabel(
                                    l10n.bejelujorPersonUnknown,
                                  );
                                }
                              }
                              return l10n.bejelujorPersonUnknown;
                            },
                          ),
                          const Gap(8),
                          FTextField(
                            control: FTextFieldControl.managed(
                              controller: nameCtrl,
                              onChange: (_) {},
                            ),
                            hint: l10n.bejelujorPersonNameHint,
                          ),
                          const Gap(4),
                          GestureDetector(
                            onTap: busy.value
                                ? null
                                : () =>
                                      namePartsOpen.value = !namePartsOpen.value,
                            child: Text(
                              namePartsOpen.value
                                  ? l10n.bejelujorPersonNamePartsHide
                                  : l10n.bejelujorPersonNamePartsShow,
                              style: context.theme.typography.body.xs.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (namePartsOpen.value) ...[
                            const Gap(8),
                            FTextField(
                              control: FTextFieldControl.managed(
                                controller: prefixCtrl,
                                onChange: (_) {},
                              ),
                              hint: l10n.bejelujorPersonPrefixHint,
                            ),
                            const Gap(8),
                            FTextField(
                              control: FTextFieldControl.managed(
                                controller: givenCtrl,
                                onChange: (_) {},
                              ),
                              hint: l10n.bejelujorPersonGivenHint,
                            ),
                            const Gap(8),
                            FTextField(
                              control: FTextFieldControl.managed(
                                controller: surnameCtrl,
                                onChange: (_) {},
                              ),
                              hint: l10n.bejelujorPersonSurnameHint,
                            ),
                            const Gap(8),
                            FTextField(
                              control: FTextFieldControl.managed(
                                controller: suffixCtrl,
                                onChange: (_) {},
                              ),
                              hint: l10n.bejelujorPersonSuffixHint,
                            ),
                            const Gap(8),
                            FTextField(
                              control: FTextFieldControl.managed(
                                controller: nicknameCtrl,
                                onChange: (_) {},
                              ),
                              hint: l10n.bejelujorPersonNicknameHint,
                            ),
                          ],
                          const Gap(8),
                          Text(
                            l10n.bejelujorSexLabel,
                            style: context.theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Gap(4),
                          BejelujorSelectChips<BejelujorSex>(
                            options: BejelujorSex.values,
                            selected: sex.value,
                            enabled: !busy.value,
                            labelOf: (option) => _sexLabel(l10n, option),
                            onChanged: (option) => sex.value = option,
                          ),
                          const Gap(8),
                          Text(
                            l10n.bejelujorEventBirth,
                            style: context.theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Gap(4),
                          BejelujorEventDateField(
                            initial:
                                birthEvent?.structuredDate ??
                                const BejelujorEventDate(),
                            enabled: !busy.value,
                            hint: l10n.bejelujorEventDateHint,
                            showTodayAge: living.value,
                            bind: (read) => birthDateRead.value = read,
                          ),
                          const Gap(4),
                          BejelujorPlaceField(
                            treeId: treeId,
                            initial: birthPlace.value,
                            enabled: !busy.value,
                            hint: l10n.bejelujorEventPlaceHint,
                            onChanged: (v) => birthPlace.value = v,
                          ),
                          const Gap(8),
                          Row(
                            children: [
                              FCheckbox(
                                value: living.value,
                                enabled: !busy.value,
                                onChange: (value) => living.value = value,
                              ),
                              const Gap(8),
                              Expanded(
                                child: GestureDetector(
                                  onTap: busy.value
                                      ? null
                                      : () => living.value = !living.value,
                                  child: Text(
                                    l10n.bejelujorLivingStatus,
                                    style: context.theme.typography.body.sm
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!living.value) ...[
                            const Gap(4),
                            Text(
                              l10n.bejelujorEventDeath,
                              style: context.theme.typography.body.sm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(4),
                            BejelujorEventDateField(
                              initial:
                                  deathEvent?.structuredDate ??
                                  const BejelujorEventDate(),
                              enabled: !busy.value,
                              hint: l10n.bejelujorEventDateHint,
                              bind: (read) => deathDateRead.value = read,
                            ),
                            const Gap(4),
                            BejelujorPlaceField(
                              treeId: treeId,
                              initial: deathPlace.value,
                              enabled: !busy.value,
                              hint: l10n.bejelujorEventPlaceHint,
                              onChanged: (v) => deathPlace.value = v,
                            ),
                          ],
                          BejelujorParentCoupleSection(
                            treeId: treeId,
                            person: person,
                            graph: graph,
                            enabled: !busy.value,
                            onChanged: onChanged,
                          ),
                          if (spouses.isNotEmpty) ...[
                            const Gap(8),
                            Text(
                              l10n.bejelujorRelationSpouse,
                              style: context.theme.typography.body.sm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(4),
                            for (final s in spouses)
                              _SpouseRow(
                                key: ValueKey('spouse-${s.person.id}'),
                                l10n: l10n,
                                name: s.person.displayLabel(
                                  l10n.bejelujorPersonUnknown,
                                ),
                                divorced:
                                    divorced.value[s.person.id] ?? s.divorced,
                                marriageKind:
                                    marriageKinds.value[s.person.id],
                                enabled: !busy.value,
                                marriage: marriages[s.person.id],
                                onDivorcedChanged: (v) => divorced.value = {
                                  ...divorced.value,
                                  s.person.id: v,
                                },
                                onMarriageKindChanged: (v) =>
                                    marriageKinds.value = {
                                      ...marriageKinds.value,
                                      s.person.id: v,
                                    },
                                bind: (date, place) =>
                                    marriageReaders.value[s.person.id] = (
                                      date: date,
                                      place: place,
                                    ),
                                treeId: treeId,
                              ),
                          ],
                          const Gap(8),
                          _LifeEventEditor(
                            l10n: l10n,
                            treeId: treeId,
                            initial: graph.lifeEventsOf(person.id),
                            enabled: !busy.value,
                            bind: (reader) => readLifeEvents.value = reader,
                          ),
                          const Gap(8),
                          _AppellationEditor(
                            l10n: l10n,
                            initial: appellations,
                            enabled: !busy.value,
                            bind: (reader) => readAppellations.value = reader,
                          ),
                          const Gap(8),
                          _PersonTitleEditor(
                            l10n: l10n,
                            initial: personTitles,
                            enabled: !busy.value,
                            bind: (reader) => readPersonTitles.value = reader,
                          ),
                          const Gap(8),
                          _PersonClanEditor(
                            l10n: l10n,
                            treeId: treeId,
                            initial: personClans,
                            availableClans: graph.clans,
                            enabled: !busy.value,
                            bind: (reader) => readPersonClans.value = reader,
                          ),
                          const Gap(8),
                          _ContactEditor(
                            l10n: l10n,
                            initial: contacts,
                            enabled: !busy.value,
                            bind: (reader) => readContacts.value = reader,
                          ),
                          const Gap(8),
                          _PersonProfileLinkSection(
                            treeId: treeId,
                            person: person,
                            graph: graph,
                            enabled: !busy.value,
                            onChanged: onChanged,
                          ),
                          const Gap(8),
                        ],
                      ),
                    ),
                  ),
                  if (showMore.value)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 4,
                      child: IgnorePointer(
                        child: Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.theme.colors.background,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: context.theme.colors.foreground
                                      .withValues(alpha: 0.14),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 4, 8, 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.bejelujorSheetMoreBelow,
                                    style: context.theme.typography.body.xs
                                        .copyWith(
                                          color: context
                                              .theme
                                              .colors
                                              .mutedForeground,
                                        ),
                                  ),
                                  const Gap(4),
                                  Icon(
                                    FLucideIcons.arrowDown,
                                    size: 14,
                                    color:
                                        context.theme.colors.mutedForeground,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (graph.tree.storageMode == BejelujorStorageMode.online)
                      FButton(
                        variant: FButtonVariant.ghost,
                        onPress: busy.value
                            ? null
                            : () => showBejelujorHistorySheet(
                                context: context,
                                ref: ref,
                                treeId: treeId,
                                entity: 'person',
                                entityId: person.id,
                                onRestored: onChanged,
                              ),
                        child: Text(l10n.bejelujorHistoryTitle),
                      ),
                    if (graph.tree.storageMode == BejelujorStorageMode.online)
                      const Gap(8),
                    FButton(
                      onPress: busy.value ? null : save,
                      prefix: busy.value
                          ? const FCircularProgress()
                          : null,
                      child: Text(l10n.bejelujorSave),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }
}

extension _PersonCopy on BejelujorPerson {
  BejelujorPerson copyWithUpdated(String updatedAt) => BejelujorPerson(
    id: id,
    treeId: treeId,
    name: name,
    given: given,
    surname: surname,
    prefix: prefix,
    suffix: suffix,
    nickname: nickname,
    sex: sex,
    isLiving: isLiving,
    notes: notes,
    linkedUserId: linkedUserId,
    layoutDx: layoutDx,
    layoutDy: layoutDy,
    updatedAt: updatedAt,
  );
}

String? _trimOrNull(String raw) {
  final text = raw.trim();
  return text.isEmpty ? null : text;
}

String _sexLabel(AppLocalizations l10n, BejelujorSex sex) {
  return switch (sex) {
    BejelujorSex.male => l10n.bejelujorSexMale,
    BejelujorSex.female => l10n.bejelujorSexFemale,
    BejelujorSex.unknown => l10n.bejelujorSexUnknown,
  };
}

bool _startsLiving(BejelujorPerson person, BejelujorEvent? death) {
  if (person.isLiving != null) return person.isLiving!;
  final date =
      death?.structuredDate.primaryIso()?.trim() ??
      death?.dateText?.trim() ??
      '';
  final place = death?.place?.trim() ?? '';
  return date.isEmpty && place.isEmpty;
}

enum _AlbumPhotoAction { setPrimary, editMeta, editTags, delete }

/// Pilih orang yang ada di foto (tanpa bbox; bbox menyusul di lightbox).
class _MediaTagPickerSheet extends HookWidget {
  const _MediaTagPickerSheet({
    required this.title,
    required this.saveLabel,
    required this.cancelLabel,
    required this.graph,
    required this.persons,
    required this.initialSelected,
  });

  final String title;
  final String saveLabel;
  final String cancelLabel;
  final BejelujorGraphSnapshot graph;
  final List<BejelujorPerson> persons;
  final Set<String> initialSelected;

  @override
  Widget build(BuildContext context) {
    final selected = useState<Set<String>>({...initialSelected});
    final bottom = MediaQuery.paddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;
    final scroll = useScrollController();

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom + keyboard),
      child: SizedBox(
        height: maxHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: context.theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(8),
            Expanded(
              child: FTileGroup.builder(
                scrollController: scroll,
                count: persons.length,
                tileBuilder: (context, index) {
                  final p = persons[index];
                  final on = selected.value.contains(p.id);
                  return BejelujorPersonTile(
                    graph: graph,
                    person: p,
                    selected: on,
                    style: BejelujorPersonListCompact.searchTileStyleDelta(),
                    onPress: () {
                      final next = {...selected.value};
                      if (on) {
                        next.remove(p.id);
                      } else {
                        next.add(p.id);
                      }
                      selected.value = next;
                    },
                  );
                },
              ),
            ),
            const Gap(8),
            FButton(
              onPress: () => Navigator.pop(context, selected.value),
              child: Text(saveLabel),
            ),
            const Gap(8),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: () => Navigator.pop(context),
              child: Text(cancelLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu pasangan: status kawin + cara kawin via bottomsheet, lalu tanggal/tempat.
class _SpouseRow extends HookWidget {
  const _SpouseRow({
    super.key,
    required this.l10n,
    required this.name,
    required this.divorced,
    required this.marriageKind,
    required this.enabled,
    required this.marriage,
    required this.onDivorcedChanged,
    required this.onMarriageKindChanged,
    required this.bind,
    required this.treeId,
  });

  final AppLocalizations l10n;
  final String name;
  final bool divorced;
  final BejelujorMarriageKind? marriageKind;
  final bool enabled;
  final BejelujorEvent? marriage;
  final ValueChanged<bool> onDivorcedChanged;
  final ValueChanged<BejelujorMarriageKind?> onMarriageKindChanged;
  final void Function(
    BejelujorEventDate Function() date,
    BejelujorPlaceValue Function() place,
  )
  bind;
  final String treeId;

  String _kindLabel(BejelujorMarriageKind? kind) => switch (kind) {
    BejelujorMarriageKind.resmi => l10n.bejelujorMarriageKindResmi,
    BejelujorMarriageKind.adat => l10n.bejelujorMarriageKindAdat,
    BejelujorMarriageKind.siri => l10n.bejelujorMarriageKindSiri,
    BejelujorMarriageKind.kawinLari => l10n.bejelujorMarriageKindKawinLari,
    BejelujorMarriageKind.tidakTercatat =>
      l10n.bejelujorMarriageKindTidakTercatat,
    null => l10n.bejelujorMarriageKindUnset,
  };

  Future<void> _pickStatus(BuildContext context) async {
    if (!enabled) return;
    final picked = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.bejelujorSpouseStatusTitle),
                    subtitle: Text(name),
                  ),
                  FTile(
                    title: Text(l10n.bejelujorSpouseStatusMarried),
                    suffix: divorced
                        ? null
                        : Icon(
                            FLucideIcons.check,
                            size: 18,
                            color: sheetContext.theme.colors.primary,
                          ),
                    onPress: () => Navigator.pop(sheetContext, false),
                  ),
                  FTile(
                    title: Text(l10n.bejelujorDivorced),
                    suffix: divorced
                        ? Icon(
                            FLucideIcons.check,
                            size: 18,
                            color: sheetContext.theme.colors.primary,
                          )
                        : null,
                    onPress: () => Navigator.pop(sheetContext, true),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (picked == null || picked == divorced) return;
    onDivorcedChanged(picked);
  }

  Future<void> _pickMarriageKind(BuildContext context) async {
    if (!enabled) return;
    // Sentinel: bottomsheet tidak bisa bedakan null (batal) vs unset.
    const unsetSentinel = Object();
    final picked = await showModalBottomSheet<Object?>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        Widget check(bool selected) => selected
            ? Icon(
                FLucideIcons.check,
                size: 18,
                color: sheetContext.theme.colors.primary,
              )
            : const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.bejelujorMarriageKindTitle),
                    subtitle: Text(name),
                  ),
                  FTile(
                    title: Text(l10n.bejelujorMarriageKindUnset),
                    suffix: check(marriageKind == null),
                    onPress: () => Navigator.pop(sheetContext, unsetSentinel),
                  ),
                  for (final kind in BejelujorMarriageKind.values)
                    FTile(
                      title: Text(_kindLabel(kind)),
                      suffix: check(marriageKind == kind),
                      onPress: () => Navigator.pop(sheetContext, kind),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    final next = identical(picked, unsetSentinel)
        ? null
        : picked as BejelujorMarriageKind;
    if (next == marriageKind) return;
    onMarriageKindChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final dateRead = useRef<BejelujorEventDate Function()>(
      () => marriage?.structuredDate ?? const BejelujorEventDate(),
    );
    final place = useState(
      BejelujorPlaceValue(
        text: marriage?.place ?? '',
        placeId: marriage?.placeId,
      ),
    );
    bind(() => dateRead.value(), () => place.value);
    final statusLabel = divorced
        ? l10n.bejelujorDivorced
        : l10n.bejelujorSpouseStatusMarried;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: theme.typography.body.sm),
          const Gap(4),
          FTileGroup(
            children: [
              FTile(
                title: Text(l10n.bejelujorSpouseStatusTitle),
                subtitle: Text(statusLabel),
                enabled: enabled,
                suffix: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                onPress: enabled ? () => _pickStatus(context) : null,
              ),
              FTile(
                title: Text(l10n.bejelujorMarriageKindTitle),
                subtitle: Text(_kindLabel(marriageKind)),
                enabled: enabled,
                suffix: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                onPress: enabled ? () => _pickMarriageKind(context) : null,
              ),
            ],
          ),
          const Gap(4),
          Text(
            l10n.bejelujorEventMarriage,
            style: theme.typography.body.xs.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(4),
          BejelujorEventDateField(
            initial:
                marriage?.structuredDate ?? const BejelujorEventDate(),
            enabled: enabled,
            hint: l10n.bejelujorEventDateHint,
            bind: (read) => dateRead.value = read,
          ),
          const Gap(4),
          BejelujorPlaceField(
            treeId: treeId,
            initial: place.value,
            enabled: enabled,
            hint: l10n.bejelujorEventPlaceHint,
            onChanged: (v) => place.value = v,
          ),
        ],
      ),
    );
  }
}

class _ContactDraft {
  _ContactDraft({required this.kind, required String text})
    : controller = TextEditingController(text: text);

  BejelujorContactKind kind;
  final TextEditingController controller;
}

class _ContactEditor extends HookWidget {
  const _ContactEditor({
    required this.l10n,
    required this.initial,
    required this.enabled,
    required this.bind,
  });

  final AppLocalizations l10n;
  final List<BejelujorContact> initial;
  final bool enabled;
  final void Function(
    List<({BejelujorContactKind kind, String value})> Function() read,
  )
  bind;

  @override
  Widget build(BuildContext context) {
    final drafts = useRef<List<_ContactDraft>?>(null);
    final tick = useState(0);
    drafts.value ??= [
      for (final contact in initial)
        _ContactDraft(kind: contact.kind, text: contact.value),
    ];
    useEffect(() {
      return () {
        for (final draft in drafts.value ?? const <_ContactDraft>[]) {
          draft.controller.dispose();
        }
      };
    }, const []);

    bind(
      () => [
        for (final draft in drafts.value!)
          (kind: draft.kind, value: draft.controller.text),
      ],
    );

    Future<void> pickKind(_ContactDraft draft) async {
      final picked = await showModalBottomSheet<BejelujorContactKind>(
        context: context,
        useRootNavigator: true,
        builder: (sheetContext) {
          final bottom = MediaQuery.paddingOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
            child: FTileGroup(
              children: [
                for (final kind in BejelujorContactKind.values)
                  FTile(
                    title: Text(_contactKindLabel(l10n, kind)),
                    onPress: () => Navigator.pop(sheetContext, kind),
                  ),
              ],
            ),
          );
        },
      );
      if (picked == null) return;
      draft.kind = picked;
      tick.value++;
    }

    final theme = context.theme;
    final rows = drafts.value!;
    final generation = tick.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          key: ValueKey('bejelujor-contacts-$generation'),
          l10n.bejelujorContactSection,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Text(
          l10n.bejelujorContactManualHint,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        for (final draft in rows) ...[
          const Gap(8),
          Row(
            children: [
              GestureDetector(
                onTap: enabled ? () => pickKind(draft) : null,
                child: Text(
                  _contactKindLabel(l10n, draft.kind),
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.primary,
                  ),
                ),
              ),
              const Spacer(),
              Semantics(
                button: true,
                label: l10n.bejelujorContactRemove,
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          draft.controller.dispose();
                          drafts.value = [
                            for (final row in rows)
                              if (!identical(row, draft)) row,
                          ];
                          tick.value++;
                        }
                      : null,
                  child: Icon(
                    FLucideIcons.trash2,
                    size: 18,
                    color: theme.colors.destructive,
                  ),
                ),
              ),
            ],
          ),
          const Gap(4),
          FTextField(
            enabled: enabled,
            control: FTextFieldControl.managed(
              controller: draft.controller,
              onChange: (_) {},
            ),
            hint: l10n.bejelujorContactValueHint,
          ),
        ],
        const Gap(8),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: enabled
              ? () {
                  drafts.value = [
                    ...rows,
                    _ContactDraft(kind: BejelujorContactKind.phone, text: ''),
                  ];
                  tick.value++;
                }
              : null,
          child: Text(l10n.bejelujorContactAdd),
        ),
      ],
    );
  }
}

String _contactKindLabel(AppLocalizations l10n, BejelujorContactKind kind) {
  return switch (kind) {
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
}

/// Editor petuturan panggilan kekerabatan Sambas (Paklong, Maklong, dsb.).
/// Multi-baris free text. Hanya tampil di detail orang; tidak pernah di
/// kartu kanvas (tree node card). Pola identik `_ContactEditor` tapi tanpa
/// jenis - hanya nilai teks, tanpa cap panjang (server cap 60).
class _AppellationEditor extends HookWidget {
  const _AppellationEditor({
    required this.l10n,
    required this.initial,
    required this.enabled,
    required this.bind,
  });

  final AppLocalizations l10n;
  final List<BejelujorAppellation> initial;
  final bool enabled;
  final void Function(List<String> Function() read) bind;

  @override
  Widget build(BuildContext context) {
    final controllers = useRef<List<TextEditingController>?>(null);
    final tick = useState(0);
    controllers.value ??= [
      for (final a in initial) TextEditingController(text: a.value),
    ];
    useEffect(() {
      return () {
        for (final c in controllers.value ?? const <TextEditingController>[]) {
          c.dispose();
        }
      };
    }, const []);

    bind(() => [for (final c in controllers.value!) c.text]);

    final theme = context.theme;
    final rows = controllers.value!;
    final generation = tick.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          key: ValueKey('bejelujor-appellations-$generation'),
          l10n.bejelujorAppellationsSection,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Text(
          l10n.bejelujorAppellationsHint,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        for (final controller in rows) ...[
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: FTextField(
                  enabled: enabled,
                  control: FTextFieldControl.managed(
                    controller: controller,
                    onChange: (_) {},
                  ),
                  hint: l10n.bejelujorAppellationsValueHint,
                ),
              ),
              const Gap(8),
              Semantics(
                button: true,
                label: l10n.bejelujorAppellationsRemove,
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          controller.dispose();
                          controllers.value = [
                            for (final row in rows)
                              if (!identical(row, controller)) row,
                          ];
                          tick.value++;
                        }
                      : null,
                  child: Icon(
                    FLucideIcons.trash2,
                    size: 18,
                    color: theme.colors.destructive,
                  ),
                ),
              ),
            ],
          ),
        ],
        const Gap(8),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: enabled
              ? () {
                  controllers.value = [...rows, TextEditingController()];
                  tick.value++;
                }
              : null,
          child: Text(l10n.bejelujorAppellationsAdd),
        ),
      ],
    );
  }
}

class _TitleDraft {
  _TitleDraft({
    this.id,
    required String title,
    String? grantedBy,
    String? note,
    BejelujorEventDate? date,
  }) : titleCtrl = TextEditingController(text: title),
       grantedByCtrl = TextEditingController(text: grantedBy ?? ''),
       noteCtrl = TextEditingController(text: note ?? ''),
       date = date ?? const BejelujorEventDate();

  final String? id;
  final TextEditingController titleCtrl;
  final TextEditingController grantedByCtrl;
  final TextEditingController noteCtrl;
  BejelujorEventDate date;
  BejelujorEventDate Function()? dateRead;

  void dispose() {
    titleCtrl.dispose();
    grantedByCtrl.dispose();
    noteCtrl.dispose();
  }
}

/// Editor gelar adat multi-baris (Phase 6C). Tanpa chip kartu kanvas.
class _PersonTitleEditor extends HookWidget {
  const _PersonTitleEditor({
    required this.l10n,
    required this.initial,
    required this.enabled,
    required this.bind,
  });

  final AppLocalizations l10n;
  final List<BejelujorPersonTitle> initial;
  final bool enabled;
  final void Function(
    List<
      ({
        String? id,
        String title,
        String? grantedBy,
        String? note,
        String? dateText,
        String? dateKind,
        String? dateFrom,
        String? dateTo,
      })
    >
    Function()
    read,
  )
  bind;

  @override
  Widget build(BuildContext context) {
    final drafts = useRef<List<_TitleDraft>?>(null);
    final tick = useState(0);
    drafts.value ??= [
      for (final t in initial)
        _TitleDraft(
          id: t.id,
          title: t.title,
          grantedBy: t.grantedBy,
          note: t.note,
          date: t.structuredDate,
        ),
    ];
    useEffect(() {
      return () {
        for (final d in drafts.value ?? const <_TitleDraft>[]) {
          d.dispose();
        }
      };
    }, const []);

    bind(() {
      final rows = drafts.value ?? const <_TitleDraft>[];
      return [
        for (final d in rows)
          () {
            final date = d.dateRead?.call() ?? d.date;
            return (
              id: d.id,
              title: d.titleCtrl.text,
              grantedBy: d.grantedByCtrl.text,
              note: d.noteCtrl.text,
              dateText: date.dateText,
              dateKind: date.kind?.wire,
              dateFrom: date.from,
              dateTo: date.to,
            );
          }(),
      ];
    });

    final theme = context.theme;
    final rows = drafts.value!;
    final generation = tick.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          key: ValueKey('bejelujor-person-titles-$generation'),
          l10n.bejelujorPersonTitlesSection,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Text(
          l10n.bejelujorPersonTitlesHint,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        for (final d in rows) ...[
          const Gap(8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FTextField(
                  enabled: enabled,
                  control: FTextFieldControl.managed(
                    controller: d.titleCtrl,
                    onChange: (_) {},
                  ),
                  hint: l10n.bejelujorPersonTitlesTitleHint,
                ),
              ),
              const Gap(8),
              Semantics(
                button: true,
                label: l10n.bejelujorPersonTitlesRemove,
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          d.dispose();
                          drafts.value = [
                            for (final row in rows)
                              if (!identical(row, d)) row,
                          ];
                          tick.value++;
                        }
                      : null,
                  child: Icon(
                    FLucideIcons.trash2,
                    size: 18,
                    color: theme.colors.destructive,
                  ),
                ),
              ),
            ],
          ),
          const Gap(4),
          FTextField(
            enabled: enabled,
            control: FTextFieldControl.managed(
              controller: d.grantedByCtrl,
              onChange: (_) {},
            ),
            hint: l10n.bejelujorPersonTitlesGrantedByHint,
          ),
          const Gap(4),
          FTextField(
            enabled: enabled,
            control: FTextFieldControl.managed(
              controller: d.noteCtrl,
              onChange: (_) {},
            ),
            hint: l10n.bejelujorPersonTitlesNoteHint,
          ),
          const Gap(4),
          BejelujorEventDateField(
            initial: d.date,
            enabled: enabled,
            hint: l10n.bejelujorEventDateHint,
            bind: (read) => d.dateRead = read,
          ),
        ],
        const Gap(8),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: enabled
              ? () {
                  drafts.value = [...rows, _TitleDraft(title: '')];
                  tick.value++;
                }
              : null,
          child: Text(l10n.bejelujorPersonTitlesAdd),
        ),
      ],
    );
  }
}

class _ClanLinkDraft {
  _ClanLinkDraft({
    this.id,
    required this.clanId,
    required this.clanName,
    required this.acquiredKind,
  });

  final String? id;
  final String clanId;
  final String clanName;
  BejelujorClanAcquiredKind acquiredKind;
}

/// Editor link marga (Phase 6D): pilih/buat katalog + jenis perolehan.
class _PersonClanEditor extends HookConsumerWidget {
  const _PersonClanEditor({
    required this.l10n,
    required this.treeId,
    required this.initial,
    required this.availableClans,
    required this.enabled,
    required this.bind,
  });

  final AppLocalizations l10n;
  final String treeId;
  final List<BejelujorPersonClan> initial;
  final List<BejelujorClan> availableClans;
  final bool enabled;
  final void Function(
    List<
      ({
        String? id,
        String clanId,
        BejelujorClanAcquiredKind acquiredKind,
      })
    >
    Function()
    read,
  )
  bind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = useRef<List<_ClanLinkDraft>?>(null);
    final catalog = useRef<List<BejelujorClan>?>(null);
    final tick = useState(0);
    catalog.value ??= [...availableClans];
    drafts.value ??= [
      for (final link in initial)
        _ClanLinkDraft(
          id: link.id,
          clanId: link.clanId,
          clanName: _clanNameOf(catalog.value!, link.clanId),
          acquiredKind: link.acquiredKind,
        ),
    ];

    bind(() {
      final rows = drafts.value ?? const <_ClanLinkDraft>[];
      return [
        for (final d in rows)
          (id: d.id, clanId: d.clanId, acquiredKind: d.acquiredKind),
      ];
    });

    Future<BejelujorClan?> pickOrCreateClan() async {
      final clans = catalog.value!;
      final choice = await showModalBottomSheet<Object>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          final bottom = MediaQuery.paddingOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
            child: FTileGroup(
              children: [
                FTile(title: Text(l10n.bejelujorClanPickTitle)),
                for (final clan in clans)
                  FTile(
                    title: Text(clan.name),
                    onPress: () => Navigator.pop(sheetContext, clan),
                  ),
                FTile(
                  title: Text(l10n.bejelujorClanCreate),
                  onPress: () => Navigator.pop(sheetContext, 'create'),
                ),
              ],
            ),
          );
        },
      );
      if (choice == null) return null;
      if (choice is BejelujorClan) return choice;
      if (choice != 'create') return null;

      if (!context.mounted) return null;
      final nameCtrl = TextEditingController();
      try {
        final created = await showModalBottomSheet<bool>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          builder: (sheetContext) {
            final insets = MediaQuery.of(sheetContext).viewInsets;
            final bottom = MediaQuery.paddingOf(sheetContext).bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                8,
                12,
                8 + bottom + insets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FTileGroup(
                    children: [
                      FTile(title: Text(l10n.bejelujorClanCreate)),
                    ],
                  ),
                  const Gap(8),
                  FTextField(
                    control: FTextFieldControl.managed(
                      controller: nameCtrl,
                      onChange: (_) {},
                    ),
                    hint: l10n.bejelujorClanNameHint,
                  ),
                  const Gap(8),
                  FButton(
                    onPress: () => Navigator.pop(sheetContext, true),
                    child: Text(l10n.bejelujorSave),
                  ),
                ],
              ),
            );
          },
        );
        if (created != true) return null;
        final name = nameCtrl.text.trim();
        if (name.isEmpty) return null;
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        final clan = await repo.createClan(treeId: treeId, name: name);
        catalog.value = [...catalog.value!, clan];
        return clan;
      } finally {
        nameCtrl.dispose();
      }
    }

    Future<BejelujorClanAcquiredKind?> pickAcquiredKind() async {
      return showModalBottomSheet<BejelujorClanAcquiredKind>(
        context: context,
        useRootNavigator: true,
        builder: (sheetContext) {
          final bottom = MediaQuery.paddingOf(sheetContext).bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
            child: FTileGroup(
              children: [
                FTile(title: Text(l10n.bejelujorClanAcquiredTitle)),
                for (final kind in BejelujorClanAcquiredKind.values)
                  FTile(
                    title: Text(_clanAcquiredLabel(l10n, kind)),
                    onPress: () => Navigator.pop(sheetContext, kind),
                  ),
              ],
            ),
          );
        },
      );
    }

    Future<void> addLink() async {
      final clan = await pickOrCreateClan();
      if (clan == null || !context.mounted) return;
      final kind = await pickAcquiredKind();
      if (kind == null || !context.mounted) return;
      drafts.value = [
        ...drafts.value!,
        _ClanLinkDraft(
          clanId: clan.id,
          clanName: clan.name,
          acquiredKind: kind,
        ),
      ];
      tick.value++;
    }

    final theme = context.theme;
    final rows = drafts.value!;
    final generation = tick.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          key: ValueKey('bejelujor-person-clans-$generation'),
          l10n.bejelujorClansSection,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Text(
          l10n.bejelujorClansHint,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        for (var i = 0; i < rows.length; i++) ...[
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rows[i].clanName,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _clanAcquiredLabel(l10n, rows[i].acquiredKind),
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: enabled
                    ? () {
                        drafts.value = [
                          for (var j = 0; j < rows.length; j++)
                            if (j != i) rows[j],
                        ];
                        tick.value++;
                      }
                    : null,
                child: Text(l10n.bejelujorClansRemove),
              ),
            ],
          ),
        ],
        const Gap(8),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: enabled ? addLink : null,
          child: Text(l10n.bejelujorClansAdd),
        ),
      ],
    );
  }
}

String _clanNameOf(List<BejelujorClan> clans, String clanId) {
  for (final c in clans) {
    if (c.id == clanId) return c.name;
  }
  return clanId;
}

String _clanAcquiredLabel(
  AppLocalizations l10n,
  BejelujorClanAcquiredKind kind,
) => switch (kind) {
  BejelujorClanAcquiredKind.birth => l10n.bejelujorClanAcquiredBirth,
  BejelujorClanAcquiredKind.marriage => l10n.bejelujorClanAcquiredMarriage,
  BejelujorClanAcquiredKind.adoption => l10n.bejelujorClanAcquiredAdoption,
};

enum _LifePreset { graduation, occupation, award, other }

class _LifeDraft {
  _LifeDraft({
    this.id,
    required this.type,
    required this.preset,
    required String title,
    BejelujorEventDate? date,
    BejelujorPlaceValue? place,
  }) : titleCtrl = TextEditingController(text: title),
       date = date ?? const BejelujorEventDate(),
       place = place ?? const BejelujorPlaceValue(text: '');

  final String? id;
  BejelujorEventType type;
  _LifePreset preset;
  final TextEditingController titleCtrl;
  BejelujorEventDate date;
  BejelujorPlaceValue place;
  BejelujorEventDate Function()? dateRead;

  void dispose() => titleCtrl.dispose();
}

/// Peristiwa hidup multi-baris (GEDCOM GRAD / OCCU / EVEN).
class _LifeEventEditor extends HookWidget {
  const _LifeEventEditor({
    required this.l10n,
    required this.treeId,
    required this.initial,
    required this.enabled,
    required this.bind,
  });

  final AppLocalizations l10n;
  final String treeId;
  final List<BejelujorEvent> initial;
  final bool enabled;
  final void Function(
    List<
      ({
        String? id,
        BejelujorEventType type,
        String? title,
        String? dateText,
        String? dateKind,
        String? dateFrom,
        String? dateTo,
        String? place,
        String? placeId,
      })
    >
    Function(),
  )
  bind;

  static _LifePreset _presetOf(BejelujorEvent e) {
    if (e.type == BejelujorEventType.graduation) {
      return _LifePreset.graduation;
    }
    if (e.type == BejelujorEventType.occupation) {
      return _LifePreset.occupation;
    }
    final t = e.title?.trim().toLowerCase() ?? '';
    if (t == 'award' || t == 'penghargaan') return _LifePreset.award;
    return _LifePreset.other;
  }

  static String _label(AppLocalizations l10n, _LifePreset p) => switch (p) {
    _LifePreset.graduation => l10n.bejelujorEventGraduation,
    _LifePreset.occupation => l10n.bejelujorEventOccupation,
    _LifePreset.award => l10n.bejelujorEventAward,
    _LifePreset.other => l10n.bejelujorEventOther,
  };

  static String _titleHint(AppLocalizations l10n, _LifePreset p) => switch (p) {
    _LifePreset.graduation => l10n.bejelujorLifeEventTitleHintGrad,
    _LifePreset.occupation => l10n.bejelujorLifeEventTitleHintOccu,
    _LifePreset.award || _LifePreset.other =>
      l10n.bejelujorLifeEventTitleHintEven,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final tick = useState(0);
    final drafts = useRef<List<_LifeDraft>?>(null);
    drafts.value ??= [
      for (final e in initial)
        _LifeDraft(
          id: e.id,
          type: e.type,
          preset: _presetOf(e),
          title: e.title ?? '',
          date: e.structuredDate,
          place: BejelujorPlaceValue(text: e.place ?? '', placeId: e.placeId),
        ),
    ];
    useEffect(() {
      return () {
        for (final d in drafts.value ?? const <_LifeDraft>[]) {
          d.dispose();
        }
      };
    }, const []);

    bind(() {
      return [
        for (final d in drafts.value ?? const <_LifeDraft>[])
          (
            id: d.id,
            type: d.type,
            title: d.titleCtrl.text.trim().isEmpty
                ? null
                : d.titleCtrl.text.trim(),
            dateText: (d.dateRead?.call() ?? d.date).dateText,
            dateKind: (d.dateRead?.call() ?? d.date).kind?.wire,
            dateFrom: (d.dateRead?.call() ?? d.date).from,
            dateTo: (d.dateRead?.call() ?? d.date).to,
            place: d.place.text,
            placeId: d.place.placeId,
          ),
      ];
    });

    Future<void> addRow() async {
      final picked = await showModalBottomSheet<_LifePreset>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (ctx) => Padding(
          padding: MediaQuery.of(ctx).viewInsets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(title: Text(l10n.bejelujorLifeEventsPickType)),
                  for (final p in _LifePreset.values)
                    FTile(
                      title: Text(_label(l10n, p)),
                      onPress: () => Navigator.pop(ctx, p),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
      if (picked == null) return;
      final type = switch (picked) {
        _LifePreset.graduation => BejelujorEventType.graduation,
        _LifePreset.occupation => BejelujorEventType.occupation,
        _LifePreset.award || _LifePreset.other => BejelujorEventType.even,
      };
      final title = picked == _LifePreset.award ? 'Award' : '';
      drafts.value = [
        ...?drafts.value,
        _LifeDraft(type: type, preset: picked, title: title),
      ];
      tick.value++;
    }

    final rows = drafts.value ?? const <_LifeDraft>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.bejelujorLifeEventsSection,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Text(
          l10n.bejelujorLifeEventsHint,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        for (final d in rows) ...[
          const Gap(8),
          Text(
            _label(l10n, d.preset),
            style: theme.typography.body.xs.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FTextField(
                  enabled: enabled,
                  control: FTextFieldControl.managed(
                    controller: d.titleCtrl,
                    onChange: (_) {},
                  ),
                  hint: _titleHint(l10n, d.preset),
                ),
              ),
              const Gap(8),
              Semantics(
                button: true,
                label: l10n.bejelujorLifeEventsRemove,
                child: GestureDetector(
                  onTap: enabled
                      ? () {
                          d.dispose();
                          drafts.value = [
                            for (final row in rows)
                              if (!identical(row, d)) row,
                          ];
                          tick.value++;
                        }
                      : null,
                  child: Icon(
                    FLucideIcons.trash2,
                    size: 18,
                    color: theme.colors.destructive,
                  ),
                ),
              ),
            ],
          ),
          const Gap(4),
          BejelujorEventDateField(
            initial: d.date,
            enabled: enabled,
            hint: l10n.bejelujorEventDateHint,
            bind: (read) => d.dateRead = read,
          ),
          const Gap(4),
          BejelujorPlaceField(
            treeId: treeId,
            initial: d.place,
            enabled: enabled,
            hint: l10n.bejelujorEventPlaceHint,
            onChanged: (v) => d.place = v,
          ),
        ],
        const Gap(8),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: enabled ? addRow : null,
          child: Text(l10n.bejelujorLifeEventsAdd),
        ),
      ],
    );
  }
}

/// Kaitan person → profil anggota (online; owner/editor edit; semua lihat).
class _PersonProfileLinkSection extends HookConsumerWidget {
  const _PersonProfileLinkSection({
    required this.treeId,
    required this.person,
    required this.graph,
    required this.enabled,
    required this.onChanged,
  });

  final String treeId;
  final BejelujorPerson person;
  final BejelujorGraphSnapshot graph;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final online = graph.tree.storageMode == BejelujorStorageMode.online;
    if (!online) return const SizedBox.shrink();

    final role = graph.tree.myRole;
    final canEdit = role == 'owner' || role == 'editor';
    final members = useState<List<BejelujorTreeMember>?>(null);
    final linkedUserId = useState<String?>(person.linkedUserId);
    final localBusy = useState(false);

    useEffect(() {
      linkedUserId.value = person.linkedUserId;
      return null;
    }, [person.linkedUserId]);

    useEffect(() {
      var cancelled = false;
      () async {
        try {
          final api = ref.read(bejelujorSyncApiProvider);
          final list = await api.listMembers(treeId);
          if (!cancelled) members.value = list;
        } catch (_) {
          if (!cancelled) members.value = const [];
        }
      }();
      return () => cancelled = true;
    }, [treeId]);

    BejelujorTreeMember? linkedMember;
    final linkedId = linkedUserId.value;
    if (linkedId != null && members.value != null) {
      for (final m in members.value!) {
        if (m.userId == linkedId) {
          linkedMember = m;
          break;
        }
      }
    }
    final username = linkedMember?.username;
    final display =
        linkedMember?.displayName ?? username ?? linkedId;

    Future<void> linkTo(BejelujorTreeMember member) async {
      localBusy.value = true;
      try {
        final api = ref.read(bejelujorSyncApiProvider);
        final rev = await api.linkPersonUser(
          treeId: treeId,
          personId: person.id,
          userId: member.userId,
        );
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        await repo.setPersonLinkedUserId(
          treeId: treeId,
          personId: person.id,
          linkedUserId: member.userId,
        );
        await repo.setRemoteRev(treeId, rev);
        linkedUserId.value = member.userId;
        members.value = [
          for (final m in members.value ?? const <BejelujorTreeMember>[])
            BejelujorTreeMember(
              userId: m.userId,
              role: m.role,
              joinedAt: m.joinedAt,
              username: m.username,
              displayName: m.displayName,
              avatarUrl: m.avatarUrl,
              linkedPersonId: m.userId == member.userId
                  ? person.id
                  : (m.linkedPersonId == person.id ? null : m.linkedPersonId),
            ),
        ];
        unawaited(
          AnalyticsService.instance.logBejelujorPersonLink(treeId: treeId),
        );
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(l10n.bejelujorPersonProfileLinkDone),
          );
        }
        onChanged();
      } catch (_) {
        if (context.mounted) {
          await showAppErrorSheet(
            context,
            message: l10n.bejelujorPersonProfileError,
          );
        }
      } finally {
        if (context.mounted) localBusy.value = false;
      }
    }

    Future<void> unlink() async {
      localBusy.value = true;
      try {
        final api = ref.read(bejelujorSyncApiProvider);
        final rev = await api.unlinkPersonUser(
          treeId: treeId,
          personId: person.id,
        );
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        await repo.setPersonLinkedUserId(
          treeId: treeId,
          personId: person.id,
          linkedUserId: null,
        );
        await repo.setRemoteRev(treeId, rev);
        linkedUserId.value = null;
        members.value = [
          for (final m in members.value ?? const <BejelujorTreeMember>[])
            BejelujorTreeMember(
              userId: m.userId,
              role: m.role,
              joinedAt: m.joinedAt,
              username: m.username,
              displayName: m.displayName,
              avatarUrl: m.avatarUrl,
              linkedPersonId: m.linkedPersonId == person.id
                  ? null
                  : m.linkedPersonId,
            ),
        ];
        unawaited(
          AnalyticsService.instance.logBejelujorPersonUnlink(treeId: treeId),
        );
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(l10n.bejelujorPersonProfileUnlinkDone),
          );
        }
        onChanged();
      } catch (_) {
        if (context.mounted) {
          await showAppErrorSheet(
            context,
            message: l10n.bejelujorPersonProfileError,
          );
        }
      } finally {
        if (context.mounted) localBusy.value = false;
      }
    }

    Future<void> pickMember() async {
      final list = members.value;
      if (list == null) return;
      final available = [
        for (final m in list)
          if (m.linkedPersonId == null || m.linkedPersonId == person.id) m,
      ];
      if (available.isEmpty) {
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(l10n.bejelujorPersonProfileEmptyMembers),
          );
        }
        return;
      }
      final picked = await showModalBottomSheet<BejelujorTreeMember>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          final theme = sheetContext.theme;
          final media = MediaQuery.of(sheetContext);
          final height = media.size.height * 0.78;
          return Padding(
            padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
            child: SizedBox(
              height: height,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                    child: Row(
                      children: [
                        Icon(
                          FLucideIcons.link,
                          size: 18,
                          color: theme.colors.primary,
                        ),
                        const Gap(8),
                        Expanded(
                          child: Text(
                            l10n.bejelujorPersonProfilePickTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.lg.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        FButton(
                          variant: FButtonVariant.ghost,
                          onPress: () => Navigator.pop(sheetContext),
                          child: const Icon(FLucideIcons.x, size: 18),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: FTileGroup.builder(
                      count: available.length,
                      tileBuilder: (context, index) {
                        final m = available[index];
                        return FTile(
                          prefix: UserAvatar(
                            name: m.displayName ?? m.username,
                            imageUrl: m.avatarUrl,
                            userId: m.userId,
                            username: m.username,
                            size: 32,
                          ),
                          title: Text(
                            _memberPickTitle(l10n, m),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: _memberPickSubtitle(l10n, m),
                          onPress: () => Navigator.pop(sheetContext, m),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
      if (picked != null) await linkTo(picked);
    }

    final actionBusy = !enabled || localBusy.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.bejelujorPersonProfileSection,
          style: context.theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const Gap(8),
        FTileGroup(
          children: [
            if (linkedId != null)
              FTile(
                title: Text(
                  username != null
                      ? l10n.bejelujorPersonProfileLinked(username)
                      : (display ?? linkedId),
                ),
                subtitle: Text(l10n.bejelujorPersonProfileOpen),
                onPress: actionBusy || username == null
                    ? null
                    : () {
                        unawaited(
                          AnalyticsService.instance
                              .logBejelujorPersonProfileOpen(treeId: treeId),
                        );
                        UserProfileRouter.open(
                          context,
                          username,
                          displayName: linkedMember?.displayName,
                        );
                      },
              ),
            if (linkedId != null && canEdit)
              FTile(
                title: Text(l10n.bejelujorPersonProfileUnlink),
                onPress: actionBusy ? null : unlink,
              ),
            if (linkedId == null && canEdit)
              FTile(
                title: Text(l10n.bejelujorPersonProfileLink),
                onPress: actionBusy || members.value == null
                    ? null
                    : pickMember,
              ),
          ],
        ),
      ],
    );
  }
}

String _roleLabelSheet(AppLocalizations l10n, String role) => switch (role) {
  'owner' => l10n.bejelujorMembersRoleOwner,
  'editor' => l10n.bejelujorMembersRoleEditor,
  'viewer' => l10n.bejelujorMembersRoleViewer,
  _ => role,
};

String _memberPickTitle(AppLocalizations l10n, BejelujorTreeMember m) {
  final name = m.displayName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final user = m.username?.trim();
  if (user != null && user.isNotEmpty) return user;
  return _roleLabelSheet(l10n, m.role);
}

Widget _memberPickSubtitle(AppLocalizations l10n, BejelujorTreeMember m) {
  final user = m.username?.trim();
  final role = _roleLabelSheet(l10n, m.role);
  if (user != null && user.isNotEmpty) {
    return Text(
      '@$user · $role',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
  return Text(role);
}
