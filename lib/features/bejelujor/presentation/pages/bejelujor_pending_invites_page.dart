import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';

/// Daftar undangan terarah untuk penerima.
class BejelujorPendingInvitesPage extends ConsumerStatefulWidget {
  const BejelujorPendingInvitesPage({super.key});

  @override
  ConsumerState<BejelujorPendingInvitesPage> createState() =>
      _BejelujorPendingInvitesPageState();
}

class _BejelujorPendingInvitesPageState
    extends ConsumerState<BejelujorPendingInvitesPage> {
  List<BejelujorPendingInvite>? _invites;
  Object? _error;
  var _loading = true;
  var _busyToken = '';

  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logBejelujorInvitesOpen());
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref.read(bejelujorSyncApiProvider).listPendingInvites();
      if (!mounted) return;
      setState(() {
        _invites = list;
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

  Future<void> _accept(BejelujorPendingInvite invite) async {
    final l10n = AppLocalizations.of(context);
    final auth = await ref.read(authStatusProvider.future);
    if (!auth.isAuth) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.bejelujorMembersLoginRequired,
      );
      return;
    }
    setState(() => _busyToken = invite.token);
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final result = await api.acceptInvite(invite.token);
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      await repo.ensureOnlineStub(
        treeId: result.treeId,
        ownerUserId: bejelujorOwnerUserId(auth),
        myRole: result.role,
      );
      final engine = await ref.read(bejelujorSyncEngineProvider.future);
      await engine.pull(result.treeId);
      ref.invalidate(bejelujorTreesProvider);
      ref.invalidate(bejelujorGraphProvider(result.treeId));
      unawaited(AnalyticsService.instance.logBejelujorInviteAccept());
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.bejelujorMembersAcceptDone),
      );
      context.go(BejelujorRouter.treePath(result.treeId));
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: _errorText(l10n, e.code),
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.bejelujorMembersErrorGeneric,
      );
    } finally {
      if (mounted) setState(() => _busyToken = '');
    }
  }

  Future<void> _decline(BejelujorPendingInvite invite) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busyToken = invite.token);
    try {
      await ref.read(bejelujorSyncApiProvider).declineInvite(invite.token);
      unawaited(AnalyticsService.instance.logBejelujorInviteDecline());
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.bejelujorPendingInvitesDeclined),
      );
      await _reload();
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: _errorText(l10n, e.code),
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.bejelujorMembersErrorGeneric,
      );
    } finally {
      if (mounted) setState(() => _busyToken = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      // ListView sudah punya gutter 12. childPad true = dobel inset.
      childPad: false,
      header: FHeader.nested(
        title: Text(l10n.bejelujorPendingInvitesTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go(BejelujorRouter.hub.path),
          ),
        ],
      ),
      child: _loading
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
                      onPress: _busyToken.isNotEmpty ? null : _reload,
                      child: Text(l10n.errorSheetRetry),
                    ),
                  ],
                ),
              ),
            )
          : (_invites == null || _invites!.isEmpty)
          ? Center(child: Text(l10n.bejelujorPendingInvitesEmpty))
          : ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                for (final invite in _invites!) ...[
                  FTileGroup(
                    children: [
                      FTile(
                        prefix: UserAvatar(
                          name:
                              invite.inviterDisplayName ??
                              invite.inviterUsername,
                          imageUrl: invite.inviterAvatarUrl,
                          userId: invite.inviterUserId,
                          username: invite.inviterUsername,
                          size: 40,
                        ),
                        title: Text(invite.treeTitle),
                        subtitle: Text(
                          [
                            l10n.bejelujorPendingInvitesInvitedBy(
                              invite.inviterDisplayName ??
                                  invite.inviterUsername ??
                                  '-',
                            ),
                            _roleLabel(l10n, invite.role),
                            if (formatDateTimeIso(invite.expiresAt).isNotEmpty)
                              l10n.bejelujorPendingInvitesExpires(
                                formatDateTimeIso(invite.expiresAt),
                              ),
                          ].join(' · '),
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                  Row(
                    children: [
                      Expanded(
                        child: FButton(
                          onPress: _busyToken.isNotEmpty
                              ? null
                              : () => _accept(invite),
                          prefix: _busyToken == invite.token
                              ? const FCircularProgress(size: .sm)
                              : null,
                          child: Text(l10n.bejelujorPendingInvitesAccept),
                        ),
                      ),
                      const Gap(8),
                      Expanded(
                        child: FButton(
                          variant: FButtonVariant.outline,
                          onPress: _busyToken.isNotEmpty
                              ? null
                              : () => _decline(invite),
                          child: Text(l10n.bejelujorPendingInvitesDecline),
                        ),
                      ),
                    ],
                  ),
                  const Gap(16),
                ],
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

String _errorText(AppLocalizations l10n, String code) => switch (code) {
  'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
  'INVITE_EXPIRED' => l10n.bejelujorMembersInviteExpired,
  'INVITE_NOT_FOUND' => l10n.bejelujorMembersInviteMissing,
  'INVITE_NOT_FOR_YOU' => l10n.bejelujorMembersInviteNotForYou,
  'ALREADY_OWNER' => l10n.bejelujorMembersAlreadyOwner,
  'TREE_LOCAL_ACCOUNT_COLLISION' =>
    l10n.bejelujorMembersInviteLocalCollision,
  _ => l10n.bejelujorMembersErrorGeneric,
};
