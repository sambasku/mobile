import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../shared/widgets/interaction_motion.dart';
import '../../../../core/cache/cache_key.dart';
import '../../../../core/cache/cache_providers.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/use_scroll_collapse.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../../../core/widgets/notification_header_action.dart';
import '../../../../core/widgets/search_header_action.dart';
import '../../../../core/widgets/shell_orientation.dart';
import '../../../../core/widgets/theme_toggle_header_action.dart';
import '../../../../shared/widgets/back_to_top_button.dart';
import '../../../activity/domain/entities/feed_activity_item.dart';
import '../../../activity/domain/home_feed_chip.dart';
import '../../../activity/presentation/providers/activity_feed_providers.dart';
import '../../../activity/presentation/activity_labels.dart';
import '../../../activity/presentation/providers/announcement_detail_provider.dart';
import '../../../activity/presentation/providers/home_hashtag_trending_provider.dart';
import '../../../activity/presentation/widgets/activity_feed_list_divider.dart';
import '../../../activity/presentation/widgets/activity_feed_tile.dart';
import '../../../activity/presentation/widgets/pinned_home_banner.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../bekesah/bekesah_router.dart';
import '../../../bekesah/domain/bekesah_models.dart';
import '../../../bekesah/presentation/providers/bekesah_feed_provider.dart';
import '../../../bekesah/presentation/widgets/bekesah_card.dart';
import '../../../hot_topics/presentation/providers/hot_topics_providers.dart';
import '../../../../shared/profile/profile_covers_provider.dart';
import '../../../hot_topics/presentation/widgets/hot_topics_card.dart';
import '../../../chat/presentation/providers/chat_unread_provider.dart';
import '../../../jinye/data/jinye_providers.dart';
import '../../../jinye/presentation/widgets/jinye_circle_strip.dart';
import '../../../search_hub/domain/search_hub_models.dart';
import '../../../search_hub/presentation/search_hub_navigation.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show ProfileActivityChipsHeader;
import '../providers/word_of_day_providers.dart';
import '../widgets/action_chips_row.dart';
import '../widgets/word_of_day_card.dart';

/// Durasi semua layer animasi header (tinggi, slide, fade, gap).
const _headerAnimDuration = Duration(milliseconds: 280);

/// Jarak jari untuk menutup penuh blok header (tile ikon 1:1 kecil + label
/// di bawah, scroll horizontal).
const _headerCollapseDistance = 78.0;

/// Key blok header collaps (dipakai test untuk menemukan blok ini).
const _headerCollapseKey = ValueKey('header_collapse');

/// Gutter manual horizontal beranda: shell childPad dimatikan demi carousel
/// pengumuman yang full-bleed, jadi tiap seksi non-carousel memasang sendiri.
const _hPad = EdgeInsets.symmetric(horizontal: 12);

/// Tab HOME: feed lintas aktivitas publik + Kata Hari Ini.
class HomeSearchPage extends HookConsumerWidget {
  const HomeSearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Chip: Semua / Rekomendasi / Trending / Bekesah / Pengumuman.
    final selectedChip = useState(HomeFeedChip.all);
    final activityCategory = selectedChip.value.activityCategory;
    final state = activityCategory == null
        ? const ActivityFeedState()
        : ref.watch(activityFeedProvider(activityCategory));
    final scroll = useScrollController();

    // Animation, bukan double: halaman tidak rebuild tiap frame scroll.
    // Align.heightFactor hanya mengubah ukuran slot; constraint anak tetap
    // longgar, jadi FTileGroup tidak di-layout ulang tiap frame.
    final reduced = MediaQuery.disableAnimationsOf(context);
    final collapse = useScrollCollapse(
      scroll,
      distance: _headerCollapseDistance,
      duration: reduced ? Duration.zero : _headerAnimDuration,
    );

    final lastDayId = useRef<String?>(null);
    final wotdResolvedOnce = useRef(false);
    final wotdAsync = ref.watch(wordOfDayProvider);
    final wotdData = wotdAsync.asData;
    if (wotdData != null || wotdAsync.hasError) {
      wotdResolvedOnce.value = true;
      if (wotdData != null) {
        lastDayId.value = wotdData.value?.word.id;
      }
    }
    final dayId = lastDayId.value;
    final feedReady = wotdResolvedOnce.value;

