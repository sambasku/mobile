import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../user_profile/domain/entities/public_profile.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../domain/bejelujor_storage_mode.dart';
import '../widgets/bejelujor_invite_user_sheet.dart';
import '../widgets/bejelujor_transfer_ownership_flow.dart';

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
  final List<MentionSuggestion> _inviteTargets = [];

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

  Future<void> _createLinkInvite(String role) async {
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

  Future<void> _openInvitePicker() async {
    final picked = await showBejelujorInviteUserSheet(
      context,
      initiallySelected: List.of(_inviteTargets),
      excludeUserIds: {
        for (final m in _members ?? const <BejelujorTreeMember>[]) m.userId,
      },
    );
    if (!mounted || picked == null) return;
    setState(() {
      _inviteTargets
        ..clear()
        ..addAll(picked);
    });
  }

  Future<void> _inviteSelected(String role) async {
    final l10n = AppLocalizations.of(context);
    if (_inviteTargets.isEmpty) {
      showFToast(
        context: context,
        title: Text(l10n.bejelujorMembersInviteUsernameEmpty),
      );
      return;
    }
    setState(() => _busy = true);
    final api = ref.read(bejelujorSyncApiProvider);
    var ok = 0;
    String? lastError;
    final remaining = <MentionSuggestion>[];
    for (final user in List.of(_inviteTargets)) {
      try {
        await api.createInvite(
          treeId: widget.treeId,
          role: role,
          username: user.username,
        );
        ok++;
        unawaited(
          AnalyticsService.instance.logBejelujorInviteUsername(
            treeId: widget.treeId,
          ),
        );
      } on BejelujorSyncException catch (e) {
        lastError = _inviteError(l10n, e.code);
        remaining.add(user);
      } catch (_) {
        lastError = l10n.bejelujorMembersErrorGeneric;
        remaining.add(user);
      }
    }
    if (!mounted) return;
    setState(() {
      _inviteTargets
        ..clear()
        ..addAll(remaining);
      _busy = false;
    });
    if (ok > 0) {
      showFToast(
        context: context,
        title: Text(l10n.bejelujorMembersInviteUsernameDoneCount(ok)),
      );
    }
    if (lastError != null && ok == 0) {
      await showAppErrorSheet(context, message: lastError);
    } else if (lastError != null && remaining.isNotEmpty) {
      await showAppErrorSheet(context, message: lastError);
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

  Future<void> _transferTo(BejelujorTreeMember member) async {
    await startTransferOwnershipFlow(
      context,
      ref,
      widget.treeId,
      preselectedUserId: member.userId,
      entry: 'member_row',
    );
    if (mounted) await _reload();
  }

  Future<void> _showMemberActions(BejelujorTreeMember member) async {
    final l10n = AppLocalizations.of(context);
    var handled = false;
    final action = await showModalBottomSheet<_MemberRowAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        void choose(_MemberRowAction next) {
          if (handled) return;
          handled = true;
          Navigator.pop(sheetContext, next);
        }

        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: FTileGroup(
            children: [
              FTile(
                title: Text(l10n.bejelujorMembersMakeOwnerAction),
                prefix: const Icon(FLucideIcons.userCog, size: 18),
                onPress: () => choose(_MemberRowAction.transfer),
              ),
              FTile(
                title: Text(l10n.bejelujorMembersRevokeConfirm),
                prefix: Icon(
                  FLucideIcons.userMinus,
                  size: 18,
                  color: context.theme.colors.destructive,
                ),
                onPress: () => choose(_MemberRowAction.revoke),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MemberRowAction.transfer:
        await _transferTo(member);
      case _MemberRowAction.revoke:
        await _revoke(member);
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
      childPad: true,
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
            )
          : ListView(
              // childPad sudah inset horizontal.
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
              children: [
                if (isOwner) ...[
                  FTileGroup(
                    label: Text(l10n.bejelujorMembersInviteByUsername),
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      FTile(
                        prefix: const Icon(FLucideIcons.search, size: 18),
                        title: Text(l10n.bejelujorMembersInvitePickAction),
                        subtitle: Text(
                          _inviteTargets.isEmpty
                              ? l10n.bejelujorMembersInvitePickPrompt
                              : l10n.bejelujorMembersInvitePickConfirm(
                                  _inviteTargets.length,
                                ),
                        ),
                        suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                        onPress: _busy ? null : _openInvitePicker,
                      ),
                    ],
                  ),
                  if (_inviteTargets.isNotEmpty) ...[
                    const Gap(8),
                    // Pill FBadge sama chip kategori feed beranda.
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final u in _inviteTargets)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _busy
                                ? null
                                : () => setState(() {
                                    _inviteTargets.removeWhere(
                                      (x) => x.id == u.id,
                                    );
                                  }),
                            child: FBadge(
                              // Sama chip filter feed terpilih = primary.
                              variant: FBadgeVariant.primary,
                              child: Text('@${u.username}'),
                            ),
                          ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _busy
                              ? null
                              : () => setState(_inviteTargets.clear),
                          child: FBadge(
                            variant: FBadgeVariant.outline,
                            child: Text(l10n.bejelujorMembersInvitePickClear),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Gap(8),
                  FTileGroup(
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      FTile(
                        prefix: _busy
                            ? const FCircularProgress(size: .sm)
                            : const Icon(FLucideIcons.userPlus, size: 18),
                        title: Text(l10n.bejelujorMembersInviteEditor),
                        subtitle: Text(l10n.bejelujorMembersInviteEditorHint),
                        onPress: _busy
                            ? null
                            : () => _inviteSelected('editor'),
                      ),
                      FTile(
                        prefix: const Icon(FLucideIcons.eye, size: 18),
                        title: Text(l10n.bejelujorMembersInviteViewer),
                        subtitle: Text(l10n.bejelujorMembersInviteViewerHint),
                        onPress: _busy
                            ? null
                            : () => _inviteSelected('viewer'),
                      ),
                    ],
                  ),
                  const Gap(12),
                  FTileGroup(
                    label: Text(l10n.bejelujorMembersInviteLinkSection),
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      FTile(
                        prefix: const Icon(FLucideIcons.link, size: 18),
                        title: Text(l10n.bejelujorMembersInviteLinkEditor),
                        subtitle: Text(l10n.bejelujorMembersInviteEditorHint),
                        onPress: _busy
                            ? null
                            : () => _createLinkInvite('editor'),
                      ),
                      FTile(
                        prefix: const Icon(FLucideIcons.link, size: 18),
                        title: Text(l10n.bejelujorMembersInviteLinkViewer),
                        subtitle: Text(l10n.bejelujorMembersInviteViewerHint),
                        onPress: _busy
                            ? null
                            : () => _createLinkInvite('viewer'),
                      ),
                      FTile(
                        prefix: const Icon(FLucideIcons.globe, size: 18),
                        title: Text(l10n.bejelujorPublicShareAction),
                        subtitle: Text(l10n.bejelujorPublicShareHint),
                        onPress: _busy ? null : _createPublicShare,
                      ),
                    ],
                  ),
                  const Gap(12),
                  FTileGroup(
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      FTile(
                        prefix: const Icon(FLucideIcons.userCog, size: 18),
                        title: Text(l10n.bejelujorTransferOwnershipAction),
                        subtitle: Text(l10n.bejelujorTransferOwnershipMembersHint),
                        onPress: _busy
                            ? null
                            : () => unawaited(
                                startTransferOwnershipFlow(
                                  context,
                                  ref,
                                  widget.treeId,
                                  entry: 'members',
                                ),
                              ),
                      ),
                    ],
                  ),
                  const Gap(12),
                ],
                if (isOwner)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.bejelujorTransferOwnershipMembersHint,
                      style: context.theme.typography.body.sm.copyWith(
                        color: context.theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                FTileGroup(
                  label: Text(l10n.bejelujorMembersListSection),
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final m in _members ?? const <BejelujorTreeMember>[])
                      FTile(
                        prefix: UserAvatar(
                          name: m.displayName ?? m.username,
                          imageUrl: m.avatarUrl,
                          userId: m.userId,
                          username: m.username,
                          size: 32,
                        ),
                        title: Text(
                          _memberDisplayName(l10n, m),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: _MemberMetaLines(l10n: l10n, member: m),
                        suffix: isOwner && m.role != 'owner'
                            ? Icon(
                                FLucideIcons.ellipsisVertical,
                                size: 18,
                                color: context.theme.colors.mutedForeground,
                              )
                            : null,
                        onPress: isOwner && m.role != 'owner' && !_busy
                            ? () => unawaited(_showMemberActions(m))
                            : null,
                        onLongPress: isOwner && m.role != 'owner' && !_busy
                            ? () => unawaited(_transferTo(m))
                            : null,
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

enum _MemberRowAction { transfer, revoke }

String _memberDisplayName(AppLocalizations l10n, BejelujorTreeMember m) {
  final name = m.displayName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final user = m.username?.trim();
  if (user != null && user.isNotEmpty) return user;
  return _roleLabel(l10n, m.role);
}

String _memberJoinedDate(BejelujorTreeMember m) {
  final joinedFull = formatDateTime(DateTime.tryParse(m.joinedAt));
  if (joinedFull.isEmpty) return '';
  final bits = joinedFull.split(' ');
  if (bits.length < 3) return '';
  return '${bits[0]} ${bits[1]} ${bits[2]}';
}

String _roleLabel(AppLocalizations l10n, String role) => switch (role) {
  'owner' => l10n.bejelujorMembersRoleOwner,
  'editor' => l10n.bejelujorMembersRoleEditor,
  'viewer' => l10n.bejelujorMembersRoleViewer,
  _ => role,
};

/// Baris 2-3 di tile anggota: username, lalu peran + tanggal.
class _MemberMetaLines extends StatelessWidget {
  const _MemberMetaLines({required this.l10n, required this.member});

  final AppLocalizations l10n;
  final BejelujorTreeMember member;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final muted = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
      fontSize: 12,
    );
    final user = member.username?.trim();
    final date = _memberJoinedDate(member);
    final roleDate = [
      _roleLabel(l10n, member.role),
      if (date.isNotEmpty) date,
    ].join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (user != null && user.isNotEmpty)
          Text(
            '@$user',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        Text(
          roleDate,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: muted,
        ),
      ],
    );
  }
}

String _inviteError(AppLocalizations l10n, String code) => switch (code) {
  'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
  'FORBIDDEN_ROLE' => l10n.bejelujorMembersErrorForbidden,
  'INVITE_EXPIRED' => l10n.bejelujorMembersInviteExpired,
  'INVITE_NOT_FOUND' => l10n.bejelujorMembersInviteMissing,
  'USER_NOT_FOUND' => l10n.bejelujorMembersInviteMissing,
  'INVITE_NOT_FOR_YOU' => l10n.bejelujorMembersInviteMissing,
  _ => l10n.bejelujorMembersErrorGeneric,
};
