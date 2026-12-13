import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../explore/presentation/providers/regions_providers.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../domain/entities/usaha.dart';
import '../../usaha_router.dart';
import '../providers/usaha_browse_providers.dart';
import '../providers/usaha_providers.dart';
import '../widgets/usaha_filter_sheet.dart';
import '../widgets/usaha_ui.dart';

/// Grid 3 kolom - seragam dengan wisata, kuliner, dan acara: foto kotak 1:1
/// + nama maks 2 baris.
const _usahaGridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 3,
  mainAxisSpacing: 12,
  crossAxisSpacing: 8,
  childAspectRatio: 0.7,
);

/// Direktori usaha & jasa lokal Sambas.
class UsahaListPage extends ConsumerStatefulWidget {
  const UsahaListPage({super.key});

  @override
  ConsumerState<UsahaListPage> createState() => _UsahaListPageState();
}

class _UsahaListPageState extends ConsumerState<UsahaListPage> {
  String? _categoryId;
  String? _regionId;
  String _query = '';
  final _scroll = ScrollController();
  Timer? _debounce;
  Object? _fillToken;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.removeListener(_maybeLoadMore);
    _scroll.dispose();
    super.dispose();
  }

  UsahaBrowseQuery get _browseQuery => UsahaBrowseQuery(
    categoryId: _categoryId,
    regionId: _regionId,
    q: _query.trim(),
  );

  Future<void> _openFilter() async {
    final selection = await showUsahaFilterSheet(
      context,
      selectedRegionId: _regionId,
    );
    if (!mounted || selection == null) return;
    setState(() => _regionId = selection.regionId);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _clearRegionFilter() {
    setState(() => _regionId = null);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _query = value);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final data = ref.read(usahaBrowseProvider(_browseQuery)).value;
    if (data == null ||
        !data.hasMore ||
        data.isLoadingMore ||
        data.loadMoreFailed) {
      return;
    }
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels < 200) {
      ref.read(usahaBrowseProvider(_browseQuery).notifier).loadMore();
    }
  }

  /// Halaman penuh tapi viewport belum penuh (layar besar) - paksa muat
  /// lagi sampai bisa scroll atau habis.
  void _scheduleFillCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final data = ref.read(usahaBrowseProvider(_browseQuery)).value;
      if (data == null || !data.hasMore || data.isLoadingMore) return;
      if (_scroll.position.maxScrollExtent <= _scroll.position.pixels) {
        _maybeLoadMore();
      }
    });
  }

  Future<void> _reload() => ref
      .read(usahaBrowseProvider(_browseQuery).notifier)
      .reload(keepItems: true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final browseQuery = _browseQuery;
    final browseAsync = ref.watch(usahaBrowseProvider(browseQuery));
    final categories = ref.watch(usahaCategoriesProvider).value ?? const [];
    final regionName = _regionId == null
        ? null
        : (ref.watch(regionsKecamatanProvider).value ?? const [])
              .where((r) => r.id == _regionId)
              .map((r) => r.name)
              .firstOrNull;
    final hasActiveFilter =
        _query.trim().isNotEmpty || _regionId != null || _categoryId != null;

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
          title: l10n.usahaTitle,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.listFilter,
              tooltip: l10n.usahaFilterOpen,
              onPress: _openFilter,
              badgeCount: _regionId != null ? 1 : 0,
            ),
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.usahaProposalsTitle,
              onPress: () => context.push(UsahaRouter.proposals.path),
            ),
            ProfileHeroAction(
              icon: FLucideIcons.plus,
              tooltip: l10n.usahaContributeAction,
              onPress: () => context.push(UsahaRouter.contribute.path),
            ),
          ],
          compactActions: true,
          scrollView: RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileBarClearanceHeader(height: barOffset),
                ),
                SliverToBoxAdapter(
                  child: OverlapAboveBox(
                    overlap: barOffset,
                    child: CoverHero(
                      asset: 'assets/images/usaha/hero.webp',
                      title: l10n.usahaTitle,
                      subtitle: l10n.usahaListSubtitle,
                      semanticLabel: l10n.usahaHeroSemantics,
                    ),
                  ),
                ),
                if (_regionId != null && regionName != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FBadge(
                            variant: FBadgeVariant.secondary,
                            child: Text(
                              l10n.usahaFilterRegionChip(regionName),
                            ),
                          ),
                          GestureDetector(
                            onTap: _clearRegionFilter,
                            child: Text(
                              l10n.usahaFilterClear,
                              style: context.theme.typography.body.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _UsahaSearchChipsHeader(
                    searchField: _buildSearchField(l10n),
                    chips: categories.isEmpty
                        ? null
                        : _CategoryBar(
                            categories: categories,
                            selectedId: _categoryId,
                            onSelect: (id) {
                              setState(() => _categoryId = id);
                              if (_scroll.hasClients) _scroll.jumpTo(0);
                            },
                          ),
                  ),
                ),
                ...browseAsync.when(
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
                  data: (page) {
                    if (page.items.isEmpty) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyBody(hasQuery: hasActiveFilter),
                        ),
                      ];
                    }
                    final fillToken = Object.hash(
                      browseQuery,
                      page.items.length,
                      page.hasMore,
                    );
                    if (page.hasMore && fillToken != _fillToken) {
                      _fillToken = fillToken;
                      _scheduleFillCheck();
                    }
                    return [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        sliver: SliverGrid(
                          gridDelegate: _usahaGridDelegate,
                          delegate: SliverChildBuilderDelegate(
                            (context, i) => UsahaCard(usaha: page.items[i]),
                            childCount: page.items.length,
                          ),
                        ),
                      ),
                      if (page.isLoadingMore)
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: FCircularProgress(size: .sm),
                            ),
                          ),
                        ),
                      if (page.loadMoreFailed)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Center(
                              child: FButton(
                                variant: FButtonVariant.outline,
                                onPress: () => ref
                                    .read(
                                      usahaBrowseProvider(
                                        browseQuery,
                                      ).notifier,
                                    )
                                    .loadMore(),
                                child: Text(l10n.commonRetry),
                              ),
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
      control: FTextFieldControl.managed(
        onChange: (value) => _onSearchChanged(value.text),
      ),
      hint: l10n.usahaSearchHint,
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

class _UsahaSearchChipsHeader extends SliverPersistentHeaderDelegate {
  const _UsahaSearchChipsHeader({required this.searchField, this.chips});

  final Widget searchField;
  final Widget? chips;

  static const double _searchOnly = 60;
  static const double _withChips = 100;

  @override
  double get minExtent => chips == null ? _searchOnly : _withChips;

  @override
  double get maxExtent => minExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return ColoredBox(
      color: context.theme.colors.background,
      child: Column(
        children: [
          searchField,
          if (chips != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: chips!,
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_UsahaSearchChipsHeader oldDelegate) => true;
}

/// Chip kategori horizontal. "Semua" = tanpa filter.
class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  final List<UsahaCategoryRef> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onSelect(null),
            child: FBadge(
              variant: selectedId == null
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(l10n.usahaFilterAll),
            ),
          ),
          for (final category in categories) ...[
            const Gap(6),
            GestureDetector(
              onTap: () => onSelect(category.id),
              child: FBadge(
                variant: selectedId == category.id
                    ? FBadgeVariant.primary
                    : FBadgeVariant.secondary,
                child: Text(category.name),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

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
        gridDelegate: _usahaGridDelegate,
        itemCount: 8,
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
  const _EmptyBody({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.store,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            hasQuery ? l10n.usahaListEmptyQuery : l10n.usahaListEmptyRegistered,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            hasQuery ? l10n.usahaListEmptyQueryHint : l10n.usahaListEmptyHint,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () => context.push(UsahaRouter.contribute.path),
            child: Text(l10n.usahaContributeAction),
          ),
        ],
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FAlert(
            title: Text(l10n.usahaLoadFailed),
            subtitle: Text(l10n.usahaLoadFailedBody),
          ),
          const Gap(16),
          FButton(onPress: () => onRetry(), child: Text(l10n.commonRetry)),
        ],
      ),
    );
  }
}
