import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../domain/petakate_models.dart';

Color _tileColor(FThemeData theme, PetakateTileState state) => switch (state) {
      PetakateTileState.correct => const Color(0xFF6AAA64),
      PetakateTileState.present => const Color(0xFFC9B458),
      PetakateTileState.absent => theme.colors.muted,
    };

class PetakateTileRow extends StatelessWidget {
  const PetakateTileRow({
    super.key,
    required this.guess,
    required this.tiles,
    required this.letterCount,
    this.empty = false,
    this.shake = false,
  });

  final String? guess;
  final List<PetakateTileState> tiles;
  final int letterCount;
  final bool empty;
  final bool shake;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final letters = (guess ?? '').padRight(letterCount).split('');
    final content = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(letterCount, (i) {
        final filled = !empty && i < (guess?.length ?? 0);
        final tile = empty || i >= tiles.length ? null : tiles[i];
        return Padding(
          padding: const EdgeInsets.all(3),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: empty
                  ? theme.colors.muted.withValues(alpha: 0.35)
                  : _tileColor(theme, tile ?? PetakateTileState.absent),
              borderRadius: BorderRadius.circular(6),
              border: empty
                  ? Border.all(color: theme.colors.border)
                  : null,
            ),
            child: filled
                ? Text(
                    letters[i].trim().isEmpty ? '' : letters[i].toUpperCase(),
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                      color: empty
                          ? theme.colors.mutedForeground
                          : Colors.white,
                    ),
                  )
                : null,
          ),
        );
      }),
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