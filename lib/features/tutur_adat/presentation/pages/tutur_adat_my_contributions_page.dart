import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/tutur_adat.entity.dart';
import '../../tutur_adat_router.dart';
import '../providers/tutur_adat_contribution_providers.dart';
import '../utils/tutur_adat_auth.dart';
import '../utils/tutur_adat_back.dart';

class TuturAdatMyContributionsPage extends ConsumerStatefulWidget {
  const TuturAdatMyContributionsPage({super.key});

  @override
  ConsumerState<TuturAdatMyContributionsPage> createState() =>
      _TuturAdatMyContributionsPageState();
}

class _TuturAdatMyContributionsPageState
    extends ConsumerState<TuturAdatMyContributionsPage> {
  bool _authChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureAuth());
  }

  Future<void> _ensureAuth() async {
    if (!mounted || _authChecked) return;
    _authChecked = true;
    final l10n = AppLocalizations.of(context);
    final ok = await ensureTuturAdatAuth(
      context,
      ref,
      body: l10n.tuturAdatLoginMyContributionsBody,
    );
    if (!ok && mounted) {
      tuturAdatPopOrGoExplore(context);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(myTuturAdatContributionsProvider);
    await ref.read(myTuturAdatContributionsProvider.future);
  }

  void _openEdit(TuturAdatMyContributionItem item) {
    if (!item.canEdit) return;
    context.push(
      '${TuturAdatRouter.contribute.path}?contribution_id=${item.id}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final contributionsAsync = ref.watch(myTuturAdatContributionsProvider);

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.tuturAdatMyContributionsTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => tuturAdatPopOrGoExplore(context),
          ),
        ],
      ),
      child: contributionsAsync.when(
        loading: () => const Center(child: FCircularProgress(size: .sm)),
        error: (_, _) => _ErrorState(
          title: l10n.tuturAdatLoadFailed,
          retry: () => ref.invalidate(myTuturAdatContributionsProvider),
          retryLabel: l10n.tuturAdatRetry,
        ),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Text(
                l10n.tuturAdatMyContributionsEmpty,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
              children: [
                FTileGroup(
                  children: [
                    for (final item in items)
                      _contributionTile(
                        context,
                        item: item,
                        onPress: item.canEdit ? () => _openEdit(item) : null,
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

FTile _contributionTile(
  BuildContext context, {
  required TuturAdatMyContributionItem item,
  VoidCallback? onPress,
}) {
  final l10n = AppLocalizations.of(context);
  final theme = context.theme;
  final editable = item.canEdit;
  final title = item.displayTitle.isNotEmpty
      ? item.displayTitle
      : (item.kind == 'new'
            ? l10n.tuturAdatProposalKindNew
            : l10n.tuturAdatProposalKindEdit);
  final kindLabel = item.kind == 'new'
      ? l10n.tuturAdatProposalKindNew
      : l10n.tuturAdatProposalKindEdit;
  final note = switch (item.status) {
    'rejected' => item.rejectReasonText,
    'needs_revision' => item.revisionNote,
    _ => null,
  };
  final subtitle = note == null || note.isEmpty ? kindLabel : '$kindLabel\n$note';

  return FTile(
    title: Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: editable
            ? theme.colors.foreground
            : theme.colors.mutedForeground,
        fontWeight: editable ? FontWeight.w600 : FontWeight.w400,
      ),
    ),
    subtitle: Text(
      subtitle,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    ),
    suffix: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FBadge(
          variant: _statusVariant(item.status),
          child: Text(_statusLabel(l10n, item.status)),
        ),
        if (editable) ...[
          const Gap(8),
          Icon(
            FLucideIcons.chevronRight,
            color: theme.colors.mutedForeground,
          ),
        ],
      ],
    ),
    onPress: onPress,
  );
}

FBadgeVariant _statusVariant(String status) => switch (status) {
  'approved' => FBadgeVariant.primary,
  'rejected' => FBadgeVariant.destructive,
  'needs_revision' => FBadgeVariant.secondary,
  _ => FBadgeVariant.outline,
};

String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
  'approved' => l10n.tuturAdatStatusApproved,
  'rejected' => l10n.tuturAdatStatusRejected,
  'needs_revision' => l10n.tuturAdatStatusNeedsRevision,
  _ => l10n.tuturAdatStatusPending,
};

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.title,
    required this.retry,
    required this.retryLabel,
  });
  final String title;
  final VoidCallback retry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, textAlign: TextAlign.center),
          const Gap(12),
          FButton(onPress: retry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
