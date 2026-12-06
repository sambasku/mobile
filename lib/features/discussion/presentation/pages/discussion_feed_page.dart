import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/cache/cache_providers.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/utils/format_number.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/back_to_top_button.dart';
import '../../../../shared/widgets/public_account_name.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../vote/presentation/widgets/vote_buttons.dart';
import '../../domain/discussion_models.dart';
import '../../discussion_router.dart';
import '../providers/discussion_list_providers.dart';
import '../widgets/discussion_image_thumb.dart';
import 'dart:async';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';

/// Isi tab Ruang Diskusi (feed). Chrome hub ada di [DiscussionHubShell].
class DiscussionRoomsPage extends HookConsumerWidget {
  const DiscussionRoomsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(discussionFeedProvider);
    final sortState = ref.watch(discussionFeedSortProvider);
    final scroll = useScrollController();

    useEffect(() {
      unawaited(AnalyticsService.instance.logDiscussionView());
      return null;
    }, const []);

    Future<void> applySortChange(VoidCallback mutate) async {
      // Hapus cache dulu supaya rebuild (watch sort) tidak dapat halaman lama.
      await ref
          .read(responseCacheStoreProvider)
          .deleteByPrefix('GET|/api/v1/discussions');
      mutate();
    }

    useEffect(() {
      void listener() {
        if (!scroll.hasClients) return;
        if (scroll.position.maxScrollExtent - scroll.position.pixels < 200) {
          ref.read(discussionFeedProvider.notifier).loadMore();
        }
      }

      scroll.addListener(listener);
      return () => scroll.removeListener(listener);
    }, [scroll]);

    return ScrollWithBackToTop(
      controller: scroll,
      child: RefreshIndicator(
        onRefresh: () async {
          await ref
              .read(responseCacheStoreProvider)
              .deleteByPrefix('GET|/api/v1/discussions');
          ref.invalidate(discussionFeedProvider);
          await ref.read(discussionFeedProvider.future);
        },
        child: async.when(
          // Sort/refresh: tetap tampilkan data lama, jangan flash skeleton.
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => const _FeedSkeleton(),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 24),
            children: [
              const _NewThreadComposer(),
              const Gap(24),
              Icon(
                FLucideIcons.circleAlert,
                size: 40,
                color: context.theme.colors.mutedForeground,
              ),
              const Gap(10),
              Text(
                error is DiscussionFailure
                    ? error.message
                    : AppLocalizations.of(context).discussionFeedLoadFailed,
                textAlign: TextAlign.center,
                style: context.theme.typography.body.sm.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
              const Gap(16),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () => ref.invalidate(discussionFeedProvider),
                child: Text(AppLocalizations.of(context).discussionFeedRetry),
              ),
            ],
          ),
          data: (state) {
                    if (state.items.isEmpty) {
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
                        children: [
                          const _NewThreadComposer(),
                          const Gap(12),
                          _SortChips(
                            sort: sortState.sort,
                            order: sortState.order,
                            onSelectSort: (s) => applySortChange(
                              () => ref
                                  .read(discussionFeedSortProvider.notifier)
                                  .selectSort(s),
                            ),
                            onToggleOrder: () => applySortChange(
                              () => ref
                                  .read(discussionFeedSortProvider.notifier)
                                  .toggleOrder(),
                            ),
                          ),
                          const Gap(24),
                          Icon(
                            FLucideIcons.messagesSquare,
                            size: 40,
                            color: context.theme.colors.mutedForeground,
                          ),
                          const Gap(10),
                          Text(
                            AppLocalizations.of(context).discussionFeedEmpty,
                            textAlign: TextAlign.center,
                            style: context.theme.typography.body.md.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Gap(6),
                          Text(
                            AppLocalizations.of(
                              context,
                            ).discussionFeedEmptyBody,
                            textAlign: TextAlign.center,
                            style: context.theme.typography.body.sm.copyWith(
                              color: context.theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                      );
                    }

                    // index 0 = composer, 1 = sort, lalu items (+ loading footer)
                    return ListView.separated(
                      controller: scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
                      itemCount:
                          state.items.length +
                          2 +
                          (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (context, index) {
                        // Pemisah hanya antar tile feed (bukan di atas composer/sort).
                        if (index < 1) return const SizedBox.shrink();
                        return Divider(
                          height: 1,
                          color: context.theme.colors.border,
                        );
                      },
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return const Padding(
                            padding: EdgeInsets.only(bottom: 6),
                            child: _NewThreadComposer(),
                          );
                        }
                        if (index == 1) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: _SortChips(
                              sort: sortState.sort,
                              order: sortState.order,
                              onSelectSort: (s) => applySortChange(
                                () => ref
                                    .read(discussionFeedSortProvider.notifier)
                                    .selectSort(s),
                              ),
                              onToggleOrder: () => applySortChange(
                                () => ref
                                    .read(discussionFeedSortProvider.notifier)
                                    .toggleOrder(),
                              ),
                            ),
                          );
                        }
                        final itemIndex = index - 2;
                        if (itemIndex >= state.items.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: FCircularProgress()),
                          );
                        }
                        return _FeedTile(item: state.items[itemIndex]);
                      },
                    );
                  },
        ),
      ),
    );
  }
}

