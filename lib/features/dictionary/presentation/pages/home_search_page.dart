import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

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
import '../../../activity/data/activity_feed_repository.dart' show FeedCategory;
import '../../../activity/presentation/providers/activity_feed_providers.dart';
import '../../../activity/presentation/activity_labels.dart';
import '../../../activity/presentation/providers/announcement_detail_provider.dart';
import '../../../activity/presentation/widgets/activity_feed_tile.dart';
import '../../../activity/presentation/widgets/pinned_home_banner.dart';
import '../../../hot_topics/presentation/providers/hot_topics_providers.dart';
import '../../../../shared/profile/profile_covers_provider.dart';
import '../../../hot_topics/presentation/widgets/hot_topics_card.dart';
import '../../../chat/presentation/providers/chat_unread_provider.dart';
import '../../../jinye/data/jinye_providers.dart';
import '../../../jinye/presentation/widgets/jinye_circle_strip.dart';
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
    // #193: kategori chips dipisah dari state feed. `useState` milik halaman
    // (bukan provider) - pindah tab tidak butuh hidup lintas halaman.
    final selectedCategory = useState(FeedCategory.all);
    final state = ref.watch(activityFeedProvider(selectedCategory.value));
    final scroll = useScrollController();

    // Animation, bukan double: halaman tidak rebuild tiap frame scroll.
    // Align.heightFactor hanya mengubah ukuran slot; constraint anak tetap
    // longgar, jadi FTileGroup tidak di-layout ulang tiap frame.
    final collapse = useScrollCollapse(
      scroll,
      distance: _headerCollapseDistance,
      duration: _headerAnimDuration,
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
      ref.read(activityFeedProvider(selectedCategory.value).notifier).load();
      // Badge Diskusi (#360): sinkron pesan yang masuk saat di background.
      unawaited(ref.read(chatUnreadProvider.notifier).refresh());
    });

    useEffect(() {
      void listener() {
        if (!scroll.hasClients) return;
        if (scroll.position.maxScrollExtent - scroll.position.pixels < 200) {
          ref
              .read(activityFeedProvider(selectedCategory.value).notifier)
              .loadMore();
        }
      }

      scroll.addListener(listener);
      return () => scroll.removeListener(listener);
    }, [scroll, selectedCategory.value]);

    final landscape = isLandscapeOf(context);
    final content = Column(
      children: [
        // Landscape: wordmark + tema + lonceng ada di header sidebar shell.
        if (!landscape)
          const Padding(
            padding: _hPad,
            child: FHeader(
              title: BrandWordmark(),
              suffixes: [
                ThemeToggleHeaderAction(),
                SearchHeaderAction(),
                NotificationHeaderAction(),
              ],
            ),
          ),
        // Landscape: tile aksi pindah ke rail vertikal di kiri konten.
        if (!landscape)
          AnimatedBuilder(
            animation: collapse,
            builder: (context, child) {
              final t = collapse.value;
              return Align(
                key: _headerCollapseKey,
                alignment: Alignment.topCenter,
                heightFactor: 1 - t,
                child: ClipRect(
                  child: IgnorePointer(
                    ignoring: t > 0.5,
                    child: Opacity(
                      opacity: (1 - t * 1.4).clamp(0.0, 1.0),
                      child: child,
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
            category: selectedCategory.value,
            onCategoryChanged: (next) {
              if (next == selectedCategory.value) return;
              // Feedback taktil: ganti filter terasa instan di jari.
              HapticFeedback.selectionClick();
              // Lazy: chip kategori hanya fetch saat PERTAMA di-tap.
              // Kategori yang sudah pernah dimuat = nol request.
              ref.read(activityFeedProvider(next).notifier).ensureLoaded();
              AnalyticsService.instance.log(
                AnalyticsEvents.feedFilter,
                params: {'category': next.wire},
              );
              selectedCategory.value = next;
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
    required FeedCategory category,
    required ValueChanged<FeedCategory> onCategoryChanged,
  }) {
    // #193: chip kategori SELALU dirender (bukan diganti skeleton). Dulu
    // kategori yang belum pernah dimuat mengganti seluruh scroll view dengan
    // skeleton yang chipnya hard-code "Semua" + disabled -> saat user pilih
    // chip lain, pilihan terlihat "balik ke Semua" dan chips tak bisa
    // di-tap (persis seperti error). Kini hanya BODY yang skeleton.
    final items = feedReady
        ? [
            for (final item in state.items)
              if (!_isWordOfDayDuplicate(item, dayId)) item,
          ]
        : const <FeedActivityItem>[];

    final hasError = state.errorMessage != null;
    final showPlaceholder =
        !feedReady || (items.isEmpty && state.errorMessage == null);
    // Feed = CustomScrollView (bukan ListView) supaya baris chip kategori
    // bisa PIN di bawah app bar saat scroll (lihat PinnedHeaderSliver).
    final bodyCount = showPlaceholder
        ? 1
        : items.length + (state.isLoadingMore ? 1 : 0);

    // #201: Stack + tombol kembali ke atas (muncul setelah scroll).
    return ScrollWithBackToTop(
      controller: scroll,
      child: RefreshIndicator(
        onRefresh: () => _refresh(ref, category),
        child: CustomScrollView(
          controller: scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(padding: _hPad, child: WordOfDayCard()),
            ),
            const SliverToBoxAdapter(child: PinnedHomeBanner()),
            const SliverToBoxAdapter(child: HotTopicsCard()),
            // Circle tepat di atas heading Aktivitas terbaru (#399).
            const SliverToBoxAdapter(child: JinyeCircleStrip()),
            // Judul + chip satu blok latar (sama profil publik #193).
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
                child: _FeedCategoryChips(
                  selected: category,
                  onChanged: onCategoryChanged,
                ),
              ),
            ),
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
                          Divider(
                            height: 1,
                            color: context.theme.colors.border.withValues(
                              alpha: 0.5,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }

  static bool _isWordOfDayDuplicate(FeedActivityItem item, String? dayId) {
    if (dayId == null || dayId.isEmpty) return false;
    if (item.kind != FeedActivityKind.word) return false;
    return item.target?.type == 'word' && item.target?.id == dayId;
  }

  Future<void> _refresh(WidgetRef ref, FeedCategory category) async {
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
    await Future.wait([
      ref
          .read(activityFeedProvider(category).notifier)
          .load(forceRefresh: true),
      ref.read(wordOfDayProvider.future),
      ref.read(hotTopicsProvider.future),
    ]);
  }
}

/// #193: chips kategori feed beranda. Full-bleed (tanpa _hPad) + scroll
/// horizontal: chip terakhir tidak terpotong gutter, tepi kiri rata layar.
class _FeedCategoryChips extends StatelessWidget {
  const _FeedCategoryChips({required this.selected, this.onChanged});

  final FeedCategory selected;

  /// Null = mode statis (dipakai skeleton: render tanpa aksi).
  final ValueChanged<FeedCategory>? onChanged;

  /// Tinggi baris chip (dipakai delegate pinned).
  static const double height = 32;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        // Key khusus test: ada ListView lain di halaman (feed vertical).
        key: const ValueKey('feed_category_chips'),
        scrollDirection: Axis.horizontal,
        // padding asimetris: kiri/kanan 12 sejajar gutter konten, tapi chip
        // bisa scroll melewati gutter (clamping ScrollView, bukan viewport
        // terpotong).
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
        itemCount: FeedCategory.values.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final category = FeedCategory.values[i];
          final isSelected = category == selected;
          // Pill rounded sama chip label Seksual ([FBadge]), bukan FButton.
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onChanged == null ? null : () => onChanged!(category),
            child: FBadge(
              variant: isSelected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(
                feedCategoryLabel(AppLocalizations.of(context), category),
              ),
            ),
          );
        },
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
                  if (i != 3)
                    Divider(
                      height: 1,
                      color: context.theme.colors.border.withValues(
                        alpha: 0.5,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
