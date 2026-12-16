import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/region.dart';
import '../../explore_router.dart';
import '../providers/regions_providers.dart';

/// Chip Desa: semua desa satu kecamatan (A-Z). Tap -> detail desa.
class RegionVillagesSection extends ConsumerStatefulWidget {
  const RegionVillagesSection({super.key, required this.region});

  final Region region;

  @override
  ConsumerState<RegionVillagesSection> createState() =>
      _RegionVillagesSectionState();
}

class _RegionVillagesSectionState extends ConsumerState<RegionVillagesSection> {
  var _loggedOpen = false;

  /// Hard miss L1 lalu bangun ulang daftar (pola refresh data CDN).
  Future<void> _refresh() async {
    await ref.read(regionsRefreshProvider.future);
    ref.invalidate(regionsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final async = ref.watch(regionsProvider);

    if (async.isLoading && !async.hasValue) {
      return const Center(child: FCircularProgress());
    }

    final villages =
        (async.value ?? const <Region>[])
            .where((r) => r.parentId == widget.region.id)
            .toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

    if (!_loggedOpen && villages.isNotEmpty) {
      _loggedOpen = true;
      unawaited(
        AnalyticsService.instance.logWilayahVillageTabOpen(
          kecSlug: widget.region.slug,
          count: villages.length,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: villages.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                Text(
                  l10n.regionVillageEmpty,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            )
          : CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.regionVillageListHeader('${villages.length}'),
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.separated(
                    itemCount: villages.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) => _VillageRow(
                      village: villages[i],
                      kecamatanName: widget.region.name,
                      kecSlug: widget.region.slug,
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
            ),
    );
  }
}

class _VillageRow extends StatelessWidget {
  const _VillageRow({
    required this.village,
    required this.kecamatanName,
    required this.kecSlug,
  });

  static const _thumbSize = 36.0;

  final Region village;
  final String kecamatanName;
  final String kecSlug;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    // Kode BPS sebagai slug: id desa mengandung "/" yang memecah segmen path.
    final code = village.code ?? village.id;

    return Semantics(
      button: true,
      label: l10n.regionVillageItemSemantics(village.name),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            unawaited(
              AnalyticsService.instance.logWilayahVillageItemTap(
                kecSlug: kecSlug,
                desaCode: code,
              ),
            );
            unawaited(
              context.push(
                ExploreRouter.desa.path.replaceFirst(
                  ':slug',
                  Uri.encodeComponent(code),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: _thumbSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.muted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      FLucideIcons.mapPin,
                      size: 18,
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
                        village.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                      const Gap(4),
                      Text(
                        kecamatanName,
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
