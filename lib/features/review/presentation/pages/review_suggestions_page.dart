import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import '../review_labels.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../domain/entities/word_suggestion_review.dart';
import '../../domain/failures/review_failure.dart';
import '../../review_router.dart';
import '../providers/review_suggestions_providers.dart';

/// Antrean usulan edit kata (GET admin/word-suggestions?status=pending).
///
/// List pakai SimpleList: autoload saat scroll mendekati ekor,
/// tanpa tombol "Muat lagi".
class ReviewSuggestionsPage extends ConsumerStatefulWidget {
  const ReviewSuggestionsPage({super.key});

  @override
  ConsumerState<ReviewSuggestionsPage> createState() =>
      _ReviewSuggestionsPageState();
}

class _ReviewSuggestionsPageState
    extends ConsumerState<ReviewSuggestionsPage> {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final async = ref.watch(reviewSuggestionsListProvider);

    Future<void> refresh() async {
      ref.invalidate(reviewSuggestionsListProvider);
      await ref.read(reviewSuggestionsListProvider.future);
    }

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).reviewSuggestionsTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: async.when(
        loading: () {
          final viewportHeight = MediaQuery.sizeOf(context).height;
          final skeletonPerPage = (viewportHeight ~/ 80) + 2;
          return _ListSkeleton(itemCount: skeletonPerPage);
        },
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                error is ReviewFailure
                    ? error.message
                    : AppLocalizations.of(context).reviewSuggestionsLoadFailed,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              Gap(12),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () => ref.invalidate(reviewSuggestionsListProvider),
                child: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ),
        ),
        data: (state) {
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
                          AppLocalizations.of(context).reviewSuggestionsEmpty,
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
            child: SimpleList<WordSuggestionSummary>(
              items: state.items,
              hasMore: state.hasMore,
              onLoadMore: () => ref
                  .read(reviewSuggestionsListProvider.notifier)
                  .loadMore(),
              builder: (context, item) => _SuggestionTile(item: item),
            ),
          );
        },
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.item});

  final WordSuggestionSummary item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.pencilLine,
            size: 20,
            color: theme.colors.primary,
          ),
        ),
      ),
      title: item.wordLemma,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reviewSuggestionKindLabel(item.reasonCode, item.reason, l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: theme.colors.foreground),
          ),
          const Gap(2),
          Text(
            l10n.reviewSuggestionFrom(
              reviewSuggestionContributorLabel(item, l10n),
              formatDateTimeIso(item.createdAt),
            ),
          ),
        ],
      ),
      onTap: () => context.push(ReviewRouter.suggestionDetailPath(item.id)),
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
        icon: FLucideIcons.pencilLine,
      ),
      title: l10n.reviewSkeletonLemma,
      subtitle: Text(l10n.reviewSkeletonProposalMeta),
    );
  }
}
