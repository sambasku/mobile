import 'dart:async' show unawaited;
import 'dart:ui' show ImageFilter;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/analytics_service.dart';
import '../../core/widgets/image_preview.dart';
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
        child: GestureDetector(
          onTap: () {
            unawaited(AnalyticsService.instance.logCoverHeroPreview());
            unawaited(showImagePreview(context, urls: [asset]));
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Semantics(
                  button: true,
                  label: semanticLabel,
                  child: Image.asset(
                    asset,
                    fit: BoxFit.cover,
                    semanticLabel: semanticLabel,
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: CoverGlassBackdrop(
                    cover: Image.asset(asset, fit: BoxFit.cover),
                    coverHeight: totalHeight - topInset,
                    inset: 12,
                    child: CoverGlassBand(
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Memberi [CoverGlassBand] salinan gambar cover di belakangnya untuk diblur.
///
/// Band harus berjarak [inset] dari sisi kiri, kanan, dan bawah cover, supaya
/// salinannya jatuh tepat di atas gambar asli.
class CoverGlassBackdrop extends InheritedWidget {
  const CoverGlassBackdrop({
    super.key,
    required this.cover,
    required this.coverHeight,
    required this.inset,
    required super.child,
  });

  final Widget cover;
  final double coverHeight;
  final double inset;

  static CoverGlassBackdrop? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CoverGlassBackdrop>();

  @override
  bool updateShouldNotify(CoverGlassBackdrop oldWidget) =>
      cover != oldWidget.cover ||
      coverHeight != oldWidget.coverHeight ||
      inset != oldWidget.inset;
}

/// Kartu frosted glass di dasar cover (token bersama CoverHero + profil inset).
///
/// Alpha sedang + blur kuat; light 0.60 supaya teks kecil tetap terbaca (#490).
///
/// Jangan pakai [BackdropFilter] di sini. Ia memblur apa pun yang sedang ada di
/// belakang kartu di layar, termasuk halaman lain dan peta native Eksplorasi
/// yang tersingkap saat swipe back, sehingga blur-nya glitch. Yang diblur
/// adalah salinan cover dari [CoverGlassBackdrop]; tanpa itu (cover peta),
/// kartu memakai isian yang lebih pekat tanpa blur.
class CoverGlassBand extends StatelessWidget {
  const CoverGlassBand({super.key, required this.child, this.dense = false});

  static const double radius = 14;

  /// Profil cover: padding/radius lebih rapat (floating compact).
  final bool dense;

  final Widget child;

  double get _radius => dense ? 12 : radius;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final backdrop = CoverGlassBackdrop.maybeOf(context);
    final glassFill = isLight
        ? Colors.white.withValues(alpha: backdrop == null ? 0.86 : 0.60)
        : Colors.black.withValues(alpha: backdrop == null ? 0.72 : 0.42);
    final glassBorder = isLight
        ? Colors.white.withValues(alpha: 0.55)
        : Colors.white.withValues(alpha: 0.14);

    final stripW = dense ? 3.0 : 4.0;
    final contentPad = dense
        ? const EdgeInsets.fromLTRB(9, 4, 6, 4)
        : const EdgeInsets.fromLTRB(12, 6, 8, 6);

    return ClipRRect(
      borderRadius: BorderRadius.circular(_radius),
      // Stack: strip kiri full-height tanpa IntrinsicHeight (child bisa
      // LayoutBuilder) atau Row stretch (overlay maxHeight ∞).
      child: Stack(
        children: [
          if (backdrop != null)
            Positioned(
              left: -backdrop.inset,
              right: -backdrop.inset,
              bottom: -backdrop.inset,
              height: backdrop.coverHeight,
              child: ExcludeSemantics(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: 20,
                    sigmaY: 20,
                    tileMode: TileMode.mirror,
                  ),
                  child: backdrop.cover,
                ),
              ),
            ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: glassFill,
                border: Border.all(color: glassBorder),
                borderRadius: BorderRadius.circular(_radius),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: stripW,
            child: ColoredBox(color: theme.colors.primary),
          ),
          Padding(padding: contentPad, child: child),
        ],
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
