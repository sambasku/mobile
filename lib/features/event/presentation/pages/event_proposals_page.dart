import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/app_state_views.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/event_contribution.dart';
import '../providers/event_proposals_provider.dart';

/// Status usulan acara milik akun yang sedang masuk.
class EventProposalsPage extends ConsumerStatefulWidget {
  const EventProposalsPage({super.key});

  @override
  ConsumerState<EventProposalsPage> createState() => _EventProposalsPageState();
}

class _EventProposalsPageState extends ConsumerState<EventProposalsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logUsulanAcaraOpen());
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final authed = ref.watch(authStatusProvider).value?.isAuth == true;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).eventProposalsTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/explore'),
          ),
        ],
      ),
      child: !authed
          ? LoginRequiredView(
              icon: FLucideIcons.calendarDays,
              title: AppLocalizations.of(context).eventProposalLoginPrompt,
            )
          : ref
                .watch(eventProposalsControllerProvider)
                .when(
                  loading: () =>
                      const Center(child: FCircularProgress(size: .sm)),
                  // Error tampil sebagai sheet (bisa "Coba lagi" langsung);
                  // di belakangnya tetap ada body + pull-to-refresh.
                  error: (err, _) => LoadErrorView(
                    title: AppLocalizations.of(context)
                        .eventProposalLoadFailedTitle,
                    message: err is EventContributionException
                        ? err.message
                        : AppLocalizations.of(context)
                              .eventProposalLoadFailedDefault,
                    scrollable: true,
                    onRetry: () =>
                        ref.invalidate(eventProposalsControllerProvider),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return AppStateView.scrollable(
                        icon: FLucideIcons.calendarDays,
                        title: AppLocalizations.of(context)
                            .eventProposalEmptyTitle,
                        message: AppLocalizations.of(context)
                            .eventProposalEmptyReviewedHint,
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.refresh(eventProposalsControllerProvider.future),
                      child: SimpleList<EventContribution>(
                        items: items,
                        hasMore: false,
                        onLoadMore: () async {},
                        builder: (context, item) => _ProposalRow(
                          item: item,
                          onCancel: () => _cancel(context, ref, item),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    EventContribution item,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: MediaQuery.viewInsetsOf(ctx),
        child: SafeArea(
          top: false,
          child: FTileGroup(
            children: [
              FTile(
                title: Text(l10n.eventProposalCancelConfirmTitle),
                subtitle: Text(item.name),
              ),
              FTile(
                title: const Text(
                  'Usulan yang dibatalkan tidak dikirim ke peninjau.',
                ),
              ),
              FTile(
                title: Text(l10n.eventProposalCancelCta),
                onPress: () => Navigator.pop(ctx, true),
              ),
              FTile(
                title: Text(l10n.commonClose),
                onPress: () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(eventProposalsControllerProvider.notifier).cancel(item.id);
    } on EventContributionException catch (e) {
      if (!context.mounted) return;
      await showAppErrorSheet(context, message: e.message);
    }
  }
}

class _ProposalRow extends StatelessWidget {
  const _ProposalRow({required this.item, required this.onCancel});

  final EventContribution item;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final pending = item.isPending;
    final schedule = item.startsAt == null ? '' : formatDateTime(item.startsAt);
    final meta = [
      if (schedule.isNotEmpty) schedule,
      if (item.locationText != null && item.locationText!.isNotEmpty)
        item.locationText!,
    ].join(' · ');
    final note = switch (item.status) {
      EventContributionStatus.rejected => item.rejectReason,
      EventContributionStatus.needsRevision => item.revisionNote,
      _ => null,
    };

    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.calendarDays,
            size: 20,
            color: pending
                ? theme.colors.foreground
                : theme.colors.mutedForeground,
          ),
        ),
      ),
      title: item.name,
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
            child: Text(
              _statusLabel(AppLocalizations.of(context), item.status),
            ),
          ),
          if (item.canCancel) ...[
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              size: FButtonSizeVariant.sm,
              onPress: onCancel,
              child: Text(AppLocalizations.of(context).eventProposalCancelCta),
            ),
          ],
        ],
      ),
    );
  }
}

String _statusLabel(AppLocalizations l10n, EventContributionStatus status) =>
    switch (status) {
      EventContributionStatus.approved => l10n.usahaStatusApproved,
      EventContributionStatus.rejected => l10n.usahaStatusRejected,
      EventContributionStatus.needsRevision => l10n.usahaStatusNeedsRevision,
      EventContributionStatus.pending => l10n.usahaStatusPending,
    };

FBadgeVariant _statusVariant(EventContributionStatus status) =>
    switch (status) {
      EventContributionStatus.approved => FBadgeVariant.primary,
      EventContributionStatus.rejected => FBadgeVariant.destructive,
      EventContributionStatus.needsRevision => FBadgeVariant.secondary,
      EventContributionStatus.pending => FBadgeVariant.outline,
    };
