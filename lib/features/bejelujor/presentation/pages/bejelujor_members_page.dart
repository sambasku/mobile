import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../domain/bejelujor_storage_mode.dart';

/// Daftar anggota silsilah online + buat undangan (owner).
class BejelujorMembersPage extends ConsumerStatefulWidget {
  const BejelujorMembersPage({super.key, required this.treeId});

  final String treeId;

  @override
  ConsumerState<BejelujorMembersPage> createState() =>
      _BejelujorMembersPageState();
}

class _BejelujorMembersPageState extends ConsumerState<BejelujorMembersPage> {
  List<BejelujorTreeMember>? _members;
  Object? _error;
  var _loading = true;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final members = await api.listMembers(widget.treeId);
      if (!mounted) return;
      setState(() {
        _members = members;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _createInvite(String role) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final invite = await api.createInvite(treeId: widget.treeId, role: role);
      if (!mounted) return;
      await SharePlus.instance.share(ShareParams(text: invite.url));
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.bejelujorMembersInviteCreated),
      );
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: _inviteError(l10n, e.code),
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.bejelujorMembersErrorGeneric,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _createPublicShare() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final share = await api.createPublicShare(treeId: widget.treeId);
      if (!mounted) return;
      await SharePlus.instance.share(ShareParams(text: share.url));
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.bejelujorPublicShareCreated),
      );
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: _inviteError(l10n, e.code),
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.bejelujorPublicShareFailed,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _revoke(BejelujorTreeMember member) async {
    final l10n = AppLocalizations.of(context);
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
                    title: Text(l10n.bejelujorMembersRevokeTitle),
                    subtitle: Text(l10n.bejelujorMembersRevokeBody),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: () => Navigator.pop(sheetContext, true),
                      child: Text(l10n.bejelujorMembersRevokeConfirm),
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
        );
      },
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(bejelujorSyncApiProvider)
          .revokeMember(treeId: widget.treeId, userId: member.userId);
      await _reload();
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: _inviteError(l10n, e.code),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final graphAsync = ref.watch(bejelujorGraphProvider(widget.treeId));
    final tree = graphAsync.asData?.value.tree;
    final isOwner = tree?.myRole == 'owner';
    final isOnline = tree?.storageMode == BejelujorStorageMode.online;

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.bejelujorMembersTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go(BejelujorRouter.treePath(widget.treeId)),
          ),
        ],
      ),
      child: !isOnline
          ? Center(child: Text(l10n.bejelujorMembersOfflineOnly))
          : _loading
          ? const Center(child: FCircularProgress())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.bejelujorMembersErrorGeneric),
                    const Gap(12),
                    FButton(
                      onPress: _busy ? null : _reload,
                      child: Text(l10n.errorSheetRetry),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                if (isOwner) ...[
                  Text(
                    l10n.bejelujorMembersInviteSection,
                    style: context.theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(8),
                  FButton(
                    onPress: _busy ? null : () => _createInvite('editor'),
                    prefix: _busy
                        ? const FCircularProgress(size: .sm)
                        : const Icon(FLucideIcons.userPlus, size: 16),
                    child: Text(l10n.bejelujorMembersInviteEditor),
                  ),
                  const Gap(8),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: _busy ? null : () => _createInvite('viewer'),
                    child: Text(l10n.bejelujorMembersInviteViewer),
                  ),
                  const Gap(8),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: _busy ? null : _createPublicShare,
                    child: Text(l10n.bejelujorPublicShareAction),
                  ),
                  const Gap(16),
                ],
                Text(
                  l10n.bejelujorMembersListSection,
                  style: context.theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(8),
                FTileGroup(
                  children: [
                    for (final m in _members ?? const <BejelujorTreeMember>[])
                      FTile(
                        title: Text(_roleLabel(l10n, m.role)),
                        subtitle: Text(m.userId),
                        suffix: isOwner && m.role != 'owner'
                            ? IconButton(
                                tooltip: l10n.bejelujorMembersRevokeConfirm,
                                onPressed: _busy ? null : () => _revoke(m),
                                icon: Icon(
                                  FLucideIcons.userMinus,
                                  size: 18,
                                  color: context.theme.colors.destructive,
                                ),
                              )
                            : null,
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

String _roleLabel(AppLocalizations l10n, String role) => switch (role) {
  'owner' => l10n.bejelujorMembersRoleOwner,
  'editor' => l10n.bejelujorMembersRoleEditor,
  'viewer' => l10n.bejelujorMembersRoleViewer,
  _ => role,
};

String _inviteError(AppLocalizations l10n, String code) => switch (code) {
  'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
  'FORBIDDEN_ROLE' => l10n.bejelujorMembersErrorForbidden,
  'INVITE_EXPIRED' => l10n.bejelujorMembersInviteExpired,
  'INVITE_NOT_FOUND' => l10n.bejelujorMembersInviteMissing,
  _ => l10n.bejelujorMembersErrorGeneric,
};
