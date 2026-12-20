import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../domain/entities/region.dart';
import '../../explore_router.dart';
import 'statistics_catalog_section.dart';

/// Chip Statistik di profil kecamatan: daftar master `geo_scope=kecamatan`.
class RegionStatisticsSection extends ConsumerWidget {
  const RegionStatisticsSection({super.key, required this.region});

  final Region region;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StatisticsCatalogSection(
      geoScope: 'kecamatan',
      regionNameForTitle: region.name,
      analyticsWilayahKey: region.slug,
      onItemTap: (item) => context.push(
        ExploreRouter.kecamatanStatisticPath(region.slug, item.slug),
      ),
    );
  }
}