import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/gedcom_share_filename.dart';
import '../../domain/bejelujor_data_health.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_storage_mode.dart';
import '../../domain/bejelujor_sync_fields.dart';
import '../../data/bejelujor_sync_api.dart';
import '../bejelujor_data_health_sheet.dart';
import '../bejelujor_export_living_sheet.dart';
import '../bejelujor_gedcom_import.dart';
import '../bejelujor_transfer_format_sheet.dart';
import '../widgets/bejelujor_add_relation_flow.dart';
import '../widgets/bejelujor_delete_person_flow.dart';
import '../widgets/bejelujor_field_diff_sheet.dart';
import '../widgets/bejelujor_fork_flow.dart';
import '../widgets/bejelujor_go_offline_flow.dart';
import '../widgets/bejelujor_transfer_ownership_flow.dart';
import '../widgets/bejelujor_go_online_flow.dart';
import '../widgets/bejelujor_person_list_tab.dart';
import '../widgets/bejelujor_person_menu_sheet.dart';
import '../widgets/bejelujor_person_sheet.dart';
import '../widgets/bejelujor_tree_canvas_tab.dart';
import '../widgets/bejelujor_person_search.dart';
import '../widgets/bejelujor_rename_tree_sheet.dart';
import '../widgets/bejelujor_sync_indicator.dart';
import '../widgets/bejelujor_tree_overlay_bar.dart';
import '../widgets/bejelujor_tree_view_switcher.dart';
import 'package:ulid/ulid.dart';

class BejelujorTreePage extends HookConsumerWidget {
  const BejelujorTreePage({super.key, required this.treeId});

