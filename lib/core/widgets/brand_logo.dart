import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';

import '../../flavors.dart';
import '../theme/app_fonts.dart';
import 'beta_badge.dart';

const kBrandMarkAsset = 'assets/icons/logo.png';
const kBrandMarkSvgAsset = 'assets/svg/sambasku_v2.svg';
const kBrandMarkAndroid12Asset = 'assets/icons/logo_android12.png';

/// Slot BrandMark hero (login, onboarding, about).
const kBrandMarkHeroSize = 248.0;

/// Padding dalam slot hero. Logo v2 full-bleed; inset ini mengecilkan
/// kotak emas ke lebar logo alpha lama (~110 di slot 248).
const kBrandMarkHeroPad = 68.0;

/// Sisi SVG di dalam slot hero setelah padding.
const kBrandMarkHeroInnerSize = kBrandMarkHeroSize - kBrandMarkHeroPad * 2;

/// Logo splash custom: lebih kecil dari slot hero.
const kBrandMarkSplashSize = 168.0;

/// Radius kotak emas BrandMark (about, login, onboarding).
const kBrandMarkRadius = 15.0;

/// Logo v2: SVG utuh (kotak emas + maskot + mata stroke). Login, onboarding,
/// about, splash. [splash] true tanpa ClipRRect.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 168,
    this.frameBuilder,
    this.splash = false,
  });

  final double size;
  final ImageFrameBuilder? frameBuilder;

  /// Splash: SVG tanpa radius. Default: ClipRRect 15.
  final bool splash;

  @override
  Widget build(BuildContext context) {
    final pad = splash ? 0.0 : kBrandMarkHeroPad * (size / kBrandMarkHeroSize);
    final inner = size - pad * 2;
    final mark = SvgPicture.asset(
      kBrandMarkSvgAsset,
      width: inner,
      height: inner,
      fit: BoxFit.contain,
      semanticsLabel: 'SambasKu',
    );
    final clipped = splash
        ? mark
        : ClipRRect(
            borderRadius: BorderRadius.circular(kBrandMarkRadius),
            child: mark,
          );
    // Align: ListView kasih lebar ketat. Tanpa ini slot 248 melebar,
    // ClipRRect jadi persegi panjang, sudut kotak emas tidak terpotong.
    final child = pad == 0
        ? clipped
        : Align(
            alignment: Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: SizedBox(
              width: size,
              height: size,
              child: Padding(padding: EdgeInsets.all(pad), child: clipped),
            ),
          );
    // SVG lokal siap di frame pertama; login Skeletonizer tetap selesai.
    if (frameBuilder != null) {
      return frameBuilder!(context, child, 0, true);
    }
    return child;
  }
}

/// Logo persegi v2 (`logo.png`), radius 15. Staging = production.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size,
    this.borderRadius = 15,
    this.frameBuilder,
  });

  final double? size;
  final double borderRadius;
  final ImageFrameBuilder? frameBuilder;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        F.logoAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        frameBuilder: frameBuilder,
        errorBuilder: (context, error, stackTrace) {
          final fallback = Container(
            width: size ?? 120,
            height: size ?? 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              color: Colors.grey.shade200,
            ),
            child: Icon(
              Icons.menu_book_rounded,
              size: (size ?? 120) * 0.4,
              color: Colors.grey,
            ),
          );
          // errorBuilder menggantikan frameBuilder; tetap laporkan "sudah
          // selesai" supaya Skeletonizer di login tidak shimmer selamanya.
          if (frameBuilder != null) {
            return frameBuilder!(context, fallback, 0, true);
          }
          return fallback;
        },
      ),
    );
  }
}

/// Wordmark teks `SambasKu`, DM Sans Bold.
/// Warna ikut token tema `foreground`. App bar tab Home.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.height = 28, this.showBetaBadge = true});

  final double height;

  /// Set false untuk halaman yang tidak ingin badge Beta (mis. Baleho).
  final bool showBetaBadge;

  @override
  Widget build(BuildContext context) {
    final wordmark = Text(
      'SambasKu',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppFonts.dmSans(
        fontSize: height,
        fontWeight: FontWeight.w700,
        height: 1,
      ).copyWith(color: context.theme.colors.foreground),
    );
    if (!showBetaBadge || !F.isBeta) return wordmark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [wordmark, const SizedBox(width: 4), const BetaBadge()],
    );
  }
}
