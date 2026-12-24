import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/app_state_views.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/usaha.dart';
import '../../usaha_router.dart';
import '../providers/usaha_providers.dart';
import '../usaha_labels.dart';

/// Status usulan usaha milik akun yang sedang masuk.
class UsahaProposalsPage extends ConsumerStatefulWidget {
  const UsahaProposalsPage({super.key});

  @override
  ConsumerState<UsahaProposalsPage> createState() => _UsahaProposalsPageState();
}

class _UsahaProposalsPageState extends ConsumerState<UsahaProposalsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logUsulanUsahaOpen());
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l10n = AppLocalizations.of(context);
    final authed = ref.watch(authStatusProvider).value?.isAuth == true;
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.usahaProposalsTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go(UsahaRouter.list.path),
          ),
        ],
      ),
      child: !authed
          ? LoginRequiredView(
              icon: FLucideIcons.store,
              title: l10n.usahaProposalsLoginGate,
            )
          : ref
                .watch(usahaProposalsControllerProvider)
                .when(
                  loading: () =>
                      const Center(child: FCircularProgress(size: .sm)),
                  error: (err, _) => LoadErrorView(
                    title: l10n.usahaProposalsLoadFailedTitle,
                    message: err is UsahaException
                        ? err.message
                        : l10n.usahaProposalsLoadFailed,
                    scrollable: true,
                    onRetry: () =>
                        ref.invalidate(usahaProposalsControllerProvider),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return AppStateView.scrollable(
                        icon: FLucideIcons.store,
                        title: l10n.usahaProposalsEmpty,
                        message: l10n.usahaProposalsEmptyHint,
                        actionLabel: l10n.usahaContributeAction,
                        onAction: () =>
                            context.push(UsahaRouter.contribute.path),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.refresh(usahaProposalsControllerProvider.future),
                      child: SimpleList<UsahaContribution>(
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
    UsahaContribution item,
  ) async {
    // Path = hasil pop: hindari race pop lalu aksi di navigator yang sama.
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
              title: Text(l10n.usahaProposalCancelTitle),
              subtitle: Text(l10n.usahaProposalCancelBody),
              suffix: FButton(
                variant: FButtonVariant.destructive,
                onPress: () => Navigator.pop(ctx, true),
                child: Text(l10n.usahaCancelAction),
              ),
            ),
            FTile(
              title: Text(l10n.usahaLeaveForNow),
              suffix: FButton(
                variant: FButtonVariant.outline,
                onPress: () => Navigator.pop(ctx, false),
                child: Text(l10n.usahaNevermind),
              ),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(usahaProposalsControllerProvider.notifier).cancel(item.id);
    } on UsahaException catch (e) {
      if (!context.mounted) return;
      await showAppErrorSheet(
        context,
        message: e.message,
        title: l10n.usahaClaimCancelFailed,
      );
    }
  }
}

class _ProposalRow extends StatelessWidget {
  const _ProposalRow({required this.item, required this.onCancel});

  final UsahaContribution item;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final pending = item.isPending;
    final meta = [
      usahaContributionKindLabel(l10n, item.kind),
      formatDateShort(item.createdAt),
    ].join(' · ');
    final note = switch (item.status) {
      UsahaContributionStatus.rejected => usahaRejectDisplay(
        l10n,
        code: item.rejectReasonCode,
        text: item.rejectReasonText,
      ),
      UsahaContributionStatus.needsRevision => item.revisionNote,
      _ => null,
    };

    final title = item.name ?? item.usahaName ?? l10n.usahaProposalsTitle;
    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.store,
            size: 20,
            color: pending
                ? theme.colors.foreground
                : theme.colors.mutedForeground,
          ),
        ),
      ),
      title: title,
      subtitle: Text(
        note == null ? meta : '$meta\n$note',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FBadge(
            variant: _statusVariant(item.status),
            child: Text(usahaContributionStatusLabel(l10n, item.status)),
          ),
          if (item.canCancel) ...[
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              onPress: onCancel,
              child: Text(l10n.usahaCancelAction),
            ),
          ],
        ],
      ),
    );
  }
}

FBadgeVariant _statusVariant(UsahaContributionStatus status) =>
    switch (status) {
      UsahaContributionStatus.approved => FBadgeVariant.primary,
      UsahaContributionStatus.rejected => FBadgeVariant.destructive,
      UsahaContributionStatus.needsRevision => FBadgeVariant.secondary,
      UsahaContributionStatus.pending => FBadgeVariant.outline,
    };
