import 'dart:async';

import 'package:forui/forui.dart';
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
  var _loggedOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final listAsync = ref.watch(enabledStatisticsProvider);

    Future<void> refresh() =>
        ref.refresh(enabledStatisticsProvider.future);

    return RefreshIndicator(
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
          children: [
            Text(
              l10n.regionStatisticLoadError,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
        data: (items) {
          if (items.isEmpty) {
            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Text(
                  l10n.regionStatisticEmpty,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            );
          }
          if (!_loggedOpen) {
            _loggedOpen = true;
            unawaited(
              AnalyticsService.instance.logWilayahStatisticTabOpen(
                kecSlug: widget.region.slug,
                count: items.length,
              ),
            );
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // Selaras chip filter + tab Profil (16 horizontal).
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              FTileGroup(
                children: [
                  for (final item in items)
                    _StatisticListTile(
                      item: item,
                      regionName: widget.region.name,
                      kecSlug: widget.region.slug,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatisticListTile extends StatelessWidget with FTileMixin {
  const _StatisticListTile({
    required this.item,
    required this.regionName,
    required this.kecSlug,
  });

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

    return FTile(
      // Baris 1: logo/ikon + nama provider. Baris 2: judul dataset (max 3).
      title: Text(
        item.provider.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        title,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: theme.typography.body.xs.copyWith(
          color: theme.colors.mutedForeground,
        ),
      ),
      prefix: hasLogo
          ? RegionProviderLogo(
              url: logo,
              size: 44,
              borderRadius: 8,
              showBorder: false,
            )
          : Icon(
              switch (item.chartType) {
                'pie' => FLucideIcons.chartPie,
                'bar_horizontal' || 'bar_vertical' => FLucideIcons.chartColumn,
                _ => FLucideIcons.chartLine,
              },
              color: theme.colors.primary,
            ),
      suffix: const Icon(FLucideIcons.chevronRight),
      onPress: () {
        unawaited(
          AnalyticsService.instance.logWilayahStatisticItemTap(
            slug: item.slug,
            kecSlug: kecSlug,
          ),
        );
        context.push(ExploreRouter.kecamatanStatisticPath(kecSlug, item.slug));
      },
      semanticsLabel: l10n.regionStatisticListItemSemantics(
        '${item.provider.name}. $title',
      ),
    );
  }
}
