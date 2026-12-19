import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/models/external_link.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/markdown/app_markdown_view.dart';
import '../../../auth/auth_router.dart';
import '../widgets/region_statistic_url_snippet.dart';
import '../widgets/statistic_category_badge.dart';
import '../../data/statistics_api.dart';
import '../../domain/entities/region.dart';
import '../../domain/statistic_ast.dart';
import '../providers/regions_providers.dart';
import '../providers/statistics_providers.dart';
import '../widgets/region_statistic_enum_filter_drawer.dart';
import '../widgets/region_open_url_sheet.dart';
import '../widgets/region_statistic_bar_chart.dart';
import '../widgets/region_statistic_bar_vertical_chart.dart';
import '../widgets/region_statistic_chart_chrome.dart';
import '../widgets/region_statistic_line_chart.dart';
import '../widgets/region_statistic_pie_chart.dart';
import '../widgets/region_statistic_list_table.dart';
import '../widgets/region_statistic_table_chart.dart';

/// Halaman detail satu master statistik (kecamatan/desa/kabupaten).
class RegionStatisticDetailPage extends ConsumerStatefulWidget {
  const RegionStatisticDetailPage({
    super.key,
    this.regionSlug,
    required this.statSlug,
    this.regionType = RegionType.kecamatan,
  });

  /// Null = scope kabupaten (tanpa wilayah).
  final String? regionSlug;
  final RegionType regionType;
  final String statSlug;

  @override
  ConsumerState<RegionStatisticDetailPage> createState() =>
      _RegionStatisticDetailPageState();
}

