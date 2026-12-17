import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../bejelujor_router.dart';
import '../../application/bejelujor_rehydrate_remote.dart';
import '../bejelujor_gedcom_import.dart';
import '../bejelujor_transfer_format_sheet.dart';
import '../widgets/bejelujor_create_tree_sheet.dart';
import '../widgets/bejelujor_fork_flow.dart';
import '../widgets/bejelujor_go_offline_flow.dart';
import '../widgets/bejelujor_go_online_flow.dart';
import '../widgets/bejelujor_rename_tree_sheet.dart';
import '../widgets/bejelujor_storage_mode_sheet.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_storage_mode.dart';

const _bejelujorHeroAsset = 'assets/images/bejelujor/hero.webp';

/// Restore silsilah online yang hilang dari cache lokal. 0 = tidak ada yang baru.
Future<int> _rehydrateHubTrees(WidgetRef ref) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!auth.isAuth) return 0;
  final repo = await ref.read(bejelujorRepositoryProvider.future);
  final engine = await ref.read(bejelujorSyncEngineProvider.future);
  final api = ref.read(bejelujorSyncApiProvider);
  final restored = await rehydrateRemoteBejelujorTrees(
    repo: repo,
    api: api,
    engine: engine,
    ownerUserId: bejelujorOwnerUserId(auth),
  );
  if (restored > 0) {
    unawaited(
      AnalyticsService.instance.logBejelujorTreesRehydrate(
        restoredCount: restored,
      ),
    );
  }
  return restored;
}

