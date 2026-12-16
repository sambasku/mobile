import 'dart:ui';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'profile_identity_header.dart';

/// Cover hero full-bleed: gambar + scrim ringan + kartu kaca melayang di
/// dasar (judul & subjudul). Kartu inset, sudut membulat, aksen vertikal.
/// Dipakai pantun, komunitas, wisata, kuliner, acara, usaha, tutur adat,
/// karya, layanan publik, ensiklopedia, bejelujor.
///
/// Kartu kaca ikut brightness. Fade bawah tipis di tepi saja supaya
/// [BackdropFilter] tetap blur foto (bukan solid background halaman).
class CoverHero extends StatelessWidget {
  const CoverHero({
    super.key,
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.semanticLabel,
  });

  final String asset;
  final String title;
  final String subtitle;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isLight = Theme.of(context).brightness == Brightness.light;
    final coverHeight = ProfileIdentityHeader.coverHeightOf(
      ProfileHeaderVariant.compact,
      MediaQuery.sizeOf(context).width,
    );

    // Tipis: hanya rapiin tepi ke halaman. Fade tebal dulu menutup foto di
    // belakang kartu → blur jadi "kaca palsu" (solid bg).
    final bottomFadeHeight = (coverHeight * 0.14).clamp(28.0, 40.0);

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
      height: coverHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(asset, fit: BoxFit.cover, semanticLabel: semanticLabel),
          // Scrim atas: ikon bar melayang tetap terbaca.
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.35, 0.55],
                  colors: [
                    Color(0x59000000),
                    Color(0x14000000),
                    Color(0x00000000),
                  ],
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
          // Inset 12: sejajar search/chip di bawah hero (bukan 16 vs 12).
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
                            padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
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
                                  subtitle,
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
        ],
      ),
    );
  }
}
