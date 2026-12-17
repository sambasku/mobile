import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/models/external_link.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../event/presentation/providers/event_providers.dart';
import '../../../event/presentation/widgets/event_ui.dart';
import '../../domain/region_wikipedia.dart';
import '../providers/regions_providers.dart';
import '../widgets/region_statistics_section.dart';
import '../widgets/region_villages_section.dart';

enum _RegionFilter { profil, desa, statistik }

/// Detail kecamatan/desa.
/// Kecamatan: chip Profil | Desa | Statistik.
/// Desa: profil + agenda (Statistik = v2).
class RegionDetailPage extends ConsumerStatefulWidget {
  const RegionDetailPage.kecamatan({super.key, required this.slug})
    : isKecamatan = true;

  const RegionDetailPage.desa({super.key, required this.slug})
    : isKecamatan = false;

  /// Kecamatan: slug id katalog wilayah. Desa: kode BPS (id).
  final String slug;

  final bool isKecamatan;

  @override
  ConsumerState<RegionDetailPage> createState() => _RegionDetailPageState();
}

class _RegionDetailPageState extends ConsumerState<RegionDetailPage> {
  _RegionFilter _filter = _RegionFilter.profil;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      final a = AnalyticsService.instance;
      unawaited(
        widget.isKecamatan
            ? a.logWilayahKecDetailOpen(slug: widget.slug)
            : a.logWilayahDesaDetailOpen(slug: widget.slug),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final regions = ref.watch(regionsProvider).value ?? const [];
    final isKec = widget.isKecamatan;

    final region = isKec
        ? regions.where((r) => r.slug == widget.slug).firstOrNull
        : regions.where((r) => r.code == widget.slug).firstOrNull;
    final name = region?.name ?? widget.slug;

    final desaCount = region == null
        ? 0
        : regions.where((r) => r.parentId == region.id).length;

    final wikiUri = region == null ? null : wikipediaUriForRegion(region);

    final profil = ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        Text(
          isKec
              ? l10n.regionKecamatanTitle(name)
              : l10n.regionDesaTitle(name),
          style: theme.typography.body.lg.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (isKec && desaCount > 0) ...[
          const Gap(4),
          Text(
            l10n.regionVillageCount('$desaCount'),
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (wikiUri != null) ...[
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            prefix: const Icon(FLucideIcons.bookOpen),
            onPress: () {
              unawaited(
                AnalyticsService.instance.logWilayahWikipediaOpen(
                  slug: widget.slug,
                  isKecamatan: isKec,
                ),
              );
              unawaited(launchInAppBrowserUrl(wikiUri));
            },
            child: Text(l10n.regionWikipediaButton),
          ),
        ],
        const Gap(16),
        Text(
          isKec ? l10n.regionKecamatanComingSoon : l10n.regionDesaComingSoon,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        if (!isKec && region != null)
          buildEventMiniList(
                context,
                ref.watch(eventsForVillageProvider(region.id)).value ??
                    const [],
                title: l10n.regionAgendaDesa(name),
              ) ??
              const SizedBox.shrink(),
      ],
    );

    final header = FHeader.nested(
      title: Text(isKec ? l10n.wilayahDesaInKecamatan(name) : name),
      prefixes: [
        FHeaderAction.back(onPress: () => context.pop()),
      ],
    );

    if (!isKec || region == null) {
      return FScaffold(
        header: header,
        childPad: false,
        child: profil,
      );
    }

    return FScaffold(
      header: header,
      childPad: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _FilterChip(
                  label: l10n.regionTabProfil,
                  selected: _filter == _RegionFilter.profil,
                  onTap: () => setState(() => _filter = _RegionFilter.profil),
                ),
                _FilterChip(
                  label: l10n.regionTabDesa,
                  selected: _filter == _RegionFilter.desa,
                  onTap: () => setState(() => _filter = _RegionFilter.desa),
                ),
                _FilterChip(
                  label: l10n.regionTabStatistik,
                  selected: _filter == _RegionFilter.statistik,
                  onTap: () =>
                      setState(() => _filter = _RegionFilter.statistik),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (_filter) {
              _RegionFilter.profil => profil,
              _RegionFilter.desa => RegionVillagesSection(region: region),
              _RegionFilter.statistik => RegionStatisticsSection(
                region: region,
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: FBadge(
        variant: selected ? FBadgeVariant.primary : FBadgeVariant.secondary,
        child: Text(label),
      ),
    );
  }
}