class BejelujorHubPage extends HookConsumerWidget {
  const BejelujorHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(AnalyticsService.instance.logBejelujorHubOpen());
      return null;
    }, const []);

    final authAsync = ref.watch(authStatusProvider);
    final isAuth = authAsync.asData?.value.isAuth ?? false;
    final pendingCount = useState<int?>(null);
    useEffect(() {
      if (!isAuth) {
        pendingCount.value = 0;
        return null;
      }
      var cancelled = false;
      () async {
        try {
          final list =
              await ref.read(bejelujorSyncApiProvider).listPendingInvites();
          if (!cancelled) pendingCount.value = list.length;
        } catch (_) {
          // Tetap tampilkan entry; count null = belum diketahui / gagal.
          if (!cancelled) pendingCount.value = null;
        }
        if (cancelled || !context.mounted) return;
        final restored = await _rehydrateHubTrees(ref);
        if (cancelled || !context.mounted) return;
        if (restored > 0) {
          ref.invalidate(bejelujorTreesProvider);
          showFToast(
            context: context,
            title: Text(
              AppLocalizations.of(context).bejelujorHubRehydratedCount(restored),
            ),
          );
        }
      }();
      return () => cancelled = true;
    }, [isAuth]);

    final l10n = AppLocalizations.of(context);
    final treesAsync = ref.watch(bejelujorTreesProvider);
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    Widget scrollBody(Widget body) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: ProfileBarClearanceHeader(height: barOffset),
          ),
          SliverToBoxAdapter(
            child: OverlapAboveBox(
              overlap: barOffset,
              child: CoverHero(
                asset: _bejelujorHeroAsset,
                title: l10n.bejelujorHubTitle,
                subtitle: l10n.exploreCategoryBejelujorSubtitle,
                semanticLabel: l10n.bejelujorHeroSemantics,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            sliver: SliverToBoxAdapter(
              child: Text(
                l10n.bejelujorDataLocalNotice,
                style: context.theme.typography.body.sm.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
            ),
          ),
          if (isAuth)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              sliver: SliverToBoxAdapter(
                child: FTileGroup(
                  children: [
                    FTile(
                      title: Text(l10n.bejelujorPendingInvitesHubEntry),
                      subtitle: Text(
                        (pendingCount.value ?? 0) > 0
                            ? l10n.bejelujorMembersInvitePickConfirm(
                                pendingCount.value!,
                              )
                            : l10n.bejelujorPendingInvitesEmpty,
                      ),
                      prefix: const Icon(FLucideIcons.mail, size: 18),
                      suffix: FBadge(
                        variant: (pendingCount.value ?? 0) > 0
                            ? FBadgeVariant.primary
                            : FBadgeVariant.secondary,
                        child: Text('${pendingCount.value ?? 0}'),
                      ),
                      onPress: () =>
                          context.push(BejelujorRouter.pendingInvites.path),
                    ),
                  ],
                ),
              ),
            ),
          body,
          const SliverPadding(padding: EdgeInsets.only(bottom: 16)),
        ],
      );
    }

    return FScaffold(
      childPad: false,
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FButton(
                variant: FButtonVariant.outline,
                onPress: () => _importGedcom(context, ref),
                child: Text(l10n.bejelujorImportGedcom),
              ),
              const Gap(8),
              FButton(
                onPress: () => _openCreateTreeSheet(context, ref),
                child: Text(l10n.bejelujorNewTree),
              ),
            ],
          ),
        ),
      ),
      child: ProfileHeroShell(
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go('/explore'),
        backLabel: l10n.commonBack,
        coverHeight: ProfileIdentityHeader.coverHeightOf(
          ProfileHeaderVariant.compact,
          MediaQuery.sizeOf(context).width,
        ),
        title: l10n.bejelujorHubTitle,
        compactActions: true,
        scrollView: RefreshIndicator(
          onRefresh: () async {
            try {
              final auth = await ref.read(authStatusProvider.future);
              if (auth.isAuth) {
                final list = await ref
                    .read(bejelujorSyncApiProvider)
                    .listPendingInvites();
                pendingCount.value = list.length;
                final restored = await _rehydrateHubTrees(ref);
                if (restored > 0 && context.mounted) {
                  showFToast(
                    context: context,
                    title: Text(l10n.bejelujorHubRehydratedCount(restored)),
                  );
                }
              } else {
                pendingCount.value = 0;
              }
            } catch (_) {
              // Biarkan count sebelumnya; entry tetap tampil.
            }
            ref.invalidate(bejelujorTreesProvider);
            await ref.read(bejelujorTreesProvider.future);
          },
          child: treesAsync.when(
            loading: () => scrollBody(
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverToBoxAdapter(
                  child: _BejelujorTreeListSkeleton(l10n: l10n),
                ),
              ),
            ),
            error: (e, _) => scrollBody(
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(e.toString())),
              ),
            ),
            data: (trees) => scrollBody(
              trees.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text(l10n.bejelujorEmptyTrees)),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      sliver: SliverToBoxAdapter(
                        child: FTileGroup(
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (final item in trees)
                              BejelujorTreeListTile(
                                item: item,
                                l10n: l10n,
                                onDelete: () =>
                                    _confirmDeleteTree(context, ref, item),
                                onFork: () => startForkTreeFlow(
                                  context,
                                  ref,
                                  item.tree,
                                ),
                                onRename: _canRenameHubTree(item)
                                    ? () => unawaited(
                                        _renameHubTree(
                                          context,
                                          ref,
                                          item.tree,
                                        ),
                                      )
                                    : null,
                                onGoOnline:
                                    item.tree.storageMode ==
                                            BejelujorStorageMode.local &&
                                        isAuth
                                    ? () => unawaited(
                                        startGoOnlineFlow(
                                          context,
                                          ref,
                                          item.tree.id,
                                          entry: 'hub',
                                        ),
                                      )
                                    : null,
                                onGoOffline:
                                    item.tree.storageMode ==
                                            BejelujorStorageMode.online &&
                                        item.tree.myRole == 'owner'
                                    ? () => unawaited(
                                        startGoOfflineFlow(
                                          context,
                                          ref,
                                          item.tree.id,
                                          entry: 'hub',
                                        ),
                                      )
                                    : null,
                              ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openCreateTreeSheet(BuildContext context, WidgetRef ref) async {
    final auth = await ref.read(authStatusProvider.future);
    if (!context.mounted) return;
    final storageMode = await showBejelujorStorageModeSheet(
      context,
      loggedIn: auth.isAuth,
    );
    if (storageMode == null || !context.mounted) return;
    final draft = await showBejelujorCreateTreeSheet(context);
    if (draft == null || !context.mounted) return;
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    // Selalu dibuat lokal dulu. Online = naik lewat alur jadikan online.
    final tree = await repo.createTree(
      title: draft.title,
      firstPersonName: draft.firstPersonName,
      firstPersonSex: draft.firstPersonSex,
      ownerUserId: bejelujorOwnerUserId(auth),
    );
    ref.invalidate(bejelujorTreesProvider);
    if (storageMode == BejelujorStorageMode.online && context.mounted) {
      // Gagal tetap membiarkan silsilah lokal; tree page dibuka seperti biasa.
      await startGoOnlineFlow(context, ref, tree.id, entry: 'create');
    }
    if (context.mounted) {
      context.push(BejelujorRouter.treePath(tree.id));
    }
  }

  Future<void> _confirmDeleteTree(
    BuildContext context,
    WidgetRef ref,
    BejelujorTreeSummary item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final online = item.tree.storageMode == BejelujorStorageMode.online;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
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
                    title: Text(l10n.bejelujorDeleteTreeTitle),
                    subtitle: Text(
                      online
                          ? l10n.bejelujorDeleteTreeOnlineBody
                          : l10n.bejelujorDeleteTreeBody,
                    ),
                  ),
                ],
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.pop(sheetContext, true),
                child: Text(l10n.bejelujorDeleteTreeConfirm),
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
    if (ok != true || !context.mounted) return;
    try {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      final auth = await ref.read(authStatusProvider.future);
      if (online) {
        try {
          await ref.read(bejelujorSyncApiProvider).deleteTree(item.tree.id);
        } on BejelujorSyncException catch (e) {
          if (e.code != 'TREE_NOT_FOUND') rethrow;
        }
      }
      await repo.deleteTree(
        item.tree.id,
        ownerUserId: bejelujorOwnerUserId(auth),
      );
      ref.invalidate(bejelujorTreesProvider);
      if (context.mounted) {
        showFToast(
          context: context,
          title: Text(l10n.bejelujorDeleteTreeDone),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final message = e is BejelujorSyncException
            ? switch (e.code) {
                'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
                _ => e.toString(),
              }
            : e.toString();
        showAppErrorSheet(context, message: message);
      }
    }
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
    final trees = await ref.read(bejelujorTreesProvider.future);
    if (!context.mounted) return;
    final result = await importGedcomFromPicker(
      context: context,
      repo: repo,
      ownerUserId: bejelujorOwnerUserId(auth),
      existingTrees: trees,
    );
    if (result == null || !context.mounted) return;
    ref.invalidate(bejelujorTreesProvider);
    context.push(BejelujorRouter.treePath(result.treeId));
  }
}

class _BejelujorTreeListSkeleton extends StatelessWidget {
  const _BejelujorTreeListSkeleton({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final muted = context.theme.colors.muted;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SkeletonizerConfig(
      data: SkeletonizerConfigData(
        effectResolver: (brightness) => ShimmerEffect(
          baseColor: isDark
              ? muted.withValues(alpha: 0.35)
              : const Color(0xFFE7E7EA),
          highlightColor: isDark
              ? muted.withValues(alpha: 0.55)
              : const Color(0xFFF4F4F5),
          duration: const Duration(milliseconds: 1500),
        ),
      ),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: FTileGroup(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < 4; i++)
                _BejelujorTreeSkeletonTile(l10n: l10n),
            ],
          ),
        ),
      ),
    );
  }
}