class _RegionStatisticDetailPageState
    extends ConsumerState<RegionStatisticDetailPage> {
  var _loggedChart = false;
  final List<Region> _compareRegions = [];

  /// Batas pembanding untuk overlay (garis/bar/tabel) tetap kebaca.
  static const _maxCompareRegions = 3;

  /// Tampilan aktif untuk keluarga cartesian (null = ikut master).
  String? _viewChartType;

  /// Urutan chip multi-view (table = mobile-only, bukan chart_type API).
  static const _cartesianViews = [
    'line',
    'bar_horizontal',
    'bar_vertical',
    'table',
  ];

  /// Pie: hanya pie + tabel (bukan garis/bar).
  static const _pieViews = [
    'pie',
    'table',
  ];

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (mounted) unawaited(_recordView());
    });
  }

  /// Beacon view internal (mobile#498), best-effort.
  Future<void> _recordView() async {
    try {
      await ref.read(statisticsApiProvider).recordView(widget.statSlug);
    } catch (_) {}
  }

  @override
  void didUpdateWidget(covariant RegionStatisticDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.regionSlug != widget.regionSlug ||
        oldWidget.statSlug != widget.statSlug) {
      unawaited(_recordView());
      _compareRegions.clear();
      _loggedChart = false;
      _viewChartType = null;
      ref.read(statisticDetailFiltersProvider(widget.statSlug).notifier).clear();
    }
  }

  Map<String, String> get _consumerFilters =>
      ref.watch(statisticDetailFiltersProvider(widget.statSlug));

  void _applyConsumerFilters(Map<String, String> filters) {
    ref
        .read(statisticDetailFiltersProvider(widget.statSlug).notifier)
        .replace(filters);
  }

  bool _supportsDrawerFilter(StatisticDetailEnabled detail) {
    final kind = effectiveStatisticOutputKind(
      outputKind: detail.outputKind,
      ast: detail.ast,
    );
    return switch (kind) {
      'text' || 'url' || 'image' || 'markdown' => false,
      _ => parseStatisticDrawerFilters(detail.ast).isNotEmpty,
    };
  }

  void _openFilterDrawer(StatisticDetailEnabled detail) {
    unawaited(
      showStatisticFilterDrawer(
        context,
        statisticSlug: detail.slug,
        specs: parseStatisticDrawerFilters(detail.ast),
        activeFilters: Map.unmodifiable(_consumerFilters),
        filterOptions: detail.filterOptions,
        onApply: _applyConsumerFilters,
      ),
    );
  }

  String _activeChartType(String master) {
    final view = _viewChartType;
    if (kStatisticCartesianChartTypes.contains(master)) {
      if (view != null &&
          (kStatisticCartesianChartTypes.contains(view) || view == 'table')) {
        return view;
      }
      return master;
    }
    if (master == 'pie') {
      if (view == 'pie' || view == 'table') return view!;
      return master;
    }
    return master;
  }

  void _selectChartView({
    required String view,
    required String slug,
  }) {
    if (_viewChartType == view) return;
    setState(() => _viewChartType = view);
    unawaited(
      AnalyticsService.instance.logWilayahStatisticChartView(
        slug: slug,
        kecSlug: widget.regionSlug ?? 'kabupaten',
        view: view,
      ),
    );
  }

  static const _refreshScrollPhysics = AlwaysScrollableScrollPhysics();

  StatisticDetailScope get _detailScope => (
        statSlug: widget.statSlug,
        regionSlug: widget.regionSlug,
      );

  Future<void> _refreshDetail() async {
    ref.invalidate(statisticDetailProvider(_detailScope));
    try {
      await ref.read(statisticDetailProvider(_detailScope).future);
    } catch (_) {
      // UI error state dari provider.
    }
  }

  void _retryDetail() {
    unawaited(_refreshDetail());
  }

  ({String title, String body, IconData icon, String? badge}) _disabledUi(
    AppLocalizations l10n,
    String reason,
  ) {
    return switch (reason) {
      'UPSTREAM_DOWN' => (
        title: l10n.regionStatisticUpstreamDownTitle,
        body: l10n.regionStatisticUpstreamDownBody,
        icon: FLucideIcons.cloudOff,
        badge: null,
      ),
      'CONTRACT_BROKEN' ||
      'AST_INVALID' ||
      'ADAPTER_UNSUPPORTED' ||
      'MAP_VERSION_UNSUPPORTED' => (
        title: l10n.regionStatisticContractBrokenTitle,
        body: l10n.regionStatisticContractBrokenBody,
        icon: FLucideIcons.fileWarning,
        badge: null,
      ),
      _ => (
        title: l10n.regionStatisticUnavailableTitle,
        body: l10n.regionStatisticUnavailable,
        icon: FLucideIcons.chartNoAxesColumn,
        badge: null,
      ),
    };
  }

  bool _astJoinsKecamatan(Map<String, dynamic> ast) {
    final join = ast['join'];
    if (join is! Map) return false;
    final local = join['local'];
    if (local is! Map) return false;
    return local['entity'] == 'kecamatan';
  }

  Widget? _detailCategoryBadge(StatisticDetailEnabled detail) {
    final cat = detail.category;
    if (cat == null) return null;
    return StatisticCategoryBadge(category: cat);
  }

  String _regionLabel(AppLocalizations l10n, Region? region) {
    if (region != null) return region.name;
    return l10n.exploreStatistikKabupatenLabel;
  }

  Uri? _urlPayloadUri(StatisticDetailEnabled detail) {
    if (detail.outputKind != 'url') return null;
    final payload = detail.ast['payload'];
    if (payload is! Map) return null;
    final href = payload['href'];
    if (href is! String) return null;
    final uri = Uri.tryParse(href.trim());
    if (uri == null || uri.scheme != 'https') return null;
    return uri;
  }

  void _openStatisticUrlInApp({required String title, required Uri uri}) {
    context.push(
      AuthRouter.legalDocument.path,
      extra: (url: uri.toString(), title: title),
    );
  }

  Widget _staticPayloadBody({
    required StatisticDetailEnabled detail,
    required String title,
    required AppLocalizations l10n,
  }) {
    final theme = context.theme;
    final payload = detail.ast['payload'];
    if (payload is! Map) {
      return _ChartStatusPanel(
        icon: FLucideIcons.fileWarning,
        badge: null,
        title: l10n.regionStatisticUnavailableTitle,
        body: l10n.regionStatisticUnavailable,
        hint: null,
        datasetTitle: title,
        onRetry: _retryDetail,
        retryLabel: l10n.regionStatisticRetry,
      );
    }
    final outputKind = effectiveStatisticOutputKind(
      outputKind: detail.outputKind,
      ast: detail.ast,
    );
    switch (outputKind) {
      case 'text':
        final text = payload['text'];
        if (text is! String || text.isEmpty) break;
        return Text(
          text,
          style: theme.typography.body.sm.copyWith(height: 1.45),
        );
      case 'url':
        break;
      case 'image':
        final imageUrl = payload['image_url'];
        if (imageUrl is! String) break;
        final href = imageUrl.trim();
        final uri = Uri.tryParse(href);
        if (uri == null || uri.scheme != 'https') break;
        final image = ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            href,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Text(l10n.regionStatisticLoadError),
          ),
        );
        return Material(
          type: MaterialType.transparency,
          child: Semantics(
            button: true,
            label: l10n.dictImagePreview,
            child: InkWell(
              onTap: () {
                AppHaptics.light();
                unawaited(showImagePreview(context, urls: [href]));
              },
              borderRadius: BorderRadius.circular(12),
              child: image,
            ),
          ),
        );
      case 'markdown':
        final markdown = payload['markdown'];
        if (markdown is! String || markdown.trim().isEmpty) break;
        return AppMarkdownView(data: markdown);
      default:
        break;
    }
    return _ChartStatusPanel(
      icon: FLucideIcons.fileWarning,
      badge: null,
      title: l10n.regionStatisticUnavailableTitle,
      body: l10n.regionStatisticUnavailable,
      hint: null,
      datasetTitle: title,
      onRetry: _retryDetail,
      retryLabel: l10n.regionStatisticRetry,
    );
  }

  Widget _chartFor({
    required String chartType,
    required String keyPrefix,
    required StatisticChartModel model,
  }) {
    return switch (chartType) {
      'bar_horizontal' => RegionStatisticBarChart(
        key: ValueKey('${keyPrefix}_bar_h'),
        model: model,
      ),
      'bar_vertical' => RegionStatisticBarVerticalChart(
        key: ValueKey('${keyPrefix}_bar_v'),
        model: model,
      ),
      'pie' => RegionStatisticPieChart(
        key: ValueKey('${keyPrefix}_pie'),
        model: model,
      ),
      'table' => RegionStatisticTableChart(
        key: ValueKey('${keyPrefix}_table'),
        model: model,
      ),
      _ => RegionStatisticLineChart(
        key: ValueKey('${keyPrefix}_line'),
        model: model,
      ),
    };
  }

  Future<void> _pickCompareRegions({
    required List<Region> peers,
    required String statisticSlug,
  }) async {
    final l10n = AppLocalizations.of(context);
    unawaited(
      AnalyticsService.instance.logWilayahStatisticCompareOpen(
        slug: statisticSlug,
        kecSlug: widget.regionSlug ?? 'kabupaten',
      ),
    );
    final initialIds = {for (final r in _compareRegions) r.id};
    final picked = await showModalBottomSheet<List<Region>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (ctx) {
        final theme = ctx.theme;
        final bottom = MediaQuery.paddingOf(ctx).bottom;
        final selectedIds = Set<String>.from(initialIds);
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            void toggle(Region r) {
              setSheetState(() {
                if (selectedIds.contains(r.id)) {
                  selectedIds.remove(r.id);
                  return;
                }
                if (selectedIds.length >= _maxCompareRegions) return;
                selectedIds.add(r.id);
              });
            }

            return Padding(
              padding: EdgeInsets.only(bottom: bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      l10n.regionStatisticCompareSheetTitle,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(
                      l10n.regionStatisticCompareSheetHint(
                        _maxCompareRegions,
                      ),
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(ctx).height * 0.5,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        FTileGroup(
                          children: [
                            for (final r in peers)
                              FTile(
                                title: Text(r.name),
                                suffix: FCheckbox(
                                  value: selectedIds.contains(r.id),
                                  enabled: selectedIds.contains(r.id) ||
                                      selectedIds.length <
                                          _maxCompareRegions,
                                  onChange: (_) => toggle(r),
                                ),
                                onPress: () => toggle(r),
                                semanticsLabel: l10n
                                    .regionStatisticComparePickSemantics(
                                  r.name,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FButton(
                      onPress: () {
                        final chosen = peers
                            .where((r) => selectedIds.contains(r.id))
                            .toList();
                        Navigator.pop(ctx, chosen);
                      },
                      child: Text(l10n.regionStatisticCompareApply),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (!mounted || picked == null) return;
    setState(() {
      _compareRegions
        ..clear()
        ..addAll(picked);
    });
    unawaited(
      AnalyticsService.instance.logWilayahStatisticCompareSelect(
        slug: statisticSlug,
        kecSlug: widget.regionSlug ?? 'kabupaten',
        compareCount: picked.length,
        compareKecSlugs: picked.map((r) => r.slug).join(','),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final regions = ref.watch(regionsProvider).value ?? const [];
    final regionSlug = widget.regionSlug;
    final Region? region;
    if (regionSlug == null) {
      region = null;
    } else {
      region = regions
          .where((r) => r.slug == regionSlug && r.type == widget.regionType)
          .firstOrNull;
    }
    final detailAsync = ref.watch(statisticDetailProvider(_detailScope));
    final detailForHeader =
        detailAsync.hasValue ? detailAsync.value : null;

    final headerTitle = region != null
        ? region.name
        : (regionSlug == null
            ? l10n.exploreStatistikKabupatenLabel
            : l10n.regionTabStatistik);

    return FScaffold(
      header: FHeader.nested(
        title: Text(headerTitle),
        prefixes: [
          FHeaderAction.back(onPress: () => context.pop()),
        ],
        suffixes: [
          if (detailForHeader is StatisticDetailEnabled &&
              _supportsDrawerFilter(detailForHeader))
            FHeaderAction(
              icon: const Icon(FLucideIcons.slidersHorizontal),
              onPress: () => _openFilterDrawer(detailForHeader),
              semanticsLabel: l10n.regionStatisticFilterDrawerSemantics,
            ),
        ],
      ),
      childPad: false,
      child: RefreshIndicator(
        onRefresh: _refreshDetail,
        child: detailAsync.when(
        skipLoadingOnReload: true,
        loading: () => ListView(
          physics: _refreshScrollPhysics,
          children: const [
            SizedBox(
              height: 200,
              child: Center(child: FCircularProgress()),
            ),
          ],
        ),
        error: (_, _) => ListView(
          physics: _refreshScrollPhysics,
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          children: [
            _ChartStatusPanel(
              icon: FLucideIcons.wifiOff,
              badge: null,
              title: l10n.regionStatisticLoadErrorTitle,
              body: l10n.regionStatisticLoadError,
              hint: null,
              datasetTitle: headerTitle,
              onRetry: _retryDetail,
              retryLabel: l10n.regionStatisticRetry,
            ),
          ],
        ),
        data: (detail) {
          if (regionSlug != null && region == null) {
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                _ChartStatusPanel(
                  icon: FLucideIcons.mapPinOff,
                  badge: null,
                  title: l10n.regionStatisticUnavailableTitle,
                  body: l10n.regionStatisticUnavailable,
                  hint: null,
                  datasetTitle: headerTitle,
                  onRetry: null,
                  retryLabel: l10n.regionStatisticRetry,
                ),
              ],
            );
          }
          if (detail is StatisticDetailDisabled) {
            final ui = _disabledUi(l10n, detail.reason);
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                _ChartStatusPanel(
                  icon: ui.icon,
                  badge: ui.badge,
                  title: ui.title,
                  body: ui.body,
                  hint: null,
                  datasetTitle: headerTitle,
                  onRetry: _retryDetail,
                  retryLabel: l10n.regionStatisticRetry,
                ),
              ],
            );
          }
          if (detail is! StatisticDetailEnabled) {
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                _ChartStatusPanel(
                  icon: FLucideIcons.chartNoAxesColumn,
                  badge: null,
                  title: l10n.regionStatisticUnavailableTitle,
                  body: l10n.regionStatisticUnavailable,
                  hint: null,
                  datasetTitle: headerTitle,
                  onRetry: _retryDetail,
                  retryLabel: l10n.regionStatisticRetry,
                ),
              ],
            );
          }

          final regionName = _regionLabel(l10n, region);
          final title = detail.titleTemplate.contains('{name}')
              ? detail.titleTemplate.replaceAll('{name}', regionName)
              : detail.metadataTitle;
          final consumerOutputKind = effectiveStatisticOutputKind(
            outputKind: detail.outputKind,
            ast: detail.ast,
          );
          if (consumerOutputKind == 'text' ||
              consumerOutputKind == 'url' ||
              consumerOutputKind == 'image' ||
              consumerOutputKind == 'markdown') {
            final urlUri = consumerOutputKind == 'url'
                ? _urlPayloadUri(detail)
                : null;
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _ProviderCredit(
                  provider: detail.provider,
                  statisticSlug: detail.slug,
                  originUrl: detail.originUrl,
                  datasetTitle: detail.metadataTitle,
                ),
                const Gap(12),
                Text(
                  title,
                  style: theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_detailCategoryBadge(detail) != null) ...[
                  const Gap(6),
                  _detailCategoryBadge(detail)!,
                ],
                const Gap(12),
                if (urlUri != null)
                  RegionStatisticUrlSnippet(
                    uri: urlUri,
                    onOpenInApp: () => _openStatisticUrlInApp(
                      title: title,
                      uri: urlUri,
                    ),
                  )
                else
                  _staticPayloadBody(detail: detail, title: title, l10n: l10n),
              ],
            );
          }

          final effectiveKind = effectiveStatisticOutputKind(
            outputKind: detail.outputKind,
            ast: detail.ast,
          );
          final listTableModel = effectiveKind == 'table'
              ? buildListTableForKabupaten(
                  ast: detail.ast,
                  rows: detail.rows,
                  titleTemplate: detail.titleTemplate.isNotEmpty
                      ? detail.titleTemplate
                      : detail.metadataTitle,
                  regionName: regionName,
                )
              : null;
          if (listTableModel != null) {
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _ProviderCredit(
                  provider: detail.provider,
                  statisticSlug: detail.slug,
                  originUrl: detail.originUrl,
                  datasetTitle: detail.metadataTitle,
                ),
                const Gap(12),
                if (_detailCategoryBadge(detail) != null) ...[
                  _detailCategoryBadge(detail)!,
                  const Gap(8),
                ],
                RegionStatisticListTable(
                  model: listTableModel,
                  statisticSlug: detail.slug,
                ),
              ],
            );
          }

          final unsupportedType =
              !kStatisticRenderableChartTypes.contains(detail.chartType);

          if (unsupportedType) {
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                _ChartStatusPanel(
                  icon: FLucideIcons.chartPie,
                  badge: l10n.regionStatisticChartUnsupportedBadge,
                  title: l10n.regionStatisticChartUnsupportedTitle,
                  body: l10n.regionStatisticChartUnsupportedBody(
                    detail.chartType,
                  ),
                  hint: l10n.regionStatisticChartUnsupportedHint,
                  datasetTitle: title,
                  onRetry: null,
                  retryLabel: l10n.regionStatisticRetry,
                ),
                const Gap(16),
                _ProviderCredit(
                  provider: detail.provider,
                  statisticSlug: detail.slug,
                  originUrl: detail.originUrl,
                  datasetTitle: detail.metadataTitle,
                ),
              ],
            );
          }

          final model = buildChartForRegion(
            ast: detail.ast,
            rows: detail.rows,
            regionId: region?.id ?? '',
            regionName: regionName,
            regionCode: region?.code,
            titleTemplate: detail.titleTemplate,
            chartType: detail.chartType,
          );
          if (model == null) {
            return ListView(
              physics: _refreshScrollPhysics,
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              children: [
                _ChartStatusPanel(
                  icon: FLucideIcons.chartNoAxesColumn,
                  badge: null,
                  title: l10n.regionStatisticJoinEmptyTitle,
                  body: l10n.regionStatisticJoinEmptyBody,
                  hint: null,
                  datasetTitle: title,
                  onRetry: _retryDetail,
                  retryLabel: l10n.regionStatisticRetry,
                ),
                const Gap(16),
                _ProviderCredit(
                  provider: detail.provider,
                  statisticSlug: detail.slug,
                  originUrl: detail.originUrl,
                  datasetTitle: detail.metadataTitle,
                ),
              ],
            );
          }

          if (!_loggedChart) {
            _loggedChart = true;
            unawaited(
              AnalyticsService.instance.logWilayahStatisticChartShow(
                slug: detail.slug,
                kecSlug: widget.regionSlug ?? 'kabupaten',
              ),
            );
          }

          final canCompare =
              region != null && _astJoinsKecamatan(detail.ast);
          final isCartesianMaster =
              kStatisticCartesianChartTypes.contains(detail.chartType);
          final isPieMaster = detail.chartType == 'pie';
          final multiView = isCartesianMaster || isPieMaster;
          final viewOptions =
              isPieMaster ? _pieViews : _cartesianViews;
          final activeType = _activeChartType(detail.chartType);
          final currentRegion = region;
          final peers = currentRegion == null
              ? <Region>[]
              : regions
                    .where(
                      (r) =>
                          r.type == RegionType.kecamatan &&
                          r.id != currentRegion.id,
                    )
                    .toList()
                  ..sort((a, b) => a.name.compareTo(b.name));

          final compareList = List<Region>.from(_compareRegions);
          // Overlay hanya keluarga cartesian. Pie (+ tabel pie) tetap stack.
          final useOverlay =
              compareList.isNotEmpty && isCartesianMaster;

          final compareParts =
              <({String regionLabel, StatisticChartModel model})>[];
          final compareMissing = <String>[];
          if (useOverlay && region != null) {
            compareParts.add((regionLabel: region.name, model: model));
            for (final c in compareList) {
              final m = buildChartForRegion(
                ast: detail.ast,
                rows: detail.rows,
                regionId: c.id,
                regionName: c.name,
                titleTemplate: detail.titleTemplate,
                chartType: detail.chartType,
              );
              if (m == null) {
                compareMissing.add(c.name);
              } else {
                compareParts.add((regionLabel: c.name, model: m));
              }
            }
          }
          final overlayModel = useOverlay
              ? mergeStatisticChartModels(
                  title: model.title,
                  parts: compareParts,
                )
              : null;

          return ListView(
            physics: _refreshScrollPhysics,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _ProviderCredit(
                provider: detail.provider,
                statisticSlug: detail.slug,
                originUrl: detail.originUrl,
                datasetTitle: detail.metadataTitle,
              ),
              const Gap(12),
              if (_detailCategoryBadge(detail) != null) ...[
                _detailCategoryBadge(detail)!,
                const Gap(8),
              ],
              if (multiView) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final view in viewOptions)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _selectChartView(
                          view: view,
                          slug: detail.slug,
                        ),
                        child: FBadge(
                          variant: view == activeType
                              ? FBadgeVariant.primary
                              : FBadgeVariant.secondary,
                          child: Text(
                            regionStatisticChartTypeLabel(l10n, view),
                          ),
                        ),
                      ),
                  ],
                ),
                const Gap(12),
              ],
              if (canCompare && peers.isNotEmpty) ...[
                FButton(
                  variant: FButtonVariant.outline,
                  prefix: const Icon(FLucideIcons.gitCompareArrows),
                  onPress: () => _pickCompareRegions(
                    peers: peers,
                    statisticSlug: detail.slug,
                  ),
                  child: Text(
                    compareList.isEmpty
                        ? l10n.regionStatisticCompareCta
                        : l10n.regionStatisticCompareChangeCount(
                            compareList.length,
                          ),
                  ),
                ),
                if (compareList.isNotEmpty) ...[
                  const Gap(8),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: () => setState(() => _compareRegions.clear()),
                    child: Text(l10n.regionStatisticCompareClear),
                  ),
                  if (useOverlay) ...[
                    const Gap(8),
                    Text(
                      l10n.regionStatisticCompareOverlayHint,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
                const Gap(12),
              ],
              if (useOverlay && overlayModel != null)
                _chartFor(
                  chartType: activeType,
                  keyPrefix:
                      'overlay_${detail.slug}_${compareList.length}_$activeType',
                  model: overlayModel,
                )
              else
                _chartFor(
                  chartType: activeType,
                  keyPrefix: 'main_${detail.slug}_$activeType',
                  model: model,
                ),
              if (useOverlay) ...[
                for (final name in compareMissing) ...[
                  const Gap(8),
                  Text(
                    '${l10n.regionStatisticCompareHeading(name)} - ${l10n.regionStatisticCompareEmpty}',
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
              ],
              // Pie: tetap satu chart per kecamatan (overlay kurang tepat).
              if (!useOverlay)
                for (final compare in compareList) ...[
                  const Gap(16),
                  Text(
                    l10n.regionStatisticCompareHeading(compare.name),
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(10),
                  Builder(
                    builder: (context) {
                      final compareModel = buildChartForRegion(
                        ast: detail.ast,
                        rows: detail.rows,
                        regionId: compare.id,
                        regionName: compare.name,
                        titleTemplate: detail.titleTemplate,
                        chartType: detail.chartType,
                      );
                      if (compareModel == null) {
                        return Text(
                          l10n.regionStatisticCompareEmpty,
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        );
                      }
                      return _chartFor(
                        chartType: activeType,
                        keyPrefix:
                            'cmp_${compare.slug}_${detail.slug}_$activeType',
                        model: compareModel,
                      );
                    },
                  ),
                ],
            ],
          );
        },
        ),
      ),
    );
  }
}

