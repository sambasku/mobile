import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/statistics_api.dart';
import '../../domain/entities/region.dart';
import '../../explore_router.dart';
import '../providers/statistics_providers.dart';
import '../widgets/statistics_catalog_section.dart';
import '../widgets/wilayah_picker_sheet.dart';

enum _StatistikHubScope { semua, kabupaten, kecamatan, desa }

/// Hub Eksplorasi Data & Statistik (filter scope kab/kec/desa).
class DataStatistikHubPage extends ConsumerStatefulWidget {
  const DataStatistikHubPage({super.key});

  @override
  ConsumerState<DataStatistikHubPage> createState() =>
      _DataStatistikHubPageState();
}

class _DataStatistikHubPageState extends ConsumerState<DataStatistikHubPage> {
  _StatistikHubScope _scope = _StatistikHubScope.semua;
  String? _categorySlug;
  var _loggedOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loggedOpen) return;
      _loggedOpen = true;
      unawaited(AnalyticsService.instance.logExploreStatistikHubOpen());
    });
  }

  String? get _geoScope => switch (_scope) {
        _StatistikHubScope.semua => null,
        _StatistikHubScope.kabupaten => 'kabupaten',
        _StatistikHubScope.kecamatan => 'kecamatan',
        _StatistikHubScope.desa => 'desa',
      };

  String _analyticsKey(AppLocalizations l10n) => switch (_scope) {
        _StatistikHubScope.semua => 'hub_semua',
        _StatistikHubScope.kabupaten => 'kabupaten',
        _StatistikHubScope.kecamatan => 'hub_kecamatan',
        _StatistikHubScope.desa => 'hub_desa',
      };

  String _regionTitle(AppLocalizations l10n) => switch (_scope) {
        _StatistikHubScope.semua => '',
        _StatistikHubScope.kabupaten => l10n.exploreStatistikKabupatenLabel,
        _StatistikHubScope.kecamatan => l10n.exploreStatistikScopeKecamatan,
        _StatistikHubScope.desa => l10n.exploreStatistikScopeDesa,
      };

  _StatistikHubScope _effectiveItemScope(StatisticListItem item) =>
      switch (_scope) {
        _StatistikHubScope.semua => switch (item.geoScope) {
            'kabupaten' => _StatistikHubScope.kabupaten,
            'desa' => _StatistikHubScope.desa,
            _ => _StatistikHubScope.kecamatan,
          },
        _ => _scope,
      };

  Future<void> _onItemTap(StatisticListItem item) async {
    final flow = _effectiveItemScope(item);
    if (flow == _StatistikHubScope.kabupaten) {
      context.push(ExploreRouter.statistikKabupatenDetailPath(item.slug));
      return;
    }
    final l10n = AppLocalizations.of(context);
    final type = flow == _StatistikHubScope.kecamatan
        ? RegionType.kecamatan
        : RegionType.desa;
    final title = flow == _StatistikHubScope.kecamatan
        ? l10n.exploreStatistikPickerKecamatanTitle
        : l10n.exploreStatistikPickerDesaTitle;
    await showWilayahPickerSheet(
      context,
      type: type,
      title: title,
      onRegionSelected: (picked) {
        if (!mounted) return;
        final path = type == RegionType.kecamatan
            ? ExploreRouter.kecamatanStatisticPath(picked.slug, item.slug)
            : ExploreRouter.desaStatisticPath(
                Uri.encodeComponent(picked.slug),
                item.slug,
              );
        context.push(path);
      },
    );
  }

  void _selectCategory(String? slug) {
    if (_categorySlug == slug) return;
    setState(() => _categorySlug = slug);
    unawaited(
      AnalyticsService.instance.logExploreStatistikCategoryTap(
        categorySlug: slug ?? 'all',
      ),
    );
  }

  void _selectScope(_StatistikHubScope next) {
    if (next == _scope) return;
    final geo = switch (next) {
      _StatistikHubScope.semua => 'semua',
      _StatistikHubScope.kabupaten => 'kabupaten',
      _StatistikHubScope.kecamatan => 'kecamatan',
      _StatistikHubScope.desa => 'desa',
    };
    setState(() => _scope = next);
    unawaited(
      AnalyticsService.instance.logExploreStatistikScopeSelect(geoScope: geo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final categoriesAsync = ref.watch(statisticCategoryFacetsProvider);

    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Text(l10n.exploreCategoryDataStatistik),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/explore'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Text(
              l10n.exploreCategoryDataStatistikSubtitle,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final entry in <(_StatistikHubScope, String)>[
                  (_StatistikHubScope.semua, l10n.exploreStatistikScopeSemua),
                  (
                    _StatistikHubScope.kabupaten,
                    l10n.exploreStatistikKabupatenLabel,
                  ),
                  (
                    _StatistikHubScope.kecamatan,
                    l10n.exploreStatistikScopeKecamatan,
                  ),
                  (_StatistikHubScope.desa, l10n.exploreStatistikScopeDesa),
                ])
                  GestureDetector(
                    onTap: () => _selectScope(entry.$1),
                    child: FBadge(
                      variant: _scope == entry.$1
                          ? FBadgeVariant.primary
                          : FBadgeVariant.secondary,
                      child: Text(entry.$2),
                    ),
                  ),
              ],
            ),
          ),
          categoriesAsync.when(
            data: (facets) {
              if (facets.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _selectCategory(null),
                        child: FBadge(
                          variant: _categorySlug == null
                              ? FBadgeVariant.primary
                              : FBadgeVariant.secondary,
                          child: Text(l10n.exploreStatistikScopeSemua),
                        ),
                      ),
                      for (final facet in facets) ...[
                        const Gap(6),
                        GestureDetector(
                          onTap: () => _selectCategory(facet.slug),
                          child: FBadge(
                            variant: _categorySlug == facet.slug
                                ? FBadgeVariant.primary
                                : FBadgeVariant.secondary,
                            child: Text(facet.label),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const Gap(4),
          Expanded(
            child: StatisticsCatalogSection(
              key: ValueKey('${_geoScope ?? 'semua'}:${_categorySlug ?? 'all'}'),
              geoScope: _geoScope,
              categorySlug: _categorySlug,
              regionNameForTitle: _regionTitle(l10n),
              analyticsWilayahKey: _analyticsKey(l10n),
              showGeoScopeLabel: _scope == _StatistikHubScope.semua,
              onItemTap: _onItemTap,
            ),
          ),
        ],
      ),
    );
  }
}