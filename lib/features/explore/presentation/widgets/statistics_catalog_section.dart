import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/statistics_api.dart';
import '../../domain/statistics_list_query.dart';
import '../providers/statistics_providers.dart';
import 'region_open_url_sheet.dart';
import 'statistic_category_badge.dart';

typedef StatisticCatalogItemTap = void Function(StatisticListItem item);

/// Daftar master statistik aktif (cari + infinite scroll).
class StatisticsCatalogSection extends ConsumerStatefulWidget {
  const StatisticsCatalogSection({
    super.key,
    this.geoScope,
    this.categorySlug,
    required this.regionNameForTitle,
    required this.analyticsWilayahKey,
    required this.onItemTap,
    this.onListLoaded,
    this.showGeoScopeLabel = false,
  });

  /// Null = semua scope (tanpa filter API).
  final String? geoScope;
  final String? categorySlug;
  final String regionNameForTitle;
  final bool showGeoScopeLabel;
  /// `kec_slug` analytics: slug kec/desa, atau `kabupaten` / `hub_*`.
  final String analyticsWilayahKey;
  final StatisticCatalogItemTap onItemTap;
  final void Function(int count)? onListLoaded;

  @override
  ConsumerState<StatisticsCatalogSection> createState() =>
      _StatisticsCatalogSectionState();
}

class _StatisticsCatalogSectionState
    extends ConsumerState<StatisticsCatalogSection> {
  static const _debounce = Duration(milliseconds: 400);

  final _scroll = ScrollController();
  Timer? _debounceTimer;
  var _q = '';
  var _loggedOpen = false;
  String? _loggedSearchFor;
  var _loadBusy = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onQueryChanged(String raw) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () {
      final next = raw.trim();
      if (!mounted || next == _q) return;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      setState(() => _q = next);
    });
  }

  Future<void> _maybeLoadMore() async {
    if (_loadBusy || !_scroll.hasClients) return;
    final listQuery = StatisticsListQuery(
      geoScope: widget.geoScope,
      categorySlug: widget.categorySlug,
      q: _q,
    );
    final data = ref.read(statisticsListProvider(listQuery)).value;
    if (data == null ||
        !data.hasMore ||
        data.isLoadingMore ||
        data.loadMoreFailed) {
      return;
    }
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels >= 200) {
      return;
    }
    _loadBusy = true;
    try {
      await ref.read(statisticsListProvider(listQuery).notifier).loadMore();
    } finally {
      _loadBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final listQuery = StatisticsListQuery(
      geoScope: widget.geoScope,
      categorySlug: widget.categorySlug,
      q: _q,
    );
    final listAsync = ref.watch(statisticsListProvider(listQuery));

    Future<void> refresh() =>
        ref.read(statisticsListProvider(listQuery).notifier).reload();

    Widget mutedText(String text) => Text(
      text,
      style: theme.typography.body.sm.copyWith(
        color: theme.colors.mutedForeground,
      ),
    );

    final searchField = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: FTextField(
        control: FTextFieldControl.managed(
          onChange: (v) => _onQueryChanged(v.text),
        ),
        hint: l10n.regionStatisticSearchHint,
        clearable: (value) => value.text.isNotEmpty,
        prefixBuilder: (context, style, variants) =>
            FTextField.prefixIconBuilder(
              context,
              style,
              variants,
              const Icon(FLucideIcons.search),
            ),
      ),
    );

    final list = RefreshIndicator(
      onRefresh: refresh,
      child: listAsync.when(
        skipLoadingOnReload: true,
        loading: () => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160, child: Center(child: FCircularProgress())),
          ],
        ),
        error: (_, _) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [mutedText(l10n.regionStatisticLoadError)],
        ),
        data: (data) {
          final items = data.items;
          if (_q.isEmpty && !_loggedOpen && items.isNotEmpty) {
            _loggedOpen = true;
            unawaited(
              AnalyticsService.instance.logWilayahStatisticTabOpen(
                kecSlug: widget.analyticsWilayahKey,
                count: items.length,
              ),
            );
            widget.onListLoaded?.call(items.length);
          }
          if (_q.isNotEmpty && _loggedSearchFor != _q) {
            _loggedSearchFor = _q;
            unawaited(
              AnalyticsService.instance.logWilayahStatisticSearch(
                kecSlug: widget.analyticsWilayahKey,
                resultCount: items.length,
                queryLength: _q.length,
              ),
            );
          }
          if (items.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                mutedText(
                  _q.isEmpty
                      ? l10n.regionStatisticEmpty
                      : l10n.regionStatisticSearchEmpty,
                ),
              ],
            );
          }
          if (data.hasMore) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _maybeLoadMore();
            });
          }

          return CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                sliver: SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => StatisticCatalogRow(
                    item: items[i],
                    regionName: widget.regionNameForTitle,
                    wilayahKey: widget.analyticsWilayahKey,
                    showGeoScopeLabel: widget.showGeoScopeLabel,
                    onTap: () => widget.onItemTap(items[i]),
                  ),
                ),
              ),
              if (data.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: FCircularProgress()),
                  ),
                ),
              if (data.loadMoreFailed)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: FButton(
                      onPress: () => ref
                          .read(statisticsListProvider(listQuery).notifier)
                          .loadMore(),
                      child: Text(l10n.commonRetry),
                    ),
                  ),
                ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 24 + MediaQuery.paddingOf(context).bottom,
                ),
              ),
            ],
          );
        },
      ),
    );

    return Column(
      children: [
        searchField,
        Expanded(child: list),
      ],
    );
  }
}