class _ChartStatusPanel extends StatelessWidget {
  const _ChartStatusPanel({
    required this.icon,
    required this.badge,
    required this.title,
    required this.body,
    required this.hint,
    required this.datasetTitle,
    required this.onRetry,
    required this.retryLabel,
  });

  final IconData icon;
  final String? badge;
  final String title;
  final String body;
  final String? hint;
  final String datasetTitle;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          datasetTitle,
          style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w700),
        ),
        const Gap(20),
        Icon(icon, size: 48, color: theme.colors.primary),
        const Gap(12),
        if (badge != null) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: FBadge(
              variant: FBadgeVariant.outline,
              child: Text(badge!),
            ),
          ),
          const Gap(10),
        ],
        Text(
          title,
          style: theme.typography.body.lg.copyWith(fontWeight: FontWeight.w700),
        ),
        const Gap(8),
        Text(
          body,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        if (hint != null && hint!.trim().isNotEmpty) ...[
          const Gap(8),
          Text(
            hint!,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (onRetry != null) ...[
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            prefix: const Icon(FLucideIcons.refreshCw),
            onPress: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ],
    );
  }
}

class _ProviderCredit extends StatelessWidget {
  const _ProviderCredit({
    required this.provider,
    required this.statisticSlug,
    this.originUrl,
    this.datasetTitle,
  });

