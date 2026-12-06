import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../config/markdown_editor_strings.dart';

/// Stepper baris/kolom padat (satu baris) untuk editor tabel Markdown.
class MarkdownTableSizeControls extends StatelessWidget {
  const MarkdownTableSizeControls({
    super.key,
    required this.rowCount,
    required this.colCount,
    required this.onAddRow,
    required this.onRemoveRow,
    required this.onAddColumn,
    required this.onRemoveColumn,
    this.minRows = 2,
    this.minCols = 1,
    this.strings = const SambaskuMarkdownStrings(),
  });

  final int rowCount;
  final int colCount;
  final VoidCallback onAddRow;
  final VoidCallback onRemoveRow;
  final VoidCallback onAddColumn;
  final VoidCallback onRemoveColumn;
  final int minRows;
  final int minCols;
  final SambaskuMarkdownStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Row(
      children: [
        _CompactStepper(
          icon: FLucideIcons.rows3,
          label: strings.editorTableRows,
          value: rowCount,
          decreaseLabel: strings.editorTableRemoveRow,
          increaseLabel: strings.editorTableAddRow,
          onDecrease: rowCount > minRows ? onRemoveRow : null,
          onIncrease: onAddRow,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '·',
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
        _CompactStepper(
          icon: FLucideIcons.columns3,
          label: strings.editorTableColumns,
          value: colCount,
          decreaseLabel: strings.editorTableRemoveCol,
          increaseLabel: strings.editorTableAddCol,
          onDecrease: colCount > minCols ? onRemoveColumn : null,
          onIncrease: onAddColumn,
        ),
        const Spacer(),
        Text(
          strings.tableSize(rowCount, colCount),
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _CompactStepper extends StatelessWidget {
  const _CompactStepper({
    required this.icon,
    required this.label,
    required this.value,
    required this.decreaseLabel,
    required this.increaseLabel,
    required this.onDecrease,
    required this.onIncrease,
  });

  final IconData icon;
  final String label;
  final int value;
  final String decreaseLabel;
  final String increaseLabel;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: theme.colors.mutedForeground,
          semanticLabel: label,
        ),
        FButton.icon(
          variant: .ghost,
          onPress: onDecrease,
          child: Icon(
            FLucideIcons.minus,
            size: 14,
            semanticLabel: decreaseLabel,
          ),
        ),
        Text(
          '$value',
          style: theme.typography.body.xs.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        FButton.icon(
          variant: .ghost,
          onPress: onIncrease,
          child: Icon(
            FLucideIcons.plus,
            size: 14,
            semanticLabel: increaseLabel,
          ),
        ),
      ],
    );
  }
}
