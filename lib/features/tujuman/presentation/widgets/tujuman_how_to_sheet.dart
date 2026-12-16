import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/tujuman_models.dart';
import 'tujuman_tile_row.dart';

/// Bottom sheet "Cara bermain" Tujuman: langkah, contoh, dan arti warna.
Future<void> showTujumanHowToSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _TujumanHowToSheet(),
  );
}

class _TujumanHowToSheet extends StatelessWidget {
  const _TujumanHowToSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final heading = theme.typography.body.md.copyWith(
      fontWeight: FontWeight.w600,
    );
    final steps = [
      l10n.tujumanHowToStepClue,
      l10n.tujumanHowToStepTiles,
      l10n.tujumanHowToStepType,
      l10n.tujumanHowToStepLives,
      l10n.tujumanHowToStepDaily,
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tujumanHowToTitle,
              style: theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(12),
            for (var i = 0; i < steps.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}.', style: heading),
                  const Gap(8),
                  Expanded(
                    child: Text(steps[i], style: theme.typography.body.sm),
                  ),
                ],
              ),
              const Gap(6),
            ],
            const Gap(10),
            Text(l10n.tujumanHowToExampleTitle, style: heading),
            const Gap(8),
            const Center(
              child: TujumanTileRow(
                kind: TujumanRowKind.evaluated,
                letterCount: 4,
                letters: 'BUKA',
                tiles: [
                  TujumanTileState.correct,
                  TujumanTileState.present,
                  TujumanTileState.absent,
                  TujumanTileState.present,
                ],
                tileSize: 36,
              ),
            ),
            const Gap(6),
            Text(
              l10n.tujumanHowToExampleCaption,
              textAlign: TextAlign.center,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(16),
            Text(l10n.tujumanHowToColorsTitle, style: heading),
            const Gap(8),
            _LegendRow(
              state: TujumanTileState.correct,
              text: l10n.tujumanHowToColorCorrect,
            ),
            const Gap(8),
            _LegendRow(
              state: TujumanTileState.present,
              text: l10n.tujumanHowToColorPresent,
            ),
            const Gap(8),
            _LegendRow(
              state: TujumanTileState.absent,
              text: l10n.tujumanHowToColorAbsent,
            ),
            const Gap(8),
            Text(
              l10n.tujumanHowToPadNote,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(16),
            FButton(
              onPress: () => Navigator.of(context).pop(),
              child: Text(l10n.tujumanHowToClose),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.state, required this.text});

  final TujumanTileState state;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TujumanTileRow(
          kind: TujumanRowKind.evaluated,
          letterCount: 1,
          letters: 'A',
          tiles: [state],
          tileSize: 32,
        ),
        const Gap(12),
        Expanded(child: Text(text, style: context.theme.typography.body.sm)),
      ],
    );
  }
}
