import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../domain/sambas_map_config.dart';
import '../../explore_router.dart';
import 'sambas_map_view.dart';

/// Living-poster MapLibre full-bleed di hub Eksplorasi.
///
/// Tinggi = CoverHero compact. Gesture mati; tap buka Wilayah.
/// Caption = kartu kaca (pola CoverHero) supaya selaras halaman lain.
class ExploreMapHero extends StatelessWidget {
  const ExploreMapHero({super.key});

  void _openWilayah(BuildContext context, {required String mode}) {
    unawaited(AnalyticsService.instance.logMapOpen(entry: 'hero', mode: mode));
    context.push(
      ExploreRouter.category.path.replaceFirst(':id', 'wilayah'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final width = MediaQuery.sizeOf(context).width;
    final height = ProfileIdentityHeader.coverHeightOf(
      ProfileHeaderVariant.compact,
      width,
    );
    if (height <= 0) return const SizedBox.shrink();

    final bottomFadeHeight = (height * 0.14).clamp(28.0, 40.0);
    // Ekor gradien sampai dasar hero. Putus di tengah jadi garis.
    // Terang lebih putih karena peta Liberty sudah pucat. Gelap tetap hitam tipis.
    final veilColors = isLight
        ? [
            Colors.white.withValues(alpha: 0.94),
            Colors.white.withValues(alpha: 0.62),
            Colors.white.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0),
          ]
        : [
            Colors.black.withValues(alpha: 0.35),
            Colors.black.withValues(alpha: 0.16),
            Colors.black.withValues(alpha: 0.06),
            Colors.black.withValues(alpha: 0.02),
            Colors.black.withValues(alpha: 0),
          ];
    final glassFill = isLight
        ? Colors.white.withValues(alpha: 0.60)
        : Colors.black.withValues(alpha: 0.42);
    final glassBorder = isLight
        ? Colors.white.withValues(alpha: 0.55)
        : Colors.white.withValues(alpha: 0.14);
    final titleColor = isLight ? theme.colors.foreground : Colors.white;
    final subtitleColor = isLight
        ? theme.colors.foreground.withValues(alpha: 0.85)
        : Colors.white.withValues(alpha: 0.92);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          SambasMapView(
            initialCameraPosition: SambasMapConfig.heroCamera,
            interactive: false,
            analyticsEntry: 'hero',
            onFallbackTap: () => _openWilayah(context, mode: 'poster'),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.22, 0.5, 0.78, 1.0],
                  colors: veilColors,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: bottomFadeHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.colors.background.withValues(alpha: 0),
                      theme.colors.background,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: glassFill,
                      border: Border.all(color: glassBorder),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ColoredBox(
                            color: theme.colors.primary,
                            child: const SizedBox(width: 4),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    l10n.exploreMapHeroTitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.typography.body.lg.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: titleColor,
                                      height: 1.2,
                                    ),
                                  ),
                                  const Gap(3),
                                  Text(
                                    l10n.exploreMapHeroBody,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.typography.body.xs.copyWith(
                                      color: subtitleColor,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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
                highlightColor: theme.colors.primary.withValues(alpha: 0.04),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
