import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../domain/petakate_models.dart';

/// Maksimum tebakan / baris grid (Wordle-style).
const kPetakateMaxGuesses = 6;

enum PetakateRowKind { empty, draft, evaluated }

Color _tileColor(FThemeData theme, PetakateTileState state) => switch (state) {
      PetakateTileState.correct => const Color(0xFF6AAA64),
      PetakateTileState.present => const Color(0xFFC9B458),
      PetakateTileState.absent => theme.colors.muted,
    };

class PetakateTileRow extends StatelessWidget {
  const PetakateTileRow({
    super.key,
    required this.kind,
    required this.letterCount,
    this.letters = '',
    this.tiles = const [],
    this.shake = false,
    this.tileSize = 40,
    this.spacing = 6,
  });

  final PetakateRowKind kind;
  final int letterCount;
  final String letters;
  final List<PetakateTileState> tiles;
  final bool shake;
  final double tileSize;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final chars = letters.toUpperCase().padRight(letterCount);
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letterCount; i++) ...[
          if (i > 0) Gap(spacing),
          _Tile(
            size: tileSize,
            kind: kind,
            letter: () {
              final ch = i < letters.length ? chars[i] : '';
              return ch.trim().isEmpty ? null : ch;
            }(),
            state: i < tiles.length ? tiles[i] : null,
            theme: theme,
            activeSlot: kind == PetakateRowKind.draft && i == letters.length,
          ),
        ],
      ],
    );
    if (!shake) return content;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      builder: (context, t, child) {
        final dx = (t < 0.25)
            ? -8 * (t / 0.25)
            : (t < 0.5)
                ? 8 * ((t - 0.25) / 0.25)
                : (t < 0.75)
                    ? -4 * ((t - 0.5) / 0.25)
                    : 0.0;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: content,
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
  final PetakateRowKind kind;
  final FThemeData theme;
  final String? letter;
  final PetakateTileState? state;
  final bool activeSlot;

  @override
  Widget build(BuildContext context) {
    final evaluated = kind == PetakateRowKind.evaluated && state != null;
    final Color bg;
    final Color borderColor;
    final double borderWidth;
    final Color? letterColor;

    if (evaluated) {
      bg = _tileColor(theme, state!);
      borderColor = bg;
      borderWidth = 0;
      letterColor = Colors.white;
    } else if (kind == PetakateRowKind.draft) {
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

    return Container(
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
  }
}

class PetakateLivesRow extends StatelessWidget {
  const PetakateLivesRow({
    super.key,
    required this.remaining,
    required this.total,
  });

  final int remaining;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const Gap(6),
          Icon(
            FLucideIcons.heart,
            size: 18,
            color: i < remaining
                ? theme.colors.destructive
                : theme.colors.mutedForeground.withValues(alpha: 0.35),
          ),
        ],
      ],
    );
  }
}