/// Field palsu di atas feed: tap → form buat thread + autofokus deskripsi.
class _NewThreadComposer extends StatelessWidget {
  const _NewThreadComposer();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('${DiscussionRouter.create.path}?focus=1'),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colors.border),
            color: theme.colors.secondary.withValues(alpha: 0.35),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  FLucideIcons.plus,
                  size: 18,
                  color: theme.colors.mutedForeground,
                ),
                const Gap(10),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context).discussionFeedNewThread,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedTile extends ConsumerWidget {
  const _FeedTile({required this.item});

  final DiscussionItem item;

  Future<void> _toggleVote(
    BuildContext context,
    WidgetRef ref,
    int value,
  ) async {
    final auth = ref.read(authStatusProvider).value;
    if (!(auth?.isAuth ?? false)) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).discussionLoginToVote),
        variant: FToastVariant.primary,
      );
      context.push('/login');
      return;
    }
    final failure = await ref
        .read(discussionFeedProvider.notifier)
        .toggleHelpVote(item, value);
    if (failure != null && context.mounted) {
      showFToast(
        context: context,
        title: Text(failure.message),
        variant: FToastVariant.destructive,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final dateLabel = formatRelativeCompact(DateTime.tryParse(item.createdAt));
    final actorLabel = displayPublicAccountLabel(
      displayName: item.displayName,
      username: item.username,
    );
    final canOpenProfile = isLinkablePublicUsername(item.username);
    final body = item.body?.trim() ?? '';
    final images = item.images;
    final contextMeta = [
      AppLocalizations.of(context).discussionFeedTitle,
      if (images.length > 1)
        AppLocalizations.of(context).discussionFeedPhotos(images.length),
      if (item.hasAudio) AppLocalizations.of(context).discussionFeedAudio,
    ].join(' · ');

    // Satu foto 1:1 di kanan (seperti thumb ringkas; multi-foto hanya di detail).
    const thumbSize = 72.0;
    final leadImage = images.isEmpty ? null : images.first;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(DiscussionRouter.detailPath(item.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserAvatar(
                    name: actorLabel,
                    imageUrl: item.avatarUrl,
                    size: 40,
                    username: item.username,
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: PublicAccountName(
                                label: actorLabel,
                                isVerifier: item.isVerifier,
                                onTap: canOpenProfile
                                    ? () => UserProfileRouter.open(
                                        context,
                                        item.username!,
                                      )
                                    : null,
                                style: theme.typography.body.sm.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.25,
                                  color: canOpenProfile
                                      ? theme.colors.primary
                                      : theme.colors.foreground,
                                ),
                              ),
                            ),
                            if (dateLabel.isNotEmpty) ...[
                              const Gap(8),
                              Text(
                                dateLabel,
                                style: theme.typography.body.xs.copyWith(
                                  color: theme.colors.mutedForeground,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ],
                        ),
                        // Handle di baris sendiri - seragam activity feed /
                        // ThreadMessageRow (nama lalu @username).
                        if (canOpenProfile && item.username != actorLabel) ...[
                          const Gap(2),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () =>
                                UserProfileRouter.open(context, item.username!),
                            child: Text(
                              '@${item.username}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                                fontWeight: FontWeight.w500,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                        if (body.isNotEmpty) ...[
                          const Gap(4),
                          Text(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.sm.copyWith(
                              height: 1.35,
                              color: theme.colors.foreground,
                            ),
                          ),
                        ],
                        const Gap(4),
                        Text(
                          contextMeta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (leadImage != null) ...[
                    const Gap(12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: DiscussionImageThumb(
                        image: leadImage,
                        revealed: false,
                        width: thumbSize,
                        height: thumbSize,
                      ),
                    ),
                  ],
                ],
              ),
              const Gap(8),
              // GestureDetector menyerap tap vote agar tidak buka detail.
              GestureDetector(
                onTap: () {},
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(left: 52),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      VoteButtons(
                        upvotes: item.upvotes,
                        downvotes: 0,
                        myVote: item.myVote,
                        onVote: (value) => _toggleVote(context, ref, value),
                        compact: true,
                        upvoteOnly: true,
                        target: item.voteTarget,
                      ),
                      const Gap(6),
                      Row(
                        children: [
                          Semantics(
                            label: AppLocalizations.of(
                              context,
                            ).discussionRepliesCount(item.replyCount),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  FLucideIcons.messageSquare,
                                  size: 16,
                                  color: theme.colors.mutedForeground,
                                ),
                                const Gap(4),
                                Text(
                                  formatRibuan(item.replyCount),
                                  style: theme.typography.body.sm.copyWith(
                                    color: theme.colors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Gap(10),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context).discussionAlsoCurious,
                              style: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SortChips extends StatelessWidget {
  const _SortChips({
    required this.sort,
    required this.order,
    required this.onSelectSort,
    required this.onToggleOrder,
  });

  final String sort;
  final String order;
  final ValueChanged<String> onSelectSort;
  final VoidCallback onToggleOrder;

  static const _options = <String>['created', 'activity', 'votes', 'replies'];

  String _labelOf(BuildContext context, String value) {
    final l10n = AppLocalizations.of(context);
    return switch (value) {
      'activity' => l10n.discussionFeedSortActivity,
      'votes' => l10n.discussionFeedSortVotes,
      'replies' => l10n.discussionFeedSortReplies,
      _ => l10n.discussionFeedSortCreated,
    };
  }

  String _orderHint(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return order == 'asc'
        ? l10n.discussionFeedSortAsc
        : l10n.discussionFeedSortDesc;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final opt in _options)
                GestureDetector(
                  onTap: sort == opt ? null : () => onSelectSort(opt),
                  child: FBadge(
                    variant: sort == opt
                        ? FBadgeVariant.primary
                        : FBadgeVariant.secondary,
                    child: Text(_labelOf(context, opt)),
                  ),
                ),
            ],
          ),
        ),
        const Gap(8),
        Semantics(
          button: true,
          label: _orderHint(context),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onToggleOrder,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      order == 'asc'
                          ? FLucideIcons.arrowUpNarrowWide
                          : FLucideIcons.arrowDownWideNarrow,
                      size: 16,
                      color: theme.colors.primary,
                    ),
                    const Gap(4),
                    Text(
                      order == 'asc'
                          ? l10n.discussionFeedSortAscShort
                          : l10n.discussionFeedSortDescShort,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
        children: [
          // Composer stub
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Bone.circle(size: 40),
                Gap(12),
                Expanded(child: Bone(height: 40, uniRadius: 10)),
              ],
            ),
          ),
          const Gap(8),
          // Sort chips stub
          const Row(
            children: [
              Bone(width: 72, height: 28, uniRadius: 14),
              Gap(8),
              Bone(width: 64, height: 28, uniRadius: 14),
              Gap(8),
              Bone(width: 80, height: 28, uniRadius: 14),
            ],
          ),
          const Gap(8),
          for (var i = 0; i < 5; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.circle(size: 40),
                  Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.text(words: 2),
                        Gap(4),
                        Bone.multiText(lines: 2),
                        Gap(4),
                        Bone.text(words: 2),
                      ],
                    ),
                  ),
                  Gap(12),
                  Bone(width: 72, height: 72, uniRadius: 8),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
