import 'dart:ui' show ImageFilter;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_identity_header.dart';

/// Cover hero inset rounded (iOS-style): gambar dalam kartu + kartu kaca di
/// dasar (judul & subjudul). Bukan full-bleed - jangan bungkus
/// [OverlapAboveBox]. Dipakai pantun, komunitas, wisata, kuliner, acara,
/// usaha, tutur adat, karya, layanan publik, ensiklopedia, bejelujor.
///
/// Kartu kaca ikut brightness. Tinggi luar termasuk [topInset]; tinggi gambar
/// dari lebar kartu `(screenWidth - 2 * horizontalInset) / aspect`.
class CoverHero extends StatelessWidget {
  const CoverHero({
    super.key,
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.semanticLabel,
  });

  static const double horizontalInset = 12;
  static const double topInset = 8;
  static const double radius = 16;

  final String asset;
  final String title;
  final String subtitle;
  final String semanticLabel;

  /// Tinggi total widget (padding atas + tinggi kartu).
  static double heightOf(double screenWidth) {
    final cardWidth = (screenWidth - horizontalInset * 2).clamp(
      0.0,
      double.infinity,
    );
    return topInset + cardWidth / ProfileIdentityHeader.coverAspectCompact;
  }

  /// Tinggi media inset untuk rasio bebas (detail 16:10, ensiklopedia, dll).
  static double mediaHeightOf(double screenWidth, double aspectRatio) {
    final cardWidth = (screenWidth - horizontalInset * 2).clamp(
      0.0,
      double.infinity,
    );
    return topInset + cardWidth / aspectRatio;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final totalHeight = heightOf(screenWidth);

    // Alpha sedang + blur kuat = frosted glass; 0.7+ terasa kartu solid.
    // Light 0.60: di bawah itu foto terang menembus, subtitle kecil susah
    // dibaca (#490).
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
      height: totalHeight,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          horizontalInset,
          topInset,
          horizontalInset,
          0,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                asset,
                fit: BoxFit.cover,
                semanticLabel: semanticLabel,
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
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
                                padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      title,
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
                                      subtitle,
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
                          ],
                        ),
                      ),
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

/// Media (gambar / carousel) inset rounded - token sama [CoverHero] (#527).
class InsetRoundedMedia extends StatelessWidget {
  const InsetRoundedMedia({
    super.key,
    required this.child,
    this.bottomInset = 0,
  });

  final Widget child;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        CoverHero.horizontalInset,
        CoverHero.topInset,
        CoverHero.horizontalInset,
        bottomInset,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CoverHero.radius),
        child: child,
      ),
    );
  }
}
