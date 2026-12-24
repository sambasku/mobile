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

/// Klaim pengelolaan milik user + statusnya.
class UsahaClaimsPage extends ConsumerStatefulWidget {
  const UsahaClaimsPage({super.key});

  @override
  ConsumerState<UsahaClaimsPage> createState() => _UsahaClaimsPageState();
}

class _UsahaClaimsPageState extends ConsumerState<UsahaClaimsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logUsahaClaimsOpen());
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final l10n = AppLocalizations.of(context);
    final authed = ref.watch(authStatusProvider).value?.isAuth == true;
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.usahaClaimsTitle),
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
              icon: FLucideIcons.keyRound,
              title: l10n.usahaClaimsLoginGate,
            )
          : ref
                .watch(usahaClaimsControllerProvider)
                .when(
                  loading: () =>
                      const Center(child: FCircularProgress(size: .sm)),
                  error: (err, _) => LoadErrorView(
                    title: l10n.usahaClaimsLoadFailedTitle,
                    message: err is UsahaException
                        ? err.message
                        : l10n.usahaClaimsLoadFailed,
                    scrollable: true,
                    onRetry: () =>
                        ref.invalidate(usahaClaimsControllerProvider),
                  ),
                  data: (items) {
                    if (items.isEmpty) {
                      return AppStateView.scrollable(
                        icon: FLucideIcons.shieldCheck,
                        title: l10n.usahaClaimsEmpty,
                        message: l10n.usahaClaimsEmptyHint,
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.refresh(usahaClaimsControllerProvider.future),
                      child: SimpleList<UsahaClaim>(
                        items: items,
                        hasMore: false,
                        onLoadMore: () async {},
                        builder: (ctx, item) => _ClaimRow(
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
    UsahaClaim item,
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
              title: Text(l10n.usahaClaimCancelTitle),
              subtitle: Text(l10n.usahaClaimCancelBody),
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
      await ref.read(usahaClaimsControllerProvider.notifier).cancel(item.id);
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

class _ClaimRow extends StatelessWidget {
  const _ClaimRow({required this.item, required this.onCancel});

  final UsahaClaim item;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final pending = item.status == UsahaClaimStatus.pending;
    final name = item.usahaName ?? l10n.usahaTitle;
    final note = item.status == UsahaClaimStatus.rejected
        ? usahaRejectDisplay(
            l10n,
            code: item.rejectReasonCode,
            text: item.rejectReasonText,
          )
        : null;
    final submittedAt = l10n.usahaSubmittedAt(formatDateShort(item.createdAt));

    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.keyRound,
            size: 20,
            color: pending
                ? theme.colors.foreground
                : theme.colors.mutedForeground,
          ),
        ),
      ),
      title: name,
      subtitle: Text(
        note == null ? submittedAt : '$submittedAt\n$note',
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FBadge(
            variant: _variant(item.status),
            child: Text(usahaClaimStatusLabel(l10n, item.status)),
          ),
          if (pending) ...[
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

  static FBadgeVariant _variant(UsahaClaimStatus status) => switch (status) {
    UsahaClaimStatus.approved => FBadgeVariant.primary,
    UsahaClaimStatus.rejected => FBadgeVariant.destructive,
    UsahaClaimStatus.cancelled => FBadgeVariant.outline,
    UsahaClaimStatus.pending => FBadgeVariant.secondary,
  };
}