class _BejelujorTreeSkeletonTile extends StatelessWidget with FTileMixin {
  const _BejelujorTreeSkeletonTile({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return FTile(
      title: Text(l10n.bejelujorTreeSkeletonTitle),
      subtitle: Text(l10n.bejelujorTreeSkeletonMeta),
      prefix: Icon(
        FLucideIcons.smartphone,
        size: 18,
        color: theme.colors.mutedForeground,
      ),
    );
  }
}

bool _canRenameHubTree(BejelujorTreeSummary item) {
  if (item.tree.storageMode == BejelujorStorageMode.local) return true;
  return item.tree.myRole == 'owner';
}

Future<void> _renameHubTree(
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
  await repo.updateTreeTitle(tree.id, title);
  ref.invalidate(bejelujorTreesProvider);
  if (tree.storageMode == BejelujorStorageMode.online) {
    final engine = await ref.read(bejelujorSyncEngineProvider.future);
    engine.scheduleFlush(tree.id);
  }
  unawaited(
    AnalyticsService.instance.logBejelujorTreeRename(
      storageMode: tree.storageMode.name,
      entry: 'hub',
    ),
  );
}

/// Baris daftar silsilah: zona hapus sibling di luar [FTile] supaya tidak
/// collision dengan tap buka detail. Hit hapus = seluruh kolom kanan.
@visibleForTesting
class BejelujorTreeListTile extends StatelessWidget with FTileMixin {
  const BejelujorTreeListTile({
    required this.item,
    required this.l10n,
    required this.onDelete,
    required this.onFork,
    this.onRename,
    this.onGoOnline,
    this.onGoOffline,
    super.key,
  });

