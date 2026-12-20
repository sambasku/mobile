import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import '../review_labels.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/utils/format_number.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../domain/entities/review_contribution.dart';
import '../../domain/failures/review_failure.dart';
import '../../review_router.dart';
import '../providers/review_providers.dart';
import '../utils/leave_review.dart';
import 'review_forbidden_page.dart';

class ReviewQueuePage extends ConsumerWidget {
  const ReviewQueuePage({super.key, this.wordId});

  final String? wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ReviewQueueQuery(wordId: wordId);
    final queue = ref.watch(reviewQueueProvider(query));
    final failure = queue.hasError ? queue.error : null;
    if (failure is ReviewFailure && failure.isForbidden) {
      return ReviewForbiddenPage(message: failure.message);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (wordId != null && wordId!.isNotEmpty) {
          leaveReview(context);
        } else if (context.canPop()) {
          context.pop();
        } else {
          context.go(ReviewRouter.list.path);
        }
      },
      child: FScaffold(
        childPad: true,
        header: FHeader.nested(
          title: Text(AppLocalizations.of(context).reviewQueueStart),
          prefixes: [
            FHeaderAction.back(
              onPress: () {
                if (wordId != null && wordId!.isNotEmpty) {
                  leaveReview(context);
                } else if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(ReviewRouter.list.path);
                }
              },
            ),
          ],
        ),
        child: queue.when(
          loading: () {
            final viewportHeight = MediaQuery.sizeOf(context).height;
            final skeletonPerPage = (viewportHeight ~/ 80) + 2;
            return _ListSkeleton(itemCount: skeletonPerPage);
          },
          error: (error, _) => _ErrorState(
            message: error is ReviewFailure
                ? error.message
                : AppLocalizations.of(context).reviewQueueLoadFailed,
            onRetry: () => ref.invalidate(reviewQueueProvider(query)),
          ),
          data: (state) => _QueueList(query: query, state: state),
        ),
      ),
    );
  }
}

class _QueueList extends ConsumerWidget {
  const _QueueList({required this.query, required this.state});

  final ReviewQueueQuery query;
  final ReviewQueueState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;

    Future<void> refresh() async {
      ref.invalidate(reviewQueueProvider(query));
      await ref.read(reviewQueueProvider(query).future);
    }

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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        FLucideIcons.clipboardList,
                        size: 40,
                        color: theme.colors.mutedForeground,
                      ),
                      const Gap(10),
                      Text(
                        AppLocalizations.of(context).reviewQueueEmpty,
                        style: theme.typography.body.md.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(4),
                      Text(
                        AppLocalizations.of(context).reviewQueueEmptyHint,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    void openSession({String? startId}) {
      ref
          .read(reviewSessionProvider.notifier)
          .startFromQueue(state, query: query, startId: startId);
      context.push(
        ReviewRouter.sessionPath(
          startId: startId ?? state.items.first.id,
          wordId: query.wordId,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FButton(
          onPress: () => openSession(),
          prefix: const Icon(FLucideIcons.play),
          child: Text(
            state.hasMore
                ? AppLocalizations.of(
                    context,
                  ).reviewQueueStartMore(formatRibuan(state.items.length))
                : AppLocalizations.of(
                    context,
                  ).reviewQueueStartCount(formatRibuan(state.items.length)),
          ),
        ),
        const Gap(12),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: SimpleList<ReviewItem>(
              items: state.items,
              hasMore: state.hasMore,
              onLoadMore: () =>
                  ref.read(reviewQueueProvider(query).notifier).loadMore(),
              builder: (context, item) => _ReviewTile(
                item: item,
                onPress: () => openSession(startId: item.id),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.item, required this.onPress});

  final ReviewItem item;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final date = formatDateTimeIso(item.createdAt);
    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.clipboardList,
            size: 20,
            color: theme.colors.primary,
          ),
        ),
      ),
      title: reviewTitle(item, AppLocalizations.of(context)),
      subtitle: Text(
        [
          reviewEntityLabel(item.entityType, AppLocalizations.of(context)),
          item.contributorLabel ??
              AppLocalizations.of(context).reviewContributorFallback,
          if (date.isNotEmpty) date,
        ].join(' · '),
      ),
      onTap: onPress,
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Center(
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
              message,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
              textAlign: TextAlign.center,
            ),
            Gap(16),
            FButton(
              variant: FButtonVariant.outline,
              onPress: onRetry,
              child: Text(AppLocalizations.of(context).commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SimpleListLoadingSkeleton(
      itemCount: itemCount,
      itemBuilder: (_) => const _SkeletonTile(),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpleListRow(
      leading: simpleListSkeletonLeading(
        context,
        icon: FLucideIcons.clipboardList,
      ),
      title: l10n.reviewSkeletonProposalTitle,
      subtitle: Text(l10n.reviewSkeletonProposalMeta),
    );
  }
}