    useOnAppLifecycleStateChange((previous, current) {
      if (current != AppLifecycleState.resumed) return;
      if (previous == null || previous == AppLifecycleState.resumed) return;
      ref.invalidate(wordOfDayProvider);
      // Pengumuman pinned bisa expired saat app di background; invalidate
      // (data lama tetap tampil selagi reload, tanpa skeleton berkedip).
      ref.invalidate(pinnedAnnouncementsProvider);
      ref.invalidate(hotTopicsProvider);
      final chip = selectedChip.value;
      final cat = chip.activityCategory;
      if (cat != null) {
        ref.read(activityFeedProvider(cat).notifier).load();
      } else if (chip.isHashtagPanel) {
        unawaited(ref.read(homeHashtagTrendingProvider.notifier).reload());
      } else if (chip.isBekesahPanel) {
        ref.invalidate(bekesahFeedProvider);
      }
      // Badge Diskusi (#360): sinkron pesan yang masuk saat di background.
      unawaited(ref.read(chatUnreadProvider.notifier).refresh());
    });

    useEffect(() {
      void listener() {
        if (!scroll.hasClients) return;
        if (scroll.position.maxScrollExtent - scroll.position.pixels >= 200) {
          return;
        }
        final chip = selectedChip.value;
        final cat = chip.activityCategory;
        if (cat != null) {
          ref.read(activityFeedProvider(cat).notifier).loadMore();
        } else if (chip.isBekesahPanel) {
          unawaited(ref.read(bekesahFeedProvider.notifier).loadMore());
        }
      }

      scroll.addListener(listener);
      return () => scroll.removeListener(listener);
    }, [scroll, selectedChip.value]);

