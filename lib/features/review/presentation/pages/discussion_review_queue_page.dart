import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/public_account_name.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../../discussion/domain/discussion_models.dart';
import '../../review_router.dart';
import '../providers/discussion_review_providers.dart';

/// Antrean diskusi pending_review untuk verifikator.
///
/// List pakai SimpleList: autoload saat scroll mendekati ekor,
/// tanpa tombol "Muat lagi".
class DiscussionReviewQueuePage extends ConsumerWidget {
  const DiscussionReviewQueuePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final async = ref.watch(discussionReviewListProvider);

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).reviewDiscussionQueueTitle),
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
                error is DiscussionFailure
                    ? error.message
                    : AppLocalizations.of(context).reviewDiscussionQueueLoadFailed,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              Gap(12),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () => ref.invalidate(discussionReviewListProvider),
                child: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ),
        ),
        data: (state) => _QueueList(state: state),
      ),
    );
  }
}

class _QueueList extends ConsumerWidget {
  const _QueueList({required this.state});

  final DiscussionReviewListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;

    Future<void> refresh() async {
      ref.invalidate(discussionReviewListProvider);
      await ref.read(discussionReviewListProvider.future);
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
                  child: Text(
                    AppLocalizations.of(context).reviewDiscussionQueueEmpty,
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
      child: SimpleList<DiscussionItem>(
        items: state.items,
        hasMore: state.hasMore,
        onLoadMore: () =>
            ref.read(discussionReviewListProvider.notifier).loadMore(),
        builder: (context, item) => _DiscussionTile(item: item),
      ),
    );
  }
}

class _DiscussionTile extends StatelessWidget {
  const _DiscussionTile({required this.item});

  final DiscussionItem item;

  @override
  Widget build(BuildContext context) {
    final preview = (item.body ?? '').trim();
    final name = displayPublicAccountLabel(
      displayName: item.displayName,
      username: item.username,
    );
    final thumb = item.images.isNotEmpty
        ? item.images.first.displaySource
        : null;
    final thumbUrl = thumb == null ? null : (displayImageUrl(thumb) ?? thumb);
    final theme = context.theme;
    final when = item.createdAt.isNotEmpty
        ? formatRelativeCompact(DateTime.tryParse(item.createdAt))
        : '';
    final extra = [
      if (when.isNotEmpty) when,
      if (item.linkUrl != null && item.linkUrl!.isNotEmpty) AppLocalizations.of(context).reviewDiscussionHasLink,
    ].join(' · ');
    final title = preview.isEmpty
        ? AppLocalizations.of(context).reviewDiscussionNoText
        : preview;
    return SimpleListRow(
      leading: SizedBox.square(
        dimension: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.muted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            FLucideIcons.messageSquare,
            size: 20,
            color: theme.colors.mutedForeground,
          ),
        ),
      ),
      title: title,
      subtitle: Row(
        children: [
          Flexible(
            child: PublicAccountName(
              label: name,
              isVerifier: item.isVerifier,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
          if (extra.isNotEmpty)
            Text(
              ' · $extra',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
        ],
      ),
      trailing: thumbUrl == null
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 40,
                height: 40,
                child: CachedNetworkImageWithFallback(
                  imageUrl: thumbUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
      onTap: () => context.push(ReviewRouter.discussionDetailPath(item.id)),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              FTileGroup(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < itemCount; i++) const _SkeletonTile(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget with FTileMixin {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return FTile(
      title: Text(AppLocalizations.of(context).reviewDiscussionSkeletonExcerpt),
      subtitle: Text(AppLocalizations.of(context).reviewDiscussionSkeletonMeta),
    );
  }
}
