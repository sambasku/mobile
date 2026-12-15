import 'dart:typed_data';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../share/presentation/share_card_renderer.dart';
import '../../domain/tujuman_models.dart';
import 'tujuman_tile_row.dart';

/// Grid tebakan yang sudah dievaluasi untuk screenshot Linimasa.
///
/// Hanya baris tebakan (huruf + warna indikator); tanpa baris kosong sisa nyawa.
class TujumanShareGrid extends StatelessWidget {
  const TujumanShareGrid({
    super.key,
    required this.letterCount,
    required this.guesses,
    this.tileSize = 44,
    this.spacing = 6,
  });

  final int letterCount;
  final List<TujumanGuess> guesses;
  final double tileSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final gap = letterCount >= 7 ? 4.0 : spacing;
    return ColoredBox(
      color: theme.colors.background,
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                tileSize: tileSize,
                spacing: gap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Render [TujumanShareGrid] offstage → PNG (pola sama kartu share).
Future<Uint8List> captureTujumanShareGridPng({
  required BuildContext context,
  required int letterCount,
  required List<TujumanGuess> guesses,
}) async {
  final boundaryKey = GlobalKey();
  final theme = context.theme;
  final overlay = Overlay.of(context, rootOverlay: true);
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: -10000,
      top: 0,
      child: FTheme(
        data: theme,
        child: Material(
          type: MaterialType.transparency,
          child: RepaintBoundary(
            key: boundaryKey,
            child: TujumanShareGrid(
              letterCount: letterCount,
              guesses: guesses,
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
    return await captureShareCardPngBytes(boundaryKey);
  } finally {
    entry.remove();
  }
}
