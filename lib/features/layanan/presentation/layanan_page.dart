import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/services/analytics_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/cover_hero.dart';
import '../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../shared/widgets/profile_hero_shell.dart';
import '../../../shared/widgets/profile_identity_header.dart';
import '../../../shared/widgets/public_browse_list_divider.dart';
import '../../auth/presentation/providers/auth_status_providers.dart';
import '../../explore/domain/entities/region.dart';
import '../../explore/explore_router.dart';
import '../../explore/presentation/providers/regions_providers.dart';
import '../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../domain/layanan.dart';
import '../layanan_router.dart';
import 'layanan_logo.dart';
import 'layanan_providers.dart';
import 'widgets/layanan_filter_sheet.dart';

/// Thumb list, sama dengan baris karya (40, sudut 8).
const _kCoverSize = 40.0;
const _layananHeroAsset = 'assets/images/layanan/hero.webp';

class LayananPage extends ConsumerStatefulWidget {
  const LayananPage({super.key});

  @override
  ConsumerState<LayananPage> createState() => _LayananPageState();
}

class _LayananPageState extends ConsumerState<LayananPage> {
  String? _regionId;
  String? _category;
  String _q = '';
  Timer? _debounce;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logLayananListOpen());
    });
  }

  LayananBrowseQuery get _query => LayananBrowseQuery(
    regionId: _regionId,
    category: _category,
    q: _q.trim().isEmpty ? null : _q.trim(),
  );

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _q = value);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final selection = await showLayananFilterSheet(
      context,
      selectedRegionId: _regionId,
    );
    if (!mounted || selection == null) return;
    setState(() => _regionId = selection.regionId);
  }

  void _clearRegionFilter() {
    setState(() => _regionId = null);
  }

  Future<void> _propose() async {
    final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
    if (!authed) {
      context.push('/login');
      return;
    }
    context.push(LayananRouter.contributePath(regionId: _regionId));
  }

  Future<void> _reload() async {
    ref.invalidate(layananBrowseProvider(_query));
    await ref.read(layananBrowseProvider(_query).future);
  }

  String? _regionName(List<Region> kecamatan) {
    final id = _regionId;
    if (id == null) return null;
    for (final r in kecamatan) {
      if (r.id == id) return r.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final kecamatan = ref.watch(regionsKecamatanProvider).value ?? const [];
    final listAsync = ref.watch(layananBrowseProvider(_query));
    final categoriesAsync = ref.watch(layananCategoriesProvider);
    final regionName = _regionName(kecamatan);
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: false,
        child: ProfileHeroShell(
          showBack: true,
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(ExploreRouter.hub.path),
          backLabel: l10n.commonBack,
          coverHeight: ProfileIdentityHeader.coverHeightOf(
            ProfileHeaderVariant.compact,
            MediaQuery.sizeOf(context).width,
          ),
          title: l10n.layananTitle,
          compactActions: true,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.listFilter,
              tooltip: l10n.layananFilterTitle,
              onPress: _openFilter,
              badgeCount: _regionId != null ? 1 : 0,
            ),
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.layananMyProposals,
              onPress: () async {
                final authed =
                    ref.read(authStatusProvider).value?.isAuth ?? false;
                if (!authed) {
                  context.push('/login');
                  return;
                }
                context.push(LayananRouter.proposals.path);
              },
            ),
            ProfileHeroAction(
              icon: FLucideIcons.plus,
              tooltip: l10n.layananPropose,
              onPress: _propose,
            ),
          ],
          scrollView: RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileBarClearanceHeader(height: barOffset),
                ),
                SliverToBoxAdapter(
                  child: OverlapAboveBox(
                    overlap: barOffset,
                    child: CoverHero(
                      asset: _layananHeroAsset,
                      title: l10n.layananTitle,
                      subtitle: l10n.layananListSubtitle,
                      semanticLabel: l10n.layananHeroSemantics,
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
                            child: Text(l10n.usahaFilterRegionChip(regionName)),
                          ),
                          GestureDetector(
                            onTap: _clearRegionFilter,
                            child: Text(
                              l10n.usahaFilterClear,
                              style: theme.typography.body.sm.copyWith(
                                color: theme.colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  sliver: SliverToBoxAdapter(
                    child: FTextField(
                      control: FTextFieldControl.managed(
                        onChange: (value) => _onSearchChanged(value.text),
                      ),
                      hint: l10n.layananSearchPlaceholder,
                      textInputAction: TextInputAction.search,
                      clearable: (value) => value.text.isNotEmpty,
                      prefixBuilder: (context, style, variants) =>
                          FTextField.prefixIconBuilder(
                            context,
                            style,
                            variants,
                            const Icon(FLucideIcons.search),
                          ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: _CategoryBar(
                      categories: categoriesAsync,
                      selected: _category,
                      onSelect: (value) => setState(() => _category = value),
                    ),
                  ),
                ),
                ...listAsync.when(
                  loading: () => [
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(12, 8, 12, 16),
                      sliver: SliverToBoxAdapter(child: _LayananListSkeleton()),
                    ),
                  ],
                  error: (_, _) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text(l10n.layananLoadFailed)),
                    ),
                  ],
                  data: (items) {
                    final visible = _category == null
                        ? items
                        : items.where((e) => e.category == _category).toList();
                    final categories = categoriesAsync.value;
                    if (visible.isEmpty) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyBody(
                            hasFilter: _regionId != null ||
                                _category != null ||
                                _q.trim().isNotEmpty,
                            onPropose: _propose,
                          ),
                        ),
                      ];
                    }
                    return [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          12,
                          8,
                          12,
                          MediaQuery.paddingOf(context).bottom + 16,
                        ),
                        sliver: SliverList.separated(
                          itemCount: visible.length,
                          separatorBuilder: (context, _) =>
                              const PublicBrowseListDivider(),
                          itemBuilder: (context, i) => _LayananListTile(
                            item: visible[i],
                            showCategory: _category == null,
                            categories: categories,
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
}

/// Baris list pola karya: thumb 40 + judul/subtitle + chevron.
class _LayananListTile extends StatelessWidget {
  const _LayananListTile({
    required this.item,
    required this.showCategory,
    required this.categories,
  });

  final LayananEntry item;
  final bool showCategory;
  final List<LayananCategoryOption>? categories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final subtitle = _subtitle(l10n);

    return FTappable(
      onPress: () => context.push(LayananRouter.detailPath(item.slug)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            LayananLogo(
              logoUrl: item.logoUrl,
              iconKey: layananCategoryById(categories, item.category)?.icon ??
                  'siren',
              size: _kCoverSize,
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const Gap(4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(8),
            Icon(
              FLucideIcons.chevronRight,
              size: 16,
              color: theme.colors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }

  /// Kecamatan dulu; fallback alamat kalau kecamatan kosong. Kategori di belakang.
  String? _subtitle(AppLocalizations l10n) {
    final address = (item.addressText ?? '').trim();
    final region = (item.regionName ?? '').trim();
    final place = region.isNotEmpty
        ? region
        : (address.isNotEmpty ? address : null);
    if (!showCategory) return place;
    final category =
        layananCategoryById(categories, item.category)?.name ?? item.category;
    if (place == null) return category;
    return '$place · $category';
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final AsyncValue<List<LayananCategoryOption>> categories;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return categories.when(
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Skeletonizer(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final words in [1, 1, 2, 1])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FBadge(
                      variant: FBadgeVariant.secondary,
                      child: Bone.text(
                        words: words,
                        style: theme.typography.body.sm,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(l10n.layananCategoriesFailed),
      ),
      data: (options) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _chip(
              label: l10n.usahaFilterAll,
              active: selected == null,
              onTap: () => onSelect(null),
            ),
            for (final c in options) ...[
              const Gap(6),
              _chip(
                label: c.shortLabel,
                active: selected == c.id,
                onTap: () => onSelect(c.id),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: FBadge(
        variant: active ? FBadgeVariant.primary : FBadgeVariant.secondary,
        child: Text(label),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.hasFilter,
    required this.onPropose,
  });

  final bool hasFilter;
  final VoidCallback onPropose;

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
            FLucideIcons.phone,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            hasFilter ? l10n.layananEmptyFilter : l10n.layananEmpty,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            hasFilter ? l10n.layananEmptyFilterHint : l10n.layananEmptyHint,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: onPropose,
            child: Text(l10n.layananPropose),
          ),
        ],
      ),
    );
  }
}

class _LayananListSkeleton extends StatelessWidget {
  const _LayananListSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Skeletonizer(
      child: Column(
        children: [
          for (var i = 0; i < 6; i++) ...[
            if (i > 0) const PublicBrowseListDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Bone.square(
                    size: _kCoverSize,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone.text(
                          words: i.isEven ? 2 : 3,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(4),
                        Bone.text(
                          words: 2,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(8),
                  Icon(
                    FLucideIcons.chevronRight,
                    size: 16,
                    color: theme.colors.mutedForeground,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
