import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart'
    show Material, MaterialType, TextEditingController, showModalBottomSheet;

import '../config/markdown_editor_strings.dart';
import 'markdown_table_grid.dart';
import 'markdown_table_size_controls.dart';

/// Buka sheet editor tabel visual generik. Return grid atau null jika batal.
Future<List<List<String>>?> showMarkdownTableSheet(
  BuildContext context, {
  List<List<String>>? initialRows,
  SambaskuMarkdownStrings strings = const SambaskuMarkdownStrings(),
}) {
  return showModalBottomSheet<List<List<String>>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return MarkdownTableSheet(
        initialRows: initialRows ??
            [
              [strings.editorTableCol1, strings.editorTableCol2],
              ['', ''],
            ],
        strings: strings,
      );
    },
  );
}

/// Sheet editor tabel Markdown (publik agar bisa dipakai di luar editor page).
class MarkdownTableSheet extends StatefulWidget {
  const MarkdownTableSheet({
    super.key,
    required this.initialRows,
    this.strings = const SambaskuMarkdownStrings(),
  });

  final List<List<String>> initialRows;
  final SambaskuMarkdownStrings strings;

  @override
  State<MarkdownTableSheet> createState() => _MarkdownTableSheetState();
}

class _MarkdownTableSheetState extends State<MarkdownTableSheet> {
  late List<List<TextEditingController>> _cells;

  @override
  void initState() {
    super.initState();
    _cells = [
      for (final row in widget.initialRows)
        [for (final cell in row) TextEditingController(text: cell)],
    ];
  }

  @override
  void dispose() {
    for (final row in _cells) {
      for (final c in row) {
        c.dispose();
      }
    }
    super.dispose();
  }

  int get _cols => _cells.isEmpty ? 0 : _cells.first.length;

  void _addRow() {
    setState(() {
      _cells.add([
        for (var i = 0; i < _cols; i++) TextEditingController(),
      ]);
    });
  }

  void _addColumn() {
    setState(() {
      for (final row in _cells) {
        row.add(TextEditingController());
      }
    });
  }

  void _removeLastRow() {
    if (_cells.length <= 2) return;
    setState(() {
      final removed = _cells.removeLast();
      for (final c in removed) {
        c.dispose();
      }
    });
  }

  void _removeLastColumn() {
    if (_cols <= 1) return;
    setState(() {
      for (final row in _cells) {
        row.removeLast().dispose();
      }
    });
  }

  void _apply() {
    final rows = [
      for (final row in _cells) [for (final c in row) c.text],
    ];
    Navigator.of(context).pop(rows);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = context.theme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final maxH = MediaQuery.sizeOf(context).height * 0.28;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, 6, 12, 6 + bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.editorTable,
                  style: theme.typography.body.xs.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(4),
                MarkdownTableSizeControls(
                  rowCount: _cells.length,
                  colCount: _cols,
                  onAddRow: _addRow,
                  onRemoveRow: _removeLastRow,
                  onAddColumn: _addColumn,
                  onRemoveColumn: _removeLastColumn,
                  strings: s,
                ),
                const Gap(4),
                MarkdownTableGrid.editable(
                  controllers: _cells,
                  cellWidth: 72,
                  maxHeight: maxH,
                  strings: s,
                ),
                const Gap(6),
                FButton(
                  onPress: _apply,
                  child: Text(s.editorTableApply),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
