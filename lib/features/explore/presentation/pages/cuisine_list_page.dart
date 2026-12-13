import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../../usaha/usaha_router.dart';
import '../../domain/entities/cuisine.dart';
import '../../explore_router.dart';
import '../providers/cuisine_providers.dart';

/// Grid 3 kolom: foto kotak 1:1, nama selalu 2 baris - seragam dengan
/// halaman wisata (`place_list_page.dart`).
const _cuisineGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 3,
  mainAxisSpacing: 12,
  crossAxisSpacing: 8,
  childAspectRatio: 0.7,
);

/// Daftar kuliner dari API `/api/v1/culinary/cuisines`. Data soft-fail:
/// gagal = tombol coba lagi.
///
/// Struktur ala komunitas: hero cover full-bleed (appbar transparan) +
/// search pinned di bawah bar melayang + grid.
class CuisineListPage extends ConsumerStatefulWidget {
  const CuisineListPage({super.key});

  @override
  ConsumerState<CuisineListPage> createState() => _CuisineListPageState();
}

class _CuisineListPageState extends ConsumerState<CuisineListPage> {
  String _query = '';
  Timer? _debounce;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logCuisineListOpen());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearchChanged(TextEditingValue value) {
    final text = value.text;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = text);
    });
  }

  Future<void> _reload() async {
    // Fetch dulu, baru invalidate - skipLoadingOnReload menjaga grid
    // (dan RefreshIndicator) tetap terpasang selama reload.
    await ref.read(cuisineRefreshProvider.future);
    ref.invalidate(cuisineProvider);
    await ref.read(cuisineProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cuisineAsync = ref.watch(cuisineProvider);
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: false,
        child: ProfileHeroShell(
          showBack: true,
          onBack: () =>
              context.canPop() ? context.pop() : context.go('/explore'),
          backLabel: l10n.commonBack,
          coverHeight: ProfileIdentityHeader.coverHeightOf(
            ProfileHeaderVariant.compact,
            MediaQuery.sizeOf(context).width,
          ),
          title: l10n.cuisineListTitle,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.store,
              tooltip: l10n.usahaTitle,
              onPress: () => context.push(UsahaRouter.list.path),
            ),
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.culinaryProposalsTitle,
              onPress: () => context.push(ExploreRouter.cuisineProposals.path),
            ),
            ProfileHeroAction(
              icon: FLucideIcons.plus,
              tooltip: l10n.cuisinePropose,
              onPress: () => context.push(ExploreRouter.cuisineContribute.path),
            ),
          ],
          compactActions: true,
          scrollView: RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileBarClearanceHeader(height: barOffset),
                ),
                SliverToBoxAdapter(
                  child: OverlapAboveBox(
                    overlap: barOffset,
                    child: CoverHero(
                      asset: 'assets/images/cuisine/hero.webp',
                      title: l10n.cuisineListTitle,
                      subtitle: l10n.cuisineListSubtitle,
                      semanticLabel: l10n.cuisineHeroSemantics,
                    ),
                  ),
                ),
                // Search pinned: menempel di bawah bar melayang saat scroll.
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SearchHeader(searchField: _buildSearchField(l10n)),
                ),
                ...cuisineAsync.when(
                  skipLoadingOnReload: true,
                  loading: () => [
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: _SkeletonGrid(),
                      ),
                    ),
                  ],
                  error: (_, _) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _ErrorBody(onRetry: _reload),
                    ),
                  ],
                  data: (items) {
                    if (items == null) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _ErrorBody(onRetry: _reload),
                        ),
                      ];
                    }
                    if (items.isEmpty) {
                      return [
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyBody(),
                        ),
                      ];
                    }
                    final q = _query.trim().toLowerCase();
                    final filtered = q.isEmpty
                        ? items
                        : items
                              .where((k) => k.name.toLowerCase().contains(q))
                              .toList();
                    if (filtered.isEmpty) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                l10n.cuisineListNoMatch,
                                textAlign: TextAlign.center,
                                style: context.theme.typography.body.sm
                                    .copyWith(
                                      color: context
                                          .theme
                                          .colors
                                          .mutedForeground,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ];
                    }
                    return [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverGrid(
                          gridDelegate: _cuisineGridDelegate,
                          delegate: SliverChildBuilderDelegate(
                            (context, i) =>
                                _CuisineGridTile(cuisine: filtered[i]),
                            childCount: filtered.length,
                          ),
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    child: FTextField(
      control: FTextFieldControl.managed(onChange: _onSearchChanged),
      hint: l10n.cuisineListSearchHint,
      textInputAction: TextInputAction.search,
      clearable: (value) => value.text.isNotEmpty,
      prefixBuilder: (context, style, variants) => FTextField.prefixIconBuilder(
        context,
        style,
        variants,
        const Icon(FLucideIcons.search),
      ),
    ),
  );
}

/// Delegate pinned: search field menempel di bawah bar melayang.
class _SearchHeader extends SliverPersistentHeaderDelegate {
  const _SearchHeader({required this.searchField});

  final Widget searchField;

  static const double _height = 60;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return ColoredBox(
      color: context.theme.colors.background,
      child: searchField,
    );
  }

  @override
  bool shouldRebuild(_SearchHeader oldDelegate) => true;
}

/// Tile grid kuliner - bentuk sama dengan `_PlaceGridTile` di wisata.
class _CuisineGridTile extends StatelessWidget {
  const _CuisineGridTile({required this.cuisine});

  final Cuisine cuisine;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cover = cuisine.cover;
    final titleStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
    final titleHeight = (titleStyle.fontSize ?? 12) * 1.25 * 2;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => context.push('/explore/cuisine/${cuisine.slug}'),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: cover == null
                    ? ColoredBox(
                        color: theme.colors.muted,
                        child: Icon(
                          FLucideIcons.utensilsCrossed,
                          size: 28,
                          color: theme.colors.mutedForeground,
                        ),
                      )
                    : CachedNetworkImageWithFallback(
                        imageUrl:
                            displayImageUrl(cover.url, width: 360) ?? cover.url,
                        fallbackUrl: cover.url,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const Gap(6),
            SizedBox(
              height: titleHeight,
              child: Text(
                cuisine.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FAlert(
              title: Text(l10n.culinaryLoadFailed),
              subtitle: Text(l10n.culinaryConnectionFailed),
            ),
            const Gap(16),
            FButton(onPress: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}

/// Skeleton grid kuliner - bentuk mirip konten asli supaya transisi
/// loading → konten/gagal tidak "loncat".
class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: isDark
            ? muted.withValues(alpha: 0.35)
            : const Color(0xFFE7E7EA),
        highlightColor: isDark
            ? muted.withValues(alpha: 0.55)
            : const Color(0xFFF4F4F5),
        duration: const Duration(milliseconds: 1500),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: _cuisineGridDelegate,
        itemCount: 9,
        itemBuilder: (_, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Bone(
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
            Gap(6),
            Bone(width: double.infinity, height: 12),
            Gap(4),
            Bone(width: 72, height: 12),
          ],
        ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.utensilsCrossed,
            size: 48,
            color: theme.colors.primary,
          ),
          const Gap(16),
          Text(
            l10n.cuisineListEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.typography.body.lg.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(8),
          Text(
            l10n.cuisineListEmptyBody,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