  final String treeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(
        AnalyticsService.instance.logBejelujorTreeOpen(treeId: treeId),
      );
      return null;
    }, const []);

    final l10n = AppLocalizations.of(context);
    final tab = useState(0);
    final searchController = useTextEditingController();
    final listSearchFocus = useFocusNode();
    final focusPersonRequest = useMemoized(() => ValueNotifier<String?>(null));
    final canvasSelectedPersonId = useState<String?>(null);
    final conflictItems = useState<List<BejelujorPushConflict>?>(null);
    final remoteChanges = useState(false);
    final graphAsync = ref.watch(bejelujorGraphProvider(treeId));
    final syncStatus = ref.watch(bejelujorSyncStatusProvider(treeId));
    final isOnline =
        graphAsync.asData?.value.tree.storageMode ==
        BejelujorStorageMode.online;

    useEffect(() => focusPersonRequest.dispose, [focusPersonRequest]);
    // Tarik perubahan dari HP lain, lalu kirim yang tertunda, tiap silsilah
    // online dibuka.
    useEffect(() {
      if (!isOnline) return null;
      var cancelled = false;
      unawaited(
        ref
            .read(bejelujorSyncEngineProvider.future)
            .then((engine) => engine.syncNowReport(treeId))
            .then((report) {
              // Error tetap diam di sini (lewat engine.notices), bukan sheet.
              if (cancelled || !context.mounted || report.code != null) return;
              _applySyncReport(context, ref, report);
            }),
      );
      return () => cancelled = true;
    }, [treeId, isOnline]);

    useEffect(() {
      if (!isOnline) return null;
      StreamSubscription<({String treeId, List<BejelujorPushConflict> items})>?
      sub;
      unawaited(
        ref.read(bejelujorSyncEngineProvider.future).then((engine) {
          sub = engine.conflicts.listen((event) {
            if (event.treeId != treeId) return;
            conflictItems.value = event.items;
          });
        }),
      );
      return () => sub?.cancel();
    }, [treeId, isOnline]);

    // Poll rev server (bukan realtime): banner bila peer sudah push.
    useEffect(() {
      if (!isOnline) {
        remoteChanges.value = false;
        return null;
      }
      var cancelled = false;
      var seenLogged = false;

      Future<void> check() async {
        final engine = await ref.read(bejelujorSyncEngineProvider.future);
        if (cancelled || engine.isSyncing(treeId)) return;
        final ahead = await engine.hasRemoteChanges(treeId);
        if (cancelled) return;
        if (ahead && !remoteChanges.value && !seenLogged) {
          seenLogged = true;
          unawaited(
            AnalyticsService.instance.logBejelujorRemoteChangesSeen(
              treeId: treeId,
            ),
          );
        }
        remoteChanges.value = ahead;
      }

      unawaited(check());
      final timer = Timer.periodic(const Duration(seconds: 20), (_) {
        unawaited(check());
      });
      return () {
        cancelled = true;
        timer.cancel();
      };
    }, [treeId, isOnline]);

    final overlayDark = Theme.of(context).brightness == Brightness.dark;

    return FScaffold(
      childPad: false,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: graphAsync.when(
          skipLoadingOnReload: true,
          loading: () => Stack(
            fit: StackFit.expand,
            children: [
              Center(child: _BejelujorTreeLoading()),
              BejelujorTreeOverlayBar(
                title: l10n.bejelujorHubTitle,
                showTitle: true,
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/bejelujor'),
                onDelete: () => _confirmDeleteTree(context, ref),
                onShare: () => _exportGedcom(context, ref),
              ),
            ],
          ),
          error: (e, _) => Stack(
            fit: StackFit.expand,
            children: [
              Center(child: Text(safeErrorText(e))),
              BejelujorTreeOverlayBar(
                title: l10n.bejelujorHubTitle,
                showTitle: true,
                onBack: () =>
                    context.canPop() ? context.pop() : context.go('/bejelujor'),
                onDelete: () => _confirmDeleteTree(context, ref),
                onShare: () => _exportGedcom(context, ref),
                onImport: () => _importGedcom(context, ref),
              ),
            ],
          ),
          data: (graph) {
            final canvasSelected = tab.value == 0;
            final listTop = BejelujorTreeOverlayBar.totalHeight(context);
            final health = scoreBejelujorDataHealth(graph);

            return Stack(
              fit: StackFit.expand,
              children: [
                IndexedStack(
                  index: tab.value,
                  children: [
                    IgnorePointer(
                      ignoring: tab.value != 0,
                      child: BejelujorTreeCanvasTab(
                        treeId: treeId,
                        graph: graph,
                        onCanvasSelectionChanged: (id) =>
                            canvasSelectedPersonId.value = id,
                        focusPersonRequest: focusPersonRequest,
                        onPersonAddRelation: (p) =>
                            _addRelationFromCanvas(context, ref, graph, p),
                        onPersonEdit: (p) =>
                            _editPersonFromCanvas(context, ref, graph, p),
                        onPersonDelete: (p) =>
                            _deletePersonFromCanvas(context, ref, graph, p),
                        onPersonSetFocal: (p) => _setFocalFromCanvas(
                          context,
                          ref,
                          p,
                          focusPersonRequest: focusPersonRequest,
                        ),
                        onPersonMore: (p) =>
                            _openPersonMoreFromCanvas(context, ref, graph, p),
                      ),
                    ),
                    IgnorePointer(
                      ignoring: tab.value != 1,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(12, listTop + 6, 12, 72),
                        child: BejelujorPersonListTab(
                          treeId: treeId,
                          graph: graph,
                          searchController: searchController,
                          searchFocusNode: listSearchFocus,
                          onDeleted: () => _onGraphChanged(ref),
                          onPersonPress: (person) {
                            tab.value = 0;
                            unawaited(
                              _setFocalFromCanvas(
                                context,
                                ref,
                                person,
                                focusPersonRequest: focusPersonRequest,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                BejelujorTreeOverlayBar(
                  title: graph.tree.title,
                  showTitle: !canvasSelected,
                  onPressTitle: () => _renameTree(context, ref, graph.tree),
                  focalPersonLabel: canvasSelected
                      ? _canvasOverlayPersonLabel(
                          graph,
                          l10n,
                          canvasSelectedPersonId.value,
                        )
                      : null,
                  onPressFocal: canvasSelected
                      ? () => _openFocalPicker(
                          context,
                          ref,
                          graph,
                          focusPersonRequest: focusPersonRequest,
                        )
                      : null,
                  onBack: () => context.canPop()
                      ? context.pop()
                      : context.go('/bejelujor'),
                  onDelete: () => _confirmDeleteTree(context, ref),
                  onShare: () => _exportGedcom(context, ref),
                  onImport: () => _importGedcom(context, ref),
                  onSyncNow: isOnline
                      ? () => unawaited(
                          _syncNowFromChip(context, ref, source: 'menu'),
                        )
                      : null,
                  onGallery: () =>
                      context.push(BejelujorRouter.galleryPath(treeId)),
                  onGoOnline: _canGoOnline(graph, ref)
                      ? () => startGoOnlineFlow(
                          context,
                          ref,
                          graph.tree.id,
                          entry: 'tree',
                        )
                      : null,
                  onGoOffline: _canGoOffline(graph, ref)
                      ? () => startGoOfflineFlow(
                          context,
                          ref,
                          graph.tree.id,
                          entry: 'tree',
                        )
                      : null,
                  onFork: () => startForkTreeFlow(context, ref, graph.tree),
                  onTransferOwnership: _canGoOffline(graph, ref)
                      ? () => unawaited(
                          startTransferOwnershipFlow(
                            context,
                            ref,
                            graph.tree.id,
                            entry: 'tree',
                          ),
                        )
                      : null,
                  onMembers:
                      graph.tree.storageMode == BejelujorStorageMode.online
                      ? () => context.push(
                          BejelujorRouter.membersPath(graph.tree.id),
                        )
                      : null,
                  healthScore: health.total,
                  onPressHealth: () => showBejelujorDataHealthSheet(
                    context: context,
                    report: health,
                  ),
                ),
                if (syncStatus.asData?.value case final status?)
                  Positioned(
                    top: listTop + 4,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: BejelujorSyncIndicator(
                        status: status,
                        onSyncNow: isOnline
                            ? () => unawaited(
                                _syncNowFromChip(context, ref, source: 'chip'),
                              )
                            : null,
                      ),
                    ),
                  ),
                if (remoteChanges.value)
                  Positioned(
                    top: listTop + 36,
                    left: 12,
                    right: 12,
                    child: Material(
                      type: MaterialType.transparency,
                      child: FTile(
                        title: Text(l10n.bejelujorRemoteChangesBanner),
                        subtitle: Text(l10n.bejelujorRemoteChangesHint),
                        onPress: () => unawaited(
                          _reloadRemoteChanges(
                            context,
                            ref,
                            remoteChanges,
                          ),
                        ),
                        suffix: FButton(
                          variant: FButtonVariant.outline,
                          onPress: () => unawaited(
                            _reloadRemoteChanges(
                              context,
                              ref,
                              remoteChanges,
                            ),
                          ),
                          child: Text(l10n.bejelujorRemoteChangesReload),
                        ),
                      ),
                    ),
                  ),
                if (conflictItems.value case final conflicts?)
                  Positioned(
                    top: listTop + (remoteChanges.value ? 108 : 36),
                    left: 12,
                    right: 12,
                    child: Material(
                      type: MaterialType.transparency,
                      child: FTile(
                        title: Text(
                          l10n.bejelujorConflictBanner(conflicts.length),
                        ),
                        subtitle: Text(l10n.bejelujorConflictBannerHint),
                        onPress: () async {
                          final first = conflicts.first;
                          final picked = await showBejelujorFieldDiffSheet(
                            context: context,
                            title: l10n.bejelujorConflictDiffTitle,
                            mine: first.mine,
                            theirs: first.theirs,
                            mineLabel: l10n.bejelujorDiffMine,
                            theirsLabel: l10n.bejelujorDiffTheirs,
                            syncEntity: first.entity,
                          );
                          if (picked == null || !context.mounted) return;
                          final fields = filterBejelujorSyncFields(
                            first.entity,
                            picked,
                          );
                          if (fields.isEmpty) return;
                          try {
                            final api = ref.read(bejelujorSyncApiProvider);
                            final engine = await ref.read(
                              bejelujorSyncEngineProvider.future,
                            );
                            final isLink = first.entity == 'family_child';
                            final parts = isLink
                                ? first.id.split('|')
                                : const <String>[];
                            await api.push(treeId, [
                              BejelujorSyncOp(
                                opId: Ulid().toString(),
                                entity: first.entity,
                                action: 'upsert',
                                id: isLink ? null : first.id,
                                familyId: isLink && parts.length == 2
                                    ? parts[0]
                                    : null,
                                personId: isLink && parts.length == 2
                                    ? parts[1]
                                    : null,
                                baseRev: first.rowRev,
                                fields: fields,
                              ),
                            ]);
                            await engine.pull(treeId);
                            conflictItems.value = null;
                            _onGraphChanged(ref);
                          } on BejelujorSyncException catch (e) {
                            if (context.mounted) {
                              await showAppErrorSheet(
                                context,
                                message: bejelujorSyncErrorMessage(l10n, e.code),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              await showAppErrorSheet(
                                context,
                                message: l10n.bejelujorSyncErrorGeneric,
                              );
                            }
                          }
                        },
                        suffix: IconButton(
                          onPressed: () => conflictItems.value = null,
                          icon: const Icon(FLucideIcons.x, size: 16),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: 12,
                  bottom: 0,
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: BejelujorTreeViewSwitcher(
                        onPressSearch: () {
                          if (tab.value == 1) {
                            listSearchFocus.requestFocus();
                            return;
                          }
                          unawaited(
                            showBejelujorPersonSearchSheet(
                              context: context,
                              graph: graph,
                              onPersonChosen: (person) {
                                tab.value = 0;
                                unawaited(
                                  _setFocalFromCanvas(
                                    context,
                                    ref,
                                    person,
                                    focusPersonRequest: focusPersonRequest,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                        canvasSelected: canvasSelected,
                        onSelectCanvas: () => tab.value = 0,
                        onSelectList: () => tab.value = 1,
                        searchSemanticsLabel: l10n.bejelujorSearchPersonTitle,
                        canvasSemanticsLabel: l10n.bejelujorTabCanvas,
                        listSemanticsLabel: l10n.bejelujorTabList,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _onGraphChanged(WidgetRef ref) {
    ref.invalidate(bejelujorGraphProvider(treeId));
  }

  Future<void> _syncNowFromChip(
    BuildContext context,
    WidgetRef ref, {
    required String source,
  }) async {
    final l10n = AppLocalizations.of(context);
    final engine = await ref.read(bejelujorSyncEngineProvider.future);
    // Tap ganda / bentrok dengan sync buka: sync yang jalan sudah cukup.
    if (engine.isSyncing(treeId)) return;
    unawaited(
      AnalyticsService.instance.logBejelujorSyncManual(
        treeId: treeId,
        source: source,
      ),
    );
    final report = await engine.syncNowReport(treeId);
    if (!context.mounted) return;
    if (report.code case final code?) {
      await showAppErrorSheet(
        context,
        message: bejelujorSyncErrorMessage(l10n, code),
      );
      return;
    }
    _applySyncReport(context, ref, report);
  }

  /// Sync sukses: muat ulang graf bila cache berubah. Kalau akses silsilah
  /// dicabut (cache dihapus engine), kembali ke hub, bukan layar error.
  void _applySyncReport(
    BuildContext context,
    WidgetRef ref,
    ({String? code, bool changed, bool gone}) report,
  ) {
    if (report.gone) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).bejelujorTreeAccessLost),
      );
      context.go('/bejelujor');
      return;
    }
    if (report.changed) ref.invalidate(bejelujorGraphProvider(treeId));
  }

  Future<void> _reloadRemoteChanges(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<bool> remoteChanges,
  ) async {
    final l10n = AppLocalizations.of(context);
    unawaited(
      AnalyticsService.instance.logBejelujorRemoteReload(treeId: treeId),
    );
    final engine = await ref.read(bejelujorSyncEngineProvider.future);
    final report = await engine.syncNowReport(treeId);
    if (!context.mounted) return;
    if (report.code case final code?) {
      await showAppErrorSheet(
        context,
        message: bejelujorSyncErrorMessage(l10n, code),
      );
      return;
    }
    remoteChanges.value = false;
    _applySyncReport(context, ref, report);
  }

  Future<void> _editPersonFromCanvas(
    BuildContext context,
    WidgetRef ref,
    BejelujorGraphSnapshot graph,
    BejelujorPerson person,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      enableDrag: true,
      builder: (ctx) {
        final height = MediaQuery.sizeOf(ctx).height;
        final topLimit = BejelujorTreeOverlayBar.totalHeight(ctx);
        final maxFraction = ((height - topLimit) / height).clamp(0.5, 0.95);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: maxFraction,
          minChildSize: 0.35,
          maxChildSize: maxFraction,
          builder: (sheetCtx, scrollController) => BejelujorPersonSheet(
            treeId: treeId,
            person: person,
            graph: graph,
            allPersons: graph.persons,
            primaryPhotoPath: graph.primaryPhotoByPersonId[person.id],
            birthEvent: graph.personEvent(person.id, BejelujorEventType.birth),
            deathEvent: graph.personEvent(person.id, BejelujorEventType.death),
            spouses: graph.spousesOf(person.id),
            marriages: graph.marriagesOf(person.id),
            contacts: graph.contactsOf(person.id),
            appellations: graph.appellationsOf(person.id),
            personTitles: graph.personTitlesOf(person.id),
            personClans: graph.personClansOf(person.id),
            onChanged: () => _onGraphChanged(ref),
            scrollController: scrollController,
          ),
        );
      },
    );
  }

  Future<void> _openPersonMoreFromCanvas(
    BuildContext context,
    WidgetRef ref,
    BejelujorGraphSnapshot graph,
    BejelujorPerson person,
  ) async {
    await showBejelujorPersonMenu(
      context,
      ref,
      treeId: treeId,
      graph: graph,
      person: person,
      onGraphChanged: () => _onGraphChanged(ref),
    );
  }

  Future<void> _addRelationFromCanvas(
    BuildContext context,
    WidgetRef ref,
    BejelujorGraphSnapshot graph,
    BejelujorPerson person,
  ) async {
    await openBejelujorAddRelation(
      context,
      ref,
      treeId: treeId,
      from: person,
      allPersons: graph.persons,
      onChanged: () => _onGraphChanged(ref),
    );
  }

  String? _canvasOverlayPersonLabel(
    BejelujorGraphSnapshot graph,
    AppLocalizations l10n,
    String? selectedPersonId,
  ) {
    if (selectedPersonId != null) {
      final selected = graph.personById(selectedPersonId);
      if (selected != null) {
        return selected.displayLabel(l10n.bejelujorPersonUnknown);
      }
    }
    return _focalPersonLabel(graph, l10n);
  }

  String? _focalPersonLabel(
    BejelujorGraphSnapshot graph,
    AppLocalizations l10n,
  ) {
    final focalId = graph.tree.focalPersonId ?? graph.persons.firstOrNull?.id;
    if (focalId == null) return null;
    final person = graph.personById(focalId);
    if (person == null) return null;
    return l10n.bejelujorFocalPersonChip(
      person.displayLabel(l10n.bejelujorPersonUnknown),
    );
  }

  Future<void> _openFocalPicker(
    BuildContext context,
    WidgetRef ref,
    BejelujorGraphSnapshot graph, {
    required ValueNotifier<String?> focusPersonRequest,
  }) async {
    final l10n = AppLocalizations.of(context);
    await showBejelujorPersonSearchSheet(
      context: context,
      graph: graph,
      onPersonChosen: (person) async {
        if (!context.mounted) return;
        await _setFocalFromCanvas(
          context,
          ref,
          person,
          focusPersonRequest: focusPersonRequest,
        );
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(
              l10n.bejelujorFocalPersonChip(
                person.displayLabel(l10n.bejelujorPersonUnknown),
              ),
            ),
          );
        }
      },
    );
  }

  Future<void> _setFocalFromCanvas(
    BuildContext context,
    WidgetRef ref,
    BejelujorPerson person, {
    ValueNotifier<String?>? focusPersonRequest,
  }) async {
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    await repo.setFocalPerson(treeId, person.id);
    _onGraphChanged(ref);
    focusPersonRequest?.value = person.id;
  }

  Future<void> _deletePersonFromCanvas(
    BuildContext context,
    WidgetRef ref,
    BejelujorGraphSnapshot graph,
    BejelujorPerson person,
  ) async {
    final deleted = await confirmBejelujorDeletePerson(
      context,
      ref,
      treeId: treeId,
      graph: graph,
      person: person,
    );
    if (deleted) _onGraphChanged(ref);
  }

  Future<void> _confirmDeleteTree(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final graph = ref.read(bejelujorGraphProvider(treeId)).asData?.value;
    final online = graph?.tree.storageMode == BejelujorStorageMode.online;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: MediaQuery.of(sheetContext).viewInsets,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FTileGroup(
                  children: [
                    FTile(
                      title: Text(l10n.bejelujorDeleteTreeTitle),
                      subtitle: Text(
                        online
                            ? l10n.bejelujorDeleteTreeOnlineBody
                            : l10n.bejelujorDeleteTreeBody,
                      ),
                    ),
                    FTile(
                      title: const SizedBox.shrink(),
                      suffix: FButton(
                        variant: FButtonVariant.destructive,
                        onPress: () => Navigator.pop(sheetContext, true),
                        child: Text(l10n.bejelujorDeleteTreeConfirm),
                      ),
                    ),
                    FTile(
                      title: const SizedBox.shrink(),
                      suffix: FButton(
                        onPress: () => Navigator.pop(sheetContext, false),
                        child: Text(l10n.bejelujorCancel),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (ok != true || !context.mounted) return;
    try {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      final auth = await ref.read(authStatusProvider.future);
      if (online) {
        try {
          await ref.read(bejelujorSyncApiProvider).deleteTree(treeId);
        } on BejelujorSyncException catch (e) {
          if (e.code != 'TREE_NOT_FOUND') rethrow;
        }
      }
      await repo.deleteTree(treeId, ownerUserId: bejelujorOwnerUserId(auth));
      ref.invalidate(bejelujorTreesProvider);
      if (context.mounted) {
        context.go('/bejelujor');
      }
    } catch (e) {
      if (context.mounted) {
        final message = e is BejelujorSyncException
            ? bejelujorSyncErrorMessage(l10n, e.code)
            : l10n.bejelujorSyncErrorGeneric;
        await showAppErrorSheet(context, message: message);
      }
    }
  }

  Future<void> _renameTree(
    BuildContext context,
    WidgetRef ref,
    BejelujorTree tree,
  ) async {
    final title = await showBejelujorRenameTreeSheet(
      context,
      initialTitle: tree.title,
    );
    if (title == null || title == tree.title || !context.mounted) return;
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    await repo.updateTreeTitle(treeId, title);
    ref.invalidate(bejelujorTreesProvider);
    _onGraphChanged(ref);
    if (tree.storageMode == BejelujorStorageMode.online) {
      final engine = await ref.read(bejelujorSyncEngineProvider.future);
      engine.scheduleFlush(treeId);
    }
    unawaited(
      AnalyticsService.instance.logBejelujorTreeRename(
        storageMode: tree.storageMode.name,
        entry: 'tree',
      ),
    );
  }

  /// Tombol "Jadikan online" hanya untuk silsilah lokal milik akun yang login.
  bool _canGoOnline(BejelujorGraphSnapshot graph, WidgetRef ref) {
    final isAuth = ref.watch(authStatusProvider).asData?.value.isAuth ?? false;
    return isAuth && graph.tree.storageMode == BejelujorStorageMode.local;
  }

  /// Cloud → lokal: hanya owner Mode Cloud.
  bool _canGoOffline(BejelujorGraphSnapshot graph, WidgetRef ref) {
    final isAuth = ref.watch(authStatusProvider).asData?.value.isAuth ?? false;
    if (!isAuth || graph.tree.storageMode != BejelujorStorageMode.online) {
      return false;
    }
    return graph.tree.myRole == 'owner';
  }

  Future<void> _importGedcom(BuildContext context, WidgetRef ref) async {
    final format = await showBejelujorTransferFormatSheet(
      context: context,
      isImport: true,
    );
    if (format == null || !context.mounted) return;
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    final auth = await ref.read(authStatusProvider.future);
    if (!context.mounted) return;
    final result = await importGedcomFromPicker(
      context: context,
      repo: repo,
      ownerUserId: bejelujorOwnerUserId(auth),
      intoTreeId: treeId,
      currentTreeTitle: ref
          .read(bejelujorGraphProvider(treeId))
          .asData
          ?.value
          .tree
          .title,
      existingTrees: ref.read(bejelujorTreesProvider).asData?.value ?? const [],
    );
    if (result == null || !context.mounted) return;
    ref.invalidate(bejelujorGraphProvider(treeId));
    ref.invalidate(bejelujorTreesProvider);
  }

  Future<void> _exportGedcom(BuildContext context, WidgetRef ref) async {
    final includeLiving = await showBejelujorExportLivingSheet(
      context: context,
    );
    if (includeLiving == null || !context.mounted) return;
    final format = await showBejelujorTransferFormatSheet(
      context: context,
      isImport: false,
    );
    if (format == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      final auth = await ref.read(authStatusProvider.future);
      final tree = await repo.getTree(treeId);
      final fileName = bejelujorGedcomShareFileName(
        treeTitle: tree?.title ?? '',
        username: auth.username,
        format: format,
      );
      final exported = await repo.exportTransfer(
        treeId,
        ownerUserId: bejelujorOwnerUserId(auth),
        format: format,
        includeLiving: includeLiving,
        fileName: fileName,
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${exported.fileName}');
      await file.writeAsString(exported.body);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: exported.mimeType)],
          subject: l10n.bejelujorExportGedcom,
        ),
      );
      if (context.mounted) {
        showFToast(context: context, title: Text(l10n.bejelujorExportSuccess));
      }
    } catch (e, stack) {
      final message = unexpectedErrorText(e, stack);
      if (context.mounted) {
        await showAppErrorSheet(context, message: message);
      }
    }
  }
}

String bejelujorSyncErrorMessage(AppLocalizations l10n, String code) =>
    switch (code) {
      'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
      'VALIDATION_ERROR' => l10n.bejelujorSyncErrorValidation,
      'REV_CONFLICT' => l10n.bejelujorSyncErrorRevConflict,
      'FORBIDDEN_ROLE' => l10n.bejelujorSyncErrorForbiddenRole,
      _ => l10n.bejelujorSyncErrorGeneric,
    };

class _BejelujorTreeLoading extends StatelessWidget {
  const _BejelujorTreeLoading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const FCircularProgress(),
          const SizedBox(height: 12),
          Text(
            l10n.bejelujorTreeLoading,
            textAlign: TextAlign.center,
            style: context.theme.typography.body.sm,
          ),
        ],
      ),
    );
  }
}