class StatisticCatalogRow extends StatelessWidget {
  const StatisticCatalogRow({
    super.key,
    required this.item,
    required this.regionName,
    required this.wilayahKey,
    required this.onTap,
    this.showGeoScopeLabel = false,
  });

  static const _thumbSize = 56.0;

  final StatisticListItem item;
  final String regionName;
  final String wilayahKey;
  final bool showGeoScopeLabel;
  final VoidCallback onTap;

  String _scopeLabel(AppLocalizations l10n) => switch (item.geoScope) {
        'kabupaten' => l10n.exploreStatistikKabupatenLabel,
        'desa' => l10n.exploreStatistikScopeDesa,
        _ => l10n.exploreStatistikScopeKecamatan,
      };

  String _rowTitle(AppLocalizations l10n) {
    if (item.titleTemplate.contains('{name}')) {
      if (item.geoScope == 'kecamatan' || item.geoScope == 'desa') {
        return item.metadataTitle;
      }
      final name = item.geoScope == 'kabupaten'
          ? l10n.exploreStatistikKabupatenLabel
          : regionName;
      return item.titleTemplate.replaceAll('{name}', name);
    }
    return item.metadataTitle;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final title = _rowTitle(l10n);
    final logo = item.provider.logoUrl?.trim();
    final hasLogo = logo != null && logo.isNotEmpty;

    return Semantics(
      button: true,
      label: l10n.regionStatisticListItemSemantics(
        '${item.provider.name}. $title',
      ),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            unawaited(
              AnalyticsService.instance.logWilayahStatisticItemTap(
                slug: item.slug,
                kecSlug: wilayahKey,
              ),
            );
            onTap();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                hasLogo
                    ? RegionProviderLogo(
                        url: logo,
                        size: _thumbSize,
                        borderRadius: 12,
                      )
                    : SizedBox.square(
                        dimension: _thumbSize,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colors.muted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            _iconForItem(item),
                            size: 26,
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      if (item.category != null) ...[
                        const Gap(4),
                        StatisticCategoryBadge(category: item.category!),
                      ],
                      if (showGeoScopeLabel) ...[
                        const Gap(2),
                        Text(
                          _scopeLabel(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs2.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                      const Gap(4),
                      Text(
                        item.provider.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs2.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(8),
                Icon(
                  FLucideIcons.chevronRight,
                  size: 20,
                  color: theme.colors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconForItem(StatisticListItem item) {
    if (item.outputKind == 'text') return FLucideIcons.fileText;
    if (item.outputKind == 'markdown') return FLucideIcons.fileText;
    if (item.outputKind == 'url') return FLucideIcons.link;
    if (item.outputKind == 'image') return FLucideIcons.image;
    return switch (item.chartType) {
      'pie' => FLucideIcons.chartPie,
      'bar_horizontal' || 'bar_vertical' => FLucideIcons.chartColumn,
      _ => FLucideIcons.chartLine,
    };
  }
}