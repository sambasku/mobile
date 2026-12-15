import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Kartu petunjuk arti/padanan di layar main Petakate.
class PetakateClueCard extends StatelessWidget {
  const PetakateClueCard({
    super.key,
    required this.label,
    required this.clue,
    required this.sheetTitle,
    required this.onOpen,
  });

  final String label;
  final String clue;
  final String sheetTitle;
  final VoidCallback onOpen;

  Future<void> _openSheet(BuildContext context) async {
    onOpen();
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = sheetContext.theme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  sheetTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  clue,
                  style: theme.typography.body.md,
                ),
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
    return FTileGroup(
      children: [
        FTile(
          semanticsLabel: l10n.petakateClueOpenSemantics,
          style: FItemStyleDelta.delta(
            contentStyle: FItemContentStyleDelta.delta(
              subtitleMaxLines: () => 2,
            ),
          ),
          title: Text(label),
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