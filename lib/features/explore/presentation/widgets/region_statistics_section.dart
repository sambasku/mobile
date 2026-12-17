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
import 'region_open_url_sheet.dart';

/// Chip Statistik: daftar master aktif (gaya tile notifikasi).
/// Tap → push halaman chart AST.
class RegionStatisticsSection extends ConsumerStatefulWidget {
  const RegionStatisticsSection({super.key, required this.region});

  final Region region;

  @override
  ConsumerState<RegionStatisticsSection> createState() =>
      _RegionStatisticsSectionState();
}

class _RegionStatisticsSectionState
    extends ConsumerState<RegionStatisticsSection> {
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

  /// Infinite scroll: muat halaman berikut saat sisa scroll < 200 px. Dipanggil
  /// juga post-frame supaya daftar pendek (belum menutup viewport) terisi.
  Future<void> _maybeLoadMore() async {
    if (_loadBusy || !_scroll.hasClients) return;
    final data = ref.read(statisticsListProvider(_q)).value;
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
      await ref.read(statisticsListProvider(_q).notifier).loadMore();
    } finally {
      _loadBusy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final listAsync = ref.watch(statisticsListProvider(_q));

    Future<void> refresh() =>
        ref.read(statisticsListProvider(_q).notifier).reload();

    Widget mutedText(String text) => Text(
      text,
      style: theme.typography.body.sm.copyWith(
        color: theme.colors.mutedForeground,
      ),
    );

    // Di luar ListView supaya fokus/ketikan tidak hilang saat daftar rebuild.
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
                kecSlug: widget.region.slug,
                count: items.length,
              ),
            );
          }
          if (_q.isNotEmpty && _loggedSearchFor != _q) {
            _loggedSearchFor = _q;
            unawaited(
              AnalyticsService.instance.logWilayahStatisticSearch(
                kecSlug: widget.region.slug,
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
              // Selaras chip filter + tab Profil (16 horizontal).
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                sliver: SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => _StatisticRow(
                    item: items[i],
                    regionName: widget.region.name,
                    kecSlug: widget.region.slug,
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
                          .read(statisticsListProvider(_q).notifier)
                          .loadMore(),
                      child: Text(l10n.commonRetry),
                    ),
                  ),
                ),
              // Sisakan gesture bar + ruang napas di akhir daftar.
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

/// Baris daftar statistik (pola `_PlaceCard`): thumb rounded 12, judul tebal,
/// provider berwarna primary, ikon chart kecil di akhir.
class _StatisticRow extends StatelessWidget {
  const _StatisticRow({
    required this.item,
    required this.regionName,
    required this.kecSlug,
  });

  static const _thumbSize = 56.0;

  final StatisticListItem item;
  final String regionName;
  final String kecSlug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final title = item.titleTemplate.replaceAll('{name}', regionName);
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
                kecSlug: kecSlug,
              ),
            );
            context.push(
              ExploreRouter.kecamatanStatisticPath(kecSlug, item.slug),
            );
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
                            switch (item.chartType) {
                              'pie' => FLucideIcons.chartPie,
                              'bar_horizontal' ||
                              'bar_vertical' => FLucideIcons.chartColumn,
                              _ => FLucideIcons.chartLine,
                            },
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
}