    final landscape = isLandscapeOf(context);
    final content = Column(
      children: [
        // Landscape: wordmark + tema + lonceng ada di header sidebar shell.
        if (!landscape)
          const FHeader(
            title: BrandWordmark(),
            suffixes: [
              ThemeToggleHeaderAction(),
              SearchHeaderAction(),
              NotificationHeaderAction(),
            ],
          ),
        // Landscape: tile aksi pindah ke rail vertikal di kiri konten.
        if (!landscape)
          AnimatedBuilder(
            animation: collapse,
            builder: (context, child) {
              final t = collapse.value;
              return ClipRect(
                child: Align(
                  key: _headerCollapseKey,
                  alignment: Alignment.topCenter,
                  heightFactor: 1 - t,
                  child: Transform.translate(
                    offset: Offset(0, reduced ? 0 : -12 * t),
                    child: IgnorePointer(
                      ignoring: t > 0.5,
                      child: Opacity(
                        opacity: reduced ? 1 : (1 - t * 1.4).clamp(0.0, 1.0),
                        child: child,
                      ),
                    ),
                  ),
                ),
              );
            },
            child: const RepaintBoundary(
              child: Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: ActionChipsRow(),
              ),
            ),
          ),
        if (!landscape)
          AnimatedBuilder(
            animation: collapse,
            builder: (context, _) => SizedBox(height: 4 * (1 - collapse.value)),
          ),
        Expanded(
          child: _buildBody(
            context,
            ref,
            state,
            scroll,
            dayId: dayId,
            feedReady: feedReady,
            chip: selectedChip.value,
            onChipChanged: (next) {
              if (next == selectedChip.value) return;
              HapticFeedback.selectionClick();
              final cat = next.activityCategory;
              if (cat != null) {
                // Lazy: activity chip fetch saat pertama di-tap.
                ref.read(activityFeedProvider(cat).notifier).ensureLoaded();
              } else if (next.isHashtagPanel) {
                final trending = ref.read(homeHashtagTrendingProvider);
                if (!trending.hasValue || trending.hasError) {
                  unawaited(
                    ref.read(homeHashtagTrendingProvider.notifier).reload(),
                  );
                }
              } else if (next.isBekesahPanel) {
                final feed = ref.read(bekesahFeedProvider);
                if (!feed.hasValue || feed.hasError) {
                  ref.invalidate(bekesahFeedProvider);
                }
                unawaited(AnalyticsService.instance.logBekesahOpen());
              }
              AnalyticsService.instance.log(
                AnalyticsEvents.feedFilter,
                params: {'category': next.analyticsKey},
              );
              selectedChip.value = next;
            },
          ),
        ),
      ],
    );

    if (!landscape) return content;
    return Row(
      children: [
        const ActionChipsRail(),
        Expanded(child: content),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    ActivityFeedState state,
    ScrollController scroll, {
    required String? dayId,
    required bool feedReady,
    required HomeFeedChip chip,
    required ValueChanged<HomeFeedChip> onChipChanged,
  }) {
    // Chip selalu dirender; body = activity / hashtag / bekesah panel.
    final isHashtag = chip.isHashtagPanel;
    final isBekesah = chip.isBekesahPanel;
    final isCustomPanel = isHashtag || isBekesah;
    final items = !isCustomPanel && feedReady
        ? [
            for (final item in state.items)
              if (!_isWordOfDayDuplicate(item, dayId)) item,
          ]
        : const <FeedActivityItem>[];

    final hasError = !isCustomPanel && state.errorMessage != null;
    final bodyCount = items.length + (state.isLoadingMore ? 1 : 0);

    return ScrollWithBackToTop(
      controller: scroll,
      child: RefreshIndicator(
        onRefresh: () => _refresh(ref, chip),
        child: CustomScrollView(
          controller: scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(padding: _hPad, child: WordOfDayCard()),
            ),
            const SliverToBoxAdapter(child: PinnedHomeBanner()),
            const SliverToBoxAdapter(child: HotTopicsCard()),
            const SliverToBoxAdapter(child: JinyeCircleStrip()),
            SliverPersistentHeader(
              pinned: true,
              delegate: ProfileActivityChipsHeader(
                title: Text(
                  AppLocalizations.of(context).dictRecentActivity,
                  style: context.theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.theme.colors.foreground,
                  ),
                ),
                child: _HomeFeedChips(
                  selected: chip,
                  onChanged: onChipChanged,
                ),
              ),
            ),
            if (isHashtag)
              ..._hashtagTrendingSlivers(context, ref)
            else if (isBekesah)
              ..._bekesahFeedSlivers(context, ref)
            else ...[
              if (hasError)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: FAlert(
                      variant: FAlertVariant.destructive,
                      title: Text(state.errorMessage!),
                    ),
                  ),
                ),
              if (!feedReady || !state.hasLoaded)
                const SliverToBoxAdapter(child: _FeedListSkeleton())
              else if (items.isEmpty && state.errorMessage == null)
                const SliverToBoxAdapter(child: _EmptyFeed())
              else
                SliverList.builder(
                  itemCount: bodyCount,
                  itemBuilder: (context, bodyIndex) {
                    if (bodyIndex >= items.length) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 12, bottom: 8),
                        child: Center(child: FCircularProgress()),
                      );
                    }
                    return Padding(
                      padding: _hPad,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ActivityFeedTile(item: items[bodyIndex]),
                          if (bodyIndex != items.length - 1)
                            const ActivityFeedListDivider(),
                        ],
                      ),
                    );
                  },
                ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }

  List<Widget> _bekesahFeedSlivers(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider).value;
    if (auth?.isAuth != true) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
            child: Column(
              children: [
                Text(
                  l10n.bekesahLoginRequired,
                  textAlign: TextAlign.center,
                  style: context.theme.typography.body.md.copyWith(
                    color: context.theme.colors.mutedForeground,
                  ),
                ),
                const Gap(12),
                FButton(
                  onPress: () => context.push('/login'),
                  child: Text(l10n.commonLoginRequiredShort),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    final async = ref.watch(bekesahFeedProvider);
    return async.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => [const SliverToBoxAdapter(child: _FeedListSkeleton())],
      error: (error, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              children: [
                FAlert(
                  variant: FAlertVariant.destructive,
                  title: Text(
                    error is BekesahFailure
                        ? error.message
                        : l10n.bekesahLoadFailed,
                  ),
                ),
                const Gap(8),
                FButton(
                  onPress: () => ref.invalidate(bekesahFeedProvider),
                  child: Text(l10n.bekesahRetry),
                ),
              ],
            ),
          ),
        ),
      ],
      data: (feed) {
        if (feed.items.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Text(
                  l10n.bekesahEmptyFollowing,
                  textAlign: TextAlign.center,
                  style: context.theme.typography.body.md.copyWith(
                    color: context.theme.colors.mutedForeground,
                  ),
                ),
              ),
            ),
          ];
        }
        final count = feed.items.length + (feed.isLoadingMore ? 1 : 0);
        return [
          SliverList.builder(
            itemCount: count,
            itemBuilder: (context, index) {
              if (index >= feed.items.length) {
                return const Padding(
                  padding: EdgeInsets.only(top: 12, bottom: 8),
                  child: Center(child: FCircularProgress()),
                );
              }
              final card = feed.items[index];
              final last = index >= feed.items.length - 1;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BekesahCardTile(
                    card: card,
                    onTap: () => context.push(BekesahRouter.detailPath(card.id)),
                  ),
                  if (!last)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: ActivityFeedListDivider(),
                    ),
                ],
              );
            },
          ),
        ];
      },
    );
  }

  List<Widget> _hashtagTrendingSlivers(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(homeHashtagTrendingProvider);
    return async.when(
      loading: () => [const SliverToBoxAdapter(child: _FeedListSkeleton())],
      error: (_, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              children: [
                FAlert(
                  variant: FAlertVariant.destructive,
                  title: Text(l10n.feedHashtagTrendingError),
                ),
                const Gap(8),
                FButton(
                  onPress: () =>
                      ref.read(homeHashtagTrendingProvider.notifier).reload(),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
        ),
      ],
      data: (tags) {
        if (tags.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48),
                child: Text(
                  l10n.searchHubEmptyTrending,
                  textAlign: TextAlign.center,
                  style: context.theme.typography.body.md.copyWith(
                    color: context.theme.colors.mutedForeground,
                  ),
                ),
              ),
            ),
          ];
        }
        return [
          SliverList.separated(
            itemCount: tags.length,
            separatorBuilder: (_, _) => const Padding(
              padding: _hPad,
              child: ActivityFeedListDivider(),
            ),
            itemBuilder: (context, i) => Padding(
              padding: _hPad,
              child: _HomeTrendingHashtagTile(item: tags[i]),
            ),
          ),
        ];
      },
    );
  }

  static bool _isWordOfDayDuplicate(FeedActivityItem item, String? dayId) {
    if (dayId == null || dayId.isEmpty) return false;
    if (item.kind != FeedActivityKind.word) return false;
    return item.target?.type == 'word' && item.target?.id == dayId;
  }

  Future<void> _refresh(WidgetRef ref, HomeFeedChip chip) async {
    final store = ref.read(responseCacheStoreProvider);
    await store.delete(
      buildCacheKey(method: 'GET', path: '/api/v1/words/today'),
    );
    await store.delete(
      buildCacheKey(method: 'GET', path: '/api/v1/about/profile-covers'),
    );
    await store.deleteByPrefix('GET|/api/v1/activity');
    ref.invalidate(wordOfDayProvider);
    ref.invalidate(profileCoversProvider);
    ref.invalidate(pinnedAnnouncementsProvider);
    ref.invalidate(hotTopicsProvider);
    ref.invalidate(jinyeCirclesProvider);
    final cat = chip.activityCategory;
    Future<void> panelRefresh() async {
      if (cat != null) {
        await ref
            .read(activityFeedProvider(cat).notifier)
            .load(forceRefresh: true);
      } else if (chip.isHashtagPanel) {
        await ref.read(homeHashtagTrendingProvider.notifier).reload();
      } else if (chip.isBekesahPanel) {
        ref.invalidate(bekesahFeedProvider);
        try {
          await ref.read(bekesahFeedProvider.future);
        } catch (_) {
          // Error tampil di panel.
        }
      }
    }

    await Future.wait([
      panelRefresh(),
      ref.read(wordOfDayProvider.future),
      ref.read(hotTopicsProvider.future),
    ]);
  }
}