  final BejelujorTreeSummary item;
  final AppLocalizations l10n;
  final VoidCallback onDelete;
  final VoidCallback onFork;
  final VoidCallback? onRename;
  final VoidCallback? onGoOnline;
  final VoidCallback? onGoOffline;

  static const deleteColumnWidth = 56.0;
  static const deleteColumnKey = Key('bejelujor-tree-delete-column');

  Future<void> _showActions(BuildContext context) async {
    // Pop dulu, baru aksi setelah sheet tertutup (hindari barrier hang).
    var handled = false;
    final action = await showModalBottomSheet<_HubTreeAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        void choose(_HubTreeAction next) {
          if (handled) return;
          handled = true;
          Navigator.pop(sheetContext, next);
        }

        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  if (onRename != null)
                    FTile(
                      title: Text(l10n.bejelujorRenameTreeTitle),
                      prefix: const Icon(FLucideIcons.pencil, size: 18),
                      onPress: () => choose(_HubTreeAction.rename),
                    ),
                  if (onGoOnline != null)
                    FTile(
                      title: Text(l10n.bejelujorGoOnlineTooltip),
                      prefix: const Icon(FLucideIcons.cloudUpload, size: 18),
                      onPress: () => choose(_HubTreeAction.goOnline),
                    ),
                  if (onGoOffline != null)
                    FTile(
                      title: Text(l10n.bejelujorGoOfflineTooltip),
                      prefix: const Icon(FLucideIcons.cloudOff, size: 18),
                      onPress: () => choose(_HubTreeAction.goOffline),
                    ),
                  FTile(
                    title: Text(l10n.bejelujorForkTooltip),
                    prefix: const Icon(FLucideIcons.copy, size: 18),
                    onPress: () => choose(_HubTreeAction.fork),
                  ),
                  FTile(
                    title: Text(l10n.bejelujorDeleteTreeConfirm),
                    prefix: Icon(
                      FLucideIcons.trash2,
                      size: 18,
                      color: context.theme.colors.destructive,
                    ),
                    onPress: () => choose(_HubTreeAction.delete),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case _HubTreeAction.rename:
        onRename?.call();
      case _HubTreeAction.goOnline:
        onGoOnline?.call();
      case _HubTreeAction.goOffline:
        onGoOffline?.call();
      case _HubTreeAction.fork:
        onFork();
      case _HubTreeAction.delete:
        onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final updated = formatDateTimeIso(item.tree.updatedAt);
    final cloud = item.tree.storageMode == BejelujorStorageMode.online;
    final modeLabel = cloud
        ? l10n.bejelujorStorageModeOnline
        : l10n.bejelujorStorageModeLocal;
    // Stack: FTile dipangkas di kanan supaya hit box detail tidak
    // menutupi kolom hapus. Kolom hapus Positioned penuh tinggi baris.
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: deleteColumnWidth),
          child: FTile(
            title: Text(item.tree.title),
            subtitle: Text(
              '$modeLabel\n${l10n.bejelujorTreeMeta(updated.isEmpty ? '-' : updated, item.personCount)}',
            ),
            prefix: Icon(
              cloud ? FLucideIcons.cloud : FLucideIcons.smartphone,
              size: 18,
              color: theme.colors.mutedForeground,
            ),
            onPress: () =>
                context.push(BejelujorRouter.treePath(item.tree.id)),
            onLongPress: () => _showActions(context),
          ),
        ),
        PositionedDirectional(
          end: 0,
          top: 0,
          bottom: 0,
          width: deleteColumnWidth,
          child: DecoratedBox(
            key: deleteColumnKey,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: theme.colors.border.withValues(alpha: 0.7),
                ),
              ),
            ),
            child: FTappable(
              behavior: HitTestBehavior.opaque,
              semanticsLabel: l10n.bejelujorDeleteTreeConfirm,
              onPress: onDelete,
              child: Center(
                child: Icon(
                  FLucideIcons.trash2,
                  size: 20,
                  color: theme.colors.destructive,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _HubTreeAction { rename, goOnline, goOffline, fork, delete }
