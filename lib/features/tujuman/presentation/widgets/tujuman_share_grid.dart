import 'dart:math' as math;
import 'dart:typed_data';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../share/presentation/share_card_renderer.dart';
import '../../domain/tujuman_models.dart';
import 'tujuman_tile_row.dart';

/// Kartu share Tujuman 1:1 gaya OG (#524): header + copy + grid + footer brand.
///
/// Ini template kanonik - sample preview wajib dari widget ini (bukan mockup AI).
class TujumanShareGrid extends StatelessWidget {
  const TujumanShareGrid({
    super.key,
    required this.letterCount,
    required this.guesses,
    required this.displayName,
    required this.copy,
    this.avatarUrl,
    this.spacing = 6,
  });

  static const logicalSize = 540.0;
  /// PNG raster dari SVG - capture `toImage` lebih stabil daripada SVG.
  static const coverAsset =
      'assets/images/explore_covers/permainan_tujuman.png';
  /// Wordmark putih - selalu di footer navy (kontras).
  static const footerLogoAsset = 'assets/icons/logo_horizontal_dark.png';
  static const footerNavy = Color(0xFF101826);
  static const coverSize = 72.0;
  /// Radius plate cover - kecil supaya ikon tetap kotak, bukan kapsul.
  static const coverRadius = 4.0;
  /// Plate krem: kontras aman di light + dark (tile gelap tidak nyatu hitam).
  static const coverPlateColor = Color(0xFFFDF7E9);
  static const avatarSize = 40.0;
  static const edgePad = 28.0;
  static const footerLogoHeight = 28.0;
  static const footerHeight = 64.0;
  static const tileMin = 22.0;
  static const tileMax = 40.0;

  final int letterCount;
  final List<TujumanGuess> guesses;
  final String displayName;
  final String copy;
  final String? avatarUrl;
  final double spacing;

  /// Tile mengecil otomatis untuk kasus terburuk (8 huruf × 6 baris).
  @visibleForTesting
  static double tileSizeFor({
    required int letterCount,
    required int rows,
    required double maxWidth,
    required double maxHeight,
    double spacing = 6,
  }) {
    final cols = letterCount.clamp(1, 8);
    final r = rows.clamp(1, kTujumanMaxGuesses);
    final gap = cols >= 7 ? 4.0 : spacing;
    final byW = (maxWidth - gap * (cols - 1)) / cols;
    final byH = (maxHeight - gap * (r - 1)) / r;
    return math.min(byW, byH).clamp(tileMin, tileMax);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final gap = letterCount >= 7 ? 4.0 : spacing;

    return SizedBox(
      width: logicalSize,
      height: logicalSize,
      child: ColoredBox(
        color: theme.colors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  edgePad,
                  edgePad,
                  edgePad,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header: nama kiri, cover kanan - copy FULL WIDTH di bawah
                    // supaya tidak tertimpa icon (jangan taruh copy di kolom nama).
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _ShareAvatar(imageUrl: avatarUrl),
                        const Gap(10),
                        Expanded(
                          child: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.typography.body.md.copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              color: theme.colors.foreground,
                            ),
                          ),
                        ),
                        const Gap(10),
                        // Plate krem (radius kecil): tile gelap PNG tidak nyatu hitam.
                        ClipRRect(
                          borderRadius: BorderRadius.circular(coverRadius),
                          child: ColoredBox(
                            color: coverPlateColor,
                            child: Image.asset(
                              coverAsset,
                              width: coverSize,
                              height: coverSize,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Gap(10),
                    Text(
                      copy,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        height: 1.3,
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final size = tileSizeFor(
                            letterCount: letterCount,
                            rows: guesses.isEmpty ? 1 : guesses.length,
                            maxWidth: constraints.maxWidth,
                            maxHeight: constraints.maxHeight,
                            spacing: spacing,
                          );
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (var i = 0; i < guesses.length; i++) ...[
                                  if (i > 0) Gap(gap),
                                  TujumanTileRow(
                                    kind: TujumanRowKind.evaluated,
                                    letterCount: letterCount,
                                    letters: guesses[i].guess,
                                    tiles: guesses[i].tiles,
                                    tileSize: size,
                                    spacing: gap,
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const ColoredBox(
              color: footerNavy,
              child: SizedBox(
                height: footerHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: edgePad),
                  child: Row(
                    children: [
                      Text(
                        'Tujuman',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                      Spacer(),
                      Image(
                        image: AssetImage(footerLogoAsset),
                        height: footerLogoHeight,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareAvatar extends StatelessWidget {
  const _ShareAvatar({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final url = imageUrl?.trim() ?? '';
    return ClipOval(
      child: SizedBox(
        width: TujumanShareGrid.avatarSize,
        height: TujumanShareGrid.avatarSize,
        child: url.isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (context, error, stackTrace) =>
                    _fallback(theme),
              )
            : _fallback(theme),
      ),
    );
  }

  Widget _fallback(FThemeData theme) {
    return ColoredBox(
      color: theme.colors.secondary,
      child: Icon(
        FLucideIcons.user,
        size: 20,
        color: theme.colors.mutedForeground,
      ),
    );
  }
}

/// Render kartu OG offstage (opacity kecil, on-screen) → PNG.
///
/// Jangan pakai `Overlay` di `left: -10000` (#524 Android 16 Impeller).
Future<Uint8List> captureTujumanShareGridPng({
  required BuildContext context,
  required int letterCount,
  required List<TujumanGuess> guesses,
  required String displayName,
  required String copy,
  String? avatarUrl,
}) async {
  final boundaryKey = GlobalKey();
  final theme = context.theme;
  final overlay = Overlay.of(context, rootOverlay: true);

  // Precache aset sebelum toImage (logo + cover + avatar).
  try {
    await Future.wait([
      precacheImage(
        const AssetImage(TujumanShareGrid.footerLogoAsset),
        context,
      ),
      precacheImage(
        const AssetImage(TujumanShareGrid.coverAsset),
        context,
      ),
    ]);
  } catch (_) {}
  if (!context.mounted) {
    throw StateError('Kartu share Tujuman tidak siap digambar');
  }
  final avatar = avatarUrl?.trim();
  if (avatar != null && avatar.isNotEmpty) {
    try {
      await precacheImage(NetworkImage(avatar), context);
    } catch (_) {}
  }
  if (!context.mounted) {
    throw StateError('Kartu share Tujuman tidak siap digambar');
  }

  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 0,
      top: 0,
      child: Opacity(
        // Hampir tak terlihat tapi tetap di-paint (Offstage tidak paint).
        opacity: 0.02,
        child: IgnorePointer(
          child: FTheme(
            data: theme,
            child: Material(
              type: MaterialType.transparency,
              child: RepaintBoundary(
                key: boundaryKey,
                child: TujumanShareGrid(
                  letterCount: letterCount,
                  guesses: guesses,
                  displayName: displayName,
                  copy: copy,
                  avatarUrl: avatarUrl,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  overlay.insert(entry);
  try {
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    await WidgetsBinding.instance.endOfFrame;
    return await captureShareCardPngBytes(boundaryKey);
  } finally {
    entry.remove();
  }
}
