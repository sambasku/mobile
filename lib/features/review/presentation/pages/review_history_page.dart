import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import '../review_labels.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../domain/entities/review_contribution.dart';
import '../../domain/failures/review_failure.dart';
import '../../review_router.dart';
import '../providers/review_history_providers.dart';

/// Riwayat keputusan verifikasi milik user auth (GET mine=true).
///
/// List pakai SimpleList: autoload saat scroll mendekati ekor,
/// tanpa tombol "Muat lagi".
class ReviewHistoryPage extends ConsumerStatefulWidget {
  const ReviewHistoryPage({super.key});

  @override
  ConsumerState<ReviewHistoryPage> createState() => _ReviewHistoryPageState();
}

class _ReviewHistoryPageState extends ConsumerState<ReviewHistoryPage> {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final async = ref.watch(reviewHistoryControllerProvider);
    final filter =
        async.value?.statusFilter ??
        ref.read(reviewHistoryControllerProvider.notifier).statusFilter;

    final chips = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < reviewHistoryStatusFilters(AppLocalizations.of(context)).length; i++) ...[
              if (i > 0) const Gap(6),
              GestureDetector(
                onTap: () => ref
                    .read(reviewHistoryControllerProvider.notifier)
                    .setStatusFilter(reviewHistoryStatusFilters(AppLocalizations.of(context))[i].value),
                child: FBadge(
                  variant: filter == reviewHistoryStatusFilters(AppLocalizations.of(context))[i].value
                      ? FBadgeVariant.primary
                      : FBadgeVariant.secondary,
                  child: Text(reviewHistoryStatusFilters(AppLocalizations.of(context))[i].label),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    Future<void> refresh() async {
      ref.invalidate(reviewHistoryControllerProvider);
      await ref.read(reviewHistoryControllerProvider.future);
    }

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).reviewHistoryTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          chips,
          Expanded(
            child: async.when(
              loading: () => const _ListSkeleton(),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        FLucideIcons.circleAlert,
                        size: 40,
                        color: theme.colors.mutedForeground,
                      ),
                      const Gap(10),
                      Text(
                        error is ReviewFailure
                            ? error.message
                            : AppLocalizations.of(context).reviewHistoryLoadFailed,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(16),
                      FButton(
                        variant: FButtonVariant.outline,
                        onPress: () =>
                            ref.invalidate(reviewHistoryControllerProvider),
                        child: Text(AppLocalizations.of(context).commonRetry),
                      ),
                    ],
                  ),
                ),
              ),
              data: (state) {
                final emptyMessage = filter == null
                    ? AppLocalizations.of(context).reviewHistoryEmpty
                    : AppLocalizations.of(context).reviewHistoryEmptyFiltered;

                if (state.items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: refresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: constraints.maxHeight,
                            child: Center(
                              child: Text(
                                emptyMessage,
                                style: theme.typography.body.sm.copyWith(
                                  color: theme.colors.mutedForeground,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: refresh,
                  child: SimpleList<ReviewItem>(
                    items: state.items,
                    hasMore: state.hasMore,
                    onLoadMore: () => ref
                        .read(reviewHistoryControllerProvider.notifier)
                        .loadMore(),
                    builder: (context, item) => _HistoryTile(item: item),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.item});

  final ReviewItem item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final decision = item.reviewStatus ?? item.status;
    final date = formatDateTimeIso(item.reviewedAt ?? item.createdAt);
    final statusColor = switch (decision) {
      'approved' => theme.colors.success,
      'rejected' => theme.colors.destructive,
      'corrected' => theme.colors.primary,
      _ => theme.colors.warning,
    };

    return SimpleListRow(
      title: reviewTitle(item, AppLocalizations.of(context)),
      subtitle: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: reviewStatusLabel(decision, AppLocalizations.of(context)),
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
            ),
            if (date.isNotEmpty) TextSpan(text: ' · $date'),
          ],
        ),
      ),
      onTap: () => context.push(ReviewRouter.historyDetailPath(item.id)),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    return SimpleListLoadingSkeleton(
      itemCount: 6,
      itemBuilder: _skeletonTile,
    );
  }
}

Widget _skeletonTile(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return SimpleListRow(
    title: l10n.reviewSkeletonLemma,
    subtitle: Text(l10n.reviewHistorySkeletonMeta),
  );
}