  final StatisticProviderCredit provider;
  final String statisticSlug;
  final String? originUrl;
  final String? datasetTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final providerUri = Uri.tryParse(provider.url);
    final origin = originUrl?.trim();
    final originUri =
        origin != null && origin.isNotEmpty ? Uri.tryParse(origin) : null;
    final httpsOrigin =
        originUri != null && originUri.scheme == 'https' ? originUri : null;
    final httpsProvider = providerUri != null && providerUri.isScheme('https')
        ? providerUri
        : null;
    final primaryUri = httpsOrigin ?? httpsProvider;

    if (primaryUri == null) {
      return const SizedBox.shrink();
    }

    final logo = provider.logoUrl?.trim();
    final hasLogo = logo != null && logo.isNotEmpty;
    final desc = provider.description?.trim();
    final sheetTitle = (datasetTitle != null && datasetTitle!.trim().isNotEmpty)
        ? datasetTitle!.trim()
        : provider.name;
    final opensOrigin = httpsOrigin != null;
    final sheetBody = opensOrigin
        ? l10n.exploreStatistikOriginSheetBody
        : ((desc != null && desc.isNotEmpty)
            ? desc
            : l10n.regionStatisticSourceSheetBody);
    final sheetOpenLabel = opensOrigin
        ? l10n.exploreStatistikOpenOrigin
        : l10n.exploreStatistikOpenProviderSite;
    final showProviderSecondary = httpsOrigin != null &&
        httpsProvider != null &&
        httpsOrigin.toString() != httpsProvider.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.regionStatisticSourceLabel,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Gap(6),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              unawaited(
                AnalyticsService.instance.logWilayahStatisticProviderTap(
                  slug: statisticSlug,
                  provider: provider.name,
                ),
              );
              if (httpsOrigin != null) {
                unawaited(
                  AnalyticsService.instance.logExploreStatistikOriginTap(
                    slug: statisticSlug,
                  ),
                );
              }
              unawaited(
                showRegionOpenUrlSheet(
                  context,
                  title: sheetTitle,
                  body: sheetBody,
                  uri: primaryUri,
                  logoUrl: hasLogo ? logo : null,
                  openButtonLabel: sheetOpenLabel,
                  secondaryUri:
                      showProviderSecondary ? httpsProvider : null,
                  secondaryOpenButtonLabel: showProviderSecondary
                      ? l10n.exploreStatistikOpenProviderSite
                      : null,
                ),
              );
            },
            child: Ink(
              decoration: BoxDecoration(
                color: theme.colors.secondary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Row(
                  children: [
                    if (hasLogo)
                      RegionProviderLogo(url: logo, size: 52)
                    else
                      Icon(
                        FLucideIcons.building2,
                        size: 40,
                        color: theme.colors.mutedForeground,
                      ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.regionStatisticCredit(provider.name),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.sm.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (httpsOrigin != null &&
                              sheetTitle != provider.name) ...[
                            const Gap(2),
                            Text(
                              sheetTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                          ] else if (desc != null && desc.isNotEmpty) ...[
                            const Gap(2),
                            Text(
                              desc,
                              maxLines: 2,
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
                      size: 18,
                      color: theme.colors.mutedForeground,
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