/// Chip strip beranda: Semua / Rekomendasi / Trending / Bekesah / Pengumuman.
class _HomeFeedChips extends StatelessWidget {
  const _HomeFeedChips({required this.selected, this.onChanged});

  final HomeFeedChip selected;
  final ValueChanged<HomeFeedChip>? onChanged;

  static const double height = 32;

  @override
  Widget build(BuildContext context) {
    final chips = HomeFeedChip.homeStrip;
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('feed_category_chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
        itemCount: chips.length,
        // 5 chip: Gap 6 + padding FBadge terasa longgar; rapatkan ke 4.
        separatorBuilder: (_, _) => const Gap(4),
        itemBuilder: (context, i) {
          final chip = chips[i];
          final isSelected = chip == selected;
          return MotionFilterChip(
            selected: isSelected,
            onPress: onChanged == null ? null : () => onChanged!(chip),
            label: homeFeedChipLabel(AppLocalizations.of(context), chip),
          );
        },
      ),
    );
  }
}

class _HomeTrendingHashtagTile extends StatelessWidget {
  const _HomeTrendingHashtagTile({required this.item});

  final TrendingHashtag item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return FTappable(
      onPress: () {
        unawaited(
          AnalyticsService.instance.logHashtagTrendingTap(tag: item.tag),
        );
        openTrendingHashtag(context, item.tag);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(
              FLucideIcons.hash,
              size: 16,
              color: theme.colors.mutedForeground,
            ),
            const Gap(8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '#${item.tag}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (item.recentAuthors > 0) ...[
                    const Gap(2),
                    Text(
                      l10n.searchHubTrendingAuthors(item.recentAuthors),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            FLucideIcons.bookOpen,
            size: 36,
            color: theme.colors.mutedForeground,
          ),
          const Gap(8),
          Text(
            AppLocalizations.of(context).dictNoActivity,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              color: theme.colors.foreground,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedListSkeleton extends StatelessWidget {
  const _FeedListSkeleton();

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

    final placeholder = FeedActivityItem(
      id: 'skeleton',
      kind: FeedActivityKind.comment,
      createdAt: DateTime.now().toIso8601String(),
      body: AppLocalizations.of(context).dictActivitySkeletonLine,
      actor: FeedActivityActor(
        username: 'warga',
        displayName: AppLocalizations.of(context).dictCitizenFallback,
      ),
      subtitle: AppLocalizations.of(context).dictActivitySkeletonSubtitle,
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: Padding(
            padding: _hPad,
            child: Column(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  ActivityFeedTile(item: placeholder),
                  if (i != 3) const ActivityFeedListDivider(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
