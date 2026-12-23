import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../domain/tujuman_models.dart';
import '../tujuman_motion.dart';

/// Maksimum tebakan / baris grid (Wordle-style).
const kTujumanMaxGuesses = 6;

enum TujumanRowKind { empty, draft, evaluated }

Color _tileColor(FThemeData theme, TujumanTileState state) => switch (state) {
  TujumanTileState.correct => const Color(0xFF6AAA64),
  TujumanTileState.present => const Color(0xFFC9B458),
  // Jangan pakai colors.muted: di light itu #F4F4F5 + huruf putih = hilang.
  // Pakai abu Wordle supaya kontras putih tetap aman di kedua tema.
  TujumanTileState.absent =>
    theme.colors.brightness == Brightness.dark
        ? const Color(0xFF3A3A3C)
        : const Color(0xFF787C7E),
};

class TujumanTileRow extends StatelessWidget {
  const TujumanTileRow({
    super.key,
    required this.kind,
    required this.letterCount,
    this.letters = '',
    this.tiles = const [],
    this.reveal = false,
    this.shakeToken = 0,
    this.tileSize = 40,
    this.spacing = 6,
  });

  final TujumanRowKind kind;
  final int letterCount;
  final String letters;
  final List<TujumanTileState> tiles;

  /// Buka ubin satu per satu; baris yang benar semua lanjut melompat.
  final bool reveal;
  final int shakeToken;
  final double tileSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (reveal && animate) {
      final won =
          tiles.length == letterCount &&
          tiles.every((t) => t == TujumanTileState.correct);
      final total =
          tujumanRevealDuration(letterCount) +
          (won ? tujumanBounceDuration(letterCount) : Duration.zero);
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: total.inMilliseconds.toDouble()),
        duration: total,
        builder: (context, ms, _) => _buildRow(context, elapsedMs: ms),
      );
    }
    final content = _buildRow(context);
    if (shakeToken == 0 || !animate) return content;
    return TweenAnimationBuilder<double>(
      key: ValueKey(shakeToken),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      builder: (context, t, child) => Transform.translate(
        offset: Offset(math.sin(t * math.pi * 6) * 8 * (1 - t), 0),
        child: child,
      ),
      child: content,
    );
  }

  /// Progres 0-1 satu ubin dari waktu berjalan barisnya.
  static double _progress(
    double elapsedMs,
    int index,
    Duration start,
    Duration stagger,
    Duration length,
  ) {
    final begin = (start + stagger * index).inMilliseconds;
    return ((elapsedMs - begin) / length.inMilliseconds).clamp(0.0, 1.0);
  }

  Widget _animateTile(int i, double? elapsedMs, Widget Function(bool) tile) {
    if (elapsedMs == null) return tile(true);
    final flip = _progress(
      elapsedMs,
      i,
      Duration.zero,
      kTujumanFlipStagger,
      kTujumanFlipDuration,
    );
    final bounce = _progress(
      elapsedMs,
      i,
      tujumanRevealDuration(letterCount),
      kTujumanBounceStagger,
      kTujumanBounceDuration,
    );
    return Transform.translate(
      offset: Offset(0, -math.sin(bounce * math.pi) * tileSize * 0.3),
      child: Transform.scale(
        scaleY: math.max(math.cos(flip * math.pi).abs(), 0.02),
        child: tile(flip >= 0.5),
      ),
    );
  }

  Widget _buildRow(BuildContext context, {double? elapsedMs}) {
    final theme = context.theme;
    final chars = letters.toUpperCase().padRight(letterCount);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letterCount; i++) ...[
          if (i > 0) Gap(spacing),
          _animateTile(
            i,
            elapsedMs,
            (revealed) => _Tile(
              size: tileSize,
              kind: revealed ? kind : TujumanRowKind.draft,
              letter: () {
                final ch = i < letters.length ? chars[i] : '';
                return ch.trim().isEmpty ? null : ch;
              }(),
              state: i < tiles.length ? tiles[i] : null,
              theme: theme,
              activeSlot: kind == TujumanRowKind.draft && i == letters.length,
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.size,
    required this.kind,
    required this.theme,
    this.letter,
    this.state,
    this.activeSlot = false,
  });

  final double size;
  final TujumanRowKind kind;
  final FThemeData theme;
  final String? letter;
  final TujumanTileState? state;
  final bool activeSlot;

  @override
  Widget build(BuildContext context) {
    final evaluated = kind == TujumanRowKind.evaluated && state != null;
    final Color bg;
    final Color borderColor;
    final double borderWidth;
    final Color? letterColor;

    if (evaluated) {
      bg = _tileColor(theme, state!);
      borderColor = bg;
      borderWidth = 0;
      letterColor = Colors.white;
    } else if (kind == TujumanRowKind.draft) {
      bg = theme.colors.background;
      borderColor = activeSlot || letter != null
          ? theme.colors.foreground
          : theme.colors.border;
      borderWidth = activeSlot ? 2.5 : 2;
      letterColor = theme.colors.foreground;
    } else {
      bg = theme.colors.background;
      borderColor = theme.colors.border;
      borderWidth = 2;
      letterColor = null;
    }

    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: letter == null
          ? null
          : Text(
              letter!,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: size * 0.45,
                color: letterColor,
                height: 1,
              ),
            ),
    );
    if (kind != TujumanRowKind.draft ||
        letter == null ||
        MediaQuery.disableAnimationsOf(context)) {
      return tile;
    }
    // Huruf baru "mengetuk" ubinnya.
    return TweenAnimationBuilder<double>(
      key: ValueKey(letter),
      tween: Tween(begin: 1.14, end: 1),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: tile,
    );
  }
}
