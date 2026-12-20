import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/tujuman_models.dart';
import '../utils/tujuman_clue_labels.dart';

/// Kartu petunjuk arti/padanan di layar main Tujuman.
class TujumanClueCard extends StatelessWidget {
  const TujumanClueCard({
    super.key,
    required this.clueKind,
    required this.clue,
    required this.moreClues,
    required this.onOpen,
  });

  final String clueKind;
  final String clue;
  final List<TujumanExtraClue> moreClues;
  final VoidCallback onOpen;

  Future<void> _openSheet(BuildContext context) async {
    onOpen();
    final l10n = AppLocalizations.of(context);
    final kindLabel = tujumanClueKindLabel(l10n, clueKind);
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = sheetContext.theme;
        final heading = theme.typography.body.md.copyWith(
          fontWeight: FontWeight.w600,
        );
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(kindLabel, style: theme.typography.body.lg.copyWith(
                      fontWeight: FontWeight.w600,
                    )),
                const SizedBox(height: 8),
                Text(clue, style: theme.typography.body.md),
                if (moreClues.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(l10n.tujumanClueMoreTitle, style: heading),
                  const SizedBox(height: 6),
                  FTileGroup(
                    children: [
                      for (final extra in moreClues)
                        FTile(
                          title: Text(
                            tujumanClueKindLabel(l10n, extra.kind),
                          ),
                          subtitle: Text(extra.text),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kindLabel = tujumanClueKindLabel(l10n, clueKind);
    return FTileGroup(
      children: [
        FTile(
          semanticsLabel: l10n.tujumanClueOpenSemantics,
          style: FItemStyleDelta.delta(
            contentStyle: FItemContentStyleDelta.delta(
              subtitleMaxLines: () => 2,
            ),
          ),
          title: Text(kindLabel),
          subtitle: Text(
            clue,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          suffix: Icon(
            FLucideIcons.chevronRight,
            size: 16,
            color: context.theme.colors.mutedForeground,
          ),
          onPress: () => _openSheet(context),
        ),
      ],
    );
  }
}