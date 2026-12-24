import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/app_state_views.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../explore/explore_router.dart';
import '../../data/community_api.dart';
import '../../domain/community_org.dart';
import '../providers/community_providers.dart';

/// Status usulan komunitas milik akun yang sedang masuk.
class CommunityProposalsPage extends HookConsumerWidget {
  const CommunityProposalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(AnalyticsService.instance.logUsulanCommunityOpen());
      return null;
    }, const []);

    final l10n = AppLocalizations.of(context);
    final authed = ref.watch(authStatusProvider).value?.isAuth == true;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.communityProposalsTitle),
        prefixes: [
          FHeaderAction.back(
            // Selalu ke daftar komunitas. pop() pada stack tipis = exit app.
            onPress: () => context.go('/explore/komunitas'),
          ),
        ],
      ),
      child: !authed
          ? LoginRequiredView(
              icon: FLucideIcons.users,
              title: l10n.communityProposalsLoginGate,
            )
          : ref
                .watch(communityMineControllerProvider)
                .when(
                  loading: () =>
                      const Center(child: FCircularProgress(size: .sm)),
                  error: (err, _) => LoadErrorView(
                    title: err is CommunityException
                        ? err.message
                        : l10n.communityProposalsLoadFailed,
                    scrollable: true,
                    onRetry: () =>
                        ref.invalidate(communityMineControllerProvider),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return AppStateView.scrollable(
                        icon: FLucideIcons.clipboardList,
                        title: l10n.communityProposalsEmpty,
                        message: l10n.communityProposalsEmptyHint,
                        actionLabel: l10n.communityProposalsEmptyCta,
                        onAction: () => context.push(
                          ExploreRouter.communityContribute.path,
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.refresh(communityMineControllerProvider.future),
                      child: SimpleList<CommunityProposal>(
                        items: items,
                        hasMore: false,
                        onLoadMore: () async {},
                        builder: (ctx, item) => _ProposalRow(
                          item: item,
                          onCancel: () => _confirmCancel(ctx, ref, item),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    CommunityProposal item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: FTileGroup(
          children: [
            FTile(
              title: Text(l10n.communityProposalCancelTitle),
              subtitle: Text(l10n.communityProposalCancelBody),
              suffix: FButton(
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.pop(ctx, true),
                child: Text(l10n.communityProposalCancelAction),
              ),
            ),
            FTile(
              title: Text(l10n.communityProposalCancelKeepTitle),
              suffix: FButton(
                variant: FButtonVariant.outline,
                onPress: () => Navigator.pop(ctx, false),
                child: Text(l10n.communityProposalCancelKeepAction),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(communityMineControllerProvider.notifier).cancel(item.id);
    } on CommunityException catch (e) {
      if (!context.mounted) return;
      await showAppErrorSheet(
        context,
        title: l10n.communityProposalCancelFailed,
        message: e.message,
      );
    }
  }
}

class _ProposalRow extends StatelessWidget {
  const _ProposalRow({required this.item, required this.onCancel});

  final CommunityProposal item;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final pending = item.status == 'pending';
    final meta = _createdAtLabel(item.createdAt);
    final note = item.status == 'rejected' ? item.reviewNote : null;

    final title = item.name.isEmpty ? l10n.communityProposalsTitle : item.name;
    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.users,
            size: 20,
            color: pending
                ? theme.colors.foreground
                : theme.colors.mutedForeground,
          ),
        ),
      ),
      title: title,
      subtitle: Text(
        note == null || note.isEmpty ? meta : '$meta\n$note',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FBadge(
            variant: _statusVariant(item.status),
            child: Text(_statusLabel(l10n, item.status)),
          ),
          if (item.canCancel) ...[
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              onPress: onCancel,
              child: Text(l10n.communityProposalCancelAction),
            ),
          ],
        ],
      ),
    );
  }
}

String _createdAtLabel(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  final local = parsed.toLocal();
  return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
}

String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'approved' => l10n.communityProposalStatusApproved,
  'rejected' => l10n.communityProposalStatusRejected,
  'cancelled' => l10n.communityProposalStatusCancelled,
  _ => l10n.communityProposalStatusPending,
};

FBadgeVariant _statusVariant(String status) => switch (status) {
  'approved' => FBadgeVariant.primary,
  'rejected' => FBadgeVariant.destructive,
  'cancelled' => FBadgeVariant.secondary,
  _ => FBadgeVariant.outline,
};
