import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../domain/sambas_map_config.dart';
import '../../explore_router.dart';
import 'sambas_map_view.dart';

/// Living-poster MapLibre inset rounded di hub Eksplorasi (pola [CoverHero]).
///
/// Gesture mati; tap buka Wilayah. Caption = kartu kaca selaras halaman lain.
class ExploreMapHero extends StatelessWidget {
  const ExploreMapHero({super.key});

  void _openWilayah(BuildContext context, {required String mode}) {
    unawaited(AnalyticsService.instance.logMapOpen(entry: 'hero', mode: mode));
    context.push(ExploreRouter.category.path.replaceFirst(':id', 'wilayah'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final width = MediaQuery.sizeOf(context).width;
    final height = CoverHero.heightOf(width);
    if (height <= 0) return const SizedBox.shrink();

    final titleColor = isLight ? theme.colors.foreground : Colors.white;
    final subtitleColor = isLight
        ? theme.colors.foreground.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.92);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          CoverHero.horizontalInset,
          CoverHero.topInset,
          CoverHero.horizontalInset,
          0,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(CoverHero.radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              SambasMapView(
                initialCameraPosition: SambasMapConfig.heroCamera,
                interactive: false,
                analyticsEntry: 'hero',
                onFallbackTap: () => _openWilayah(context, mode: 'poster'),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: IgnorePointer(
                  child: CoverGlassBand(
                    dense: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.exploreMapHeroTitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w700,
                            color: titleColor,
                            height: 1.2,
                          ),
                        ),
                        const Gap(1),
                        Text(
                          l10n.exploreMapHeroBody,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs2.copyWith(
                            color: subtitleColor,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _openWilayah(context, mode: 'live'),
                    splashColor: theme.colors.primary.withValues(alpha: 0.08),
                    highlightColor: theme.colors.primary.withValues(
                      alpha: 0.04,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
