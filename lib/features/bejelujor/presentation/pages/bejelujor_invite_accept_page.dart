import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';

/// Terima undangan lewat deep link `/bejelujor/invite/:token`.
class BejelujorInviteAcceptPage extends ConsumerStatefulWidget {
  const BejelujorInviteAcceptPage({super.key, required this.token});

  final String token;

  @override
  ConsumerState<BejelujorInviteAcceptPage> createState() =>
      _BejelujorInviteAcceptPageState();
}

class _BejelujorInviteAcceptPageState
    extends ConsumerState<BejelujorInviteAcceptPage> {
  var _busy = false;

  Future<void> _accept() async {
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
    setState(() => _busy = true);
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final result = await api.acceptInvite(widget.token);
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
        message: switch (e.code) {
          'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
          'INVITE_EXPIRED' => l10n.bejelujorMembersInviteExpired,
          'INVITE_NOT_FOUND' => l10n.bejelujorMembersInviteMissing,
          'INVITE_NOT_FOR_YOU' => l10n.bejelujorMembersInviteNotForYou,
          'ALREADY_OWNER' => l10n.bejelujorMembersAlreadyOwner,
          'TREE_LOCAL_ACCOUNT_COLLISION' =>
            l10n.bejelujorMembersInviteLocalCollision,
          _ => l10n.bejelujorMembersErrorGeneric,
        },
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.bejelujorMembersAcceptTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/bejelujor'),
          ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _busy ? null : _accept,
            prefix: _busy ? const FCircularProgress() : null,
            child: Text(
              _busy
                  ? l10n.bejelujorMembersAcceptBusy
                  : l10n.bejelujorMembersAcceptAction,
            ),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.bejelujorMembersAcceptBody),
            const Gap(8),
            Text(
              widget.token,
              style: context.theme.typography.body.sm.copyWith(
                color: context.theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
