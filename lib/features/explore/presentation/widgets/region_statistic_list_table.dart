import 'dart:async';
import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';
import 'region_statistic_table_row_sheet.dart';

enum _ListTableDisplay { table, list }

@visibleForTesting
bool listTableRowMatchesQuery(
  Map<String, String> row,
  String query,
) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return true;
  for (final value in row.values) {
    if (value.toLowerCase().contains(needle)) return true;
  }
  return false;
}

StatisticListColumn? _primaryListColumn(List<StatisticListColumn> columns) {
  for (final col in columns) {
    if (col.field == 'keterangan') return col;
  }
  for (final col in columns) {
    if (col.field != 'no') return col;
  }
  return columns.isEmpty ? null : columns.first;
}

double _measureLabelWidth(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    maxLines: 1,
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

double _maxCellTextWidth({
  required StatisticListColumn col,
  required List<Map<String, String>> rows,
  required TextStyle cellStyle,
}) {
  if (col.type == StatisticFieldType.image) return 48.0;
  if (col.type == StatisticFieldType.url) return 56.0;
  var contentW = 0.0;
  for (final row in rows) {
    final text = formatStatisticListCellText(col, row[col.field] ?? '');
    final w = _measureLabelWidth(text, cellStyle);
    if (w > contentW) contentW = w;
  }
  return contentW;
}

/// Lebar kolom: header satu baris + sampel isi, padding horizontal sel.
List<double> computeStatisticTableColumnWidths({
  required List<StatisticListColumn> columns,
  required List<Map<String, String>> rows,
  required TextStyle headerStyle,
  required TextStyle cellStyle,
}) {
  const cellHorizontalPad = 20.0;
  const textMin = 120.0;
  const textMax = 220.0;

  final widths = <double>[];
  for (final col in columns) {
    final headerW = _measureLabelWidth(col.label, headerStyle);
    final bodyW = _maxCellTextWidth(col: col, rows: rows, cellStyle: cellStyle);
    final intrinsic = math.max(headerW, bodyW) + cellHorizontalPad;

    final width = switch (col.field) {
      'no' => intrinsic.clamp(40.0, 56.0),
      _ when col.type == StatisticFieldType.image => 68.0,
      _ when col.type == StatisticFieldType.url => 120.0,
      _ when col.type == StatisticFieldType.year =>
        intrinsic.clamp(56.0, 88.0),
      _ when col.type == StatisticFieldType.intType =>
        intrinsic.clamp(48.0, 96.0),
      _ => intrinsic.clamp(textMin, textMax),
    };
    widths.add(width);
  }
  return widths;
}

List<String> buildStatisticRowSearchHaystacks(List<Map<String, String>> rows) {
  return rows
      .map((row) => row.values.map((v) => v.toLowerCase()).join(' '))
      .toList(growable: false);
}

List<int> filterStatisticRowIndices(List<String> haystacks, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) {
    return List<int>.generate(haystacks.length, (i) => i, growable: false);
  }
  final out = <int>[];
  for (var i = 0; i < haystacks.length; i++) {
    if (haystacks[i].contains(needle)) out.add(i);
  }
  return out;
}

String? _rowSubtitlePreview({
  required List<StatisticListColumn> columns,
  required Map<String, String> row,
  required StatisticListColumn? titleCol,
}) {
  final parts = <String>[];
  for (final col in columns) {
    if (col.field == 'no' ||
        col.field == titleCol?.field ||
        col.type == StatisticFieldType.image ||
        col.type == StatisticFieldType.url) {
      continue;
    }
    final text = formatStatisticListCellText(col, row[col.field] ?? '').trim();
    if (text.isEmpty) continue;
    parts.add(text);
    if (parts.length >= 2) break;
  }
  if (parts.isEmpty) return null;
  return parts.join(' · ');
}

/// Tabel daftar statistik `output_kind` table: grid + mode daftar sederhana.
class RegionStatisticListTable extends StatefulWidget {
  const RegionStatisticListTable({
    super.key,
    required this.model,
    required this.statisticSlug,
  });

  final StatisticListTableModel model;
  final String statisticSlug;

  @override
  State<RegionStatisticListTable> createState() =>
      _RegionStatisticListTableState();
}

class _RegionStatisticListTableState extends State<RegionStatisticListTable> {
  static const _debounce = Duration(milliseconds: 280);

  Timer? _debounceTimer;
  var _q = '';
  String? _loggedSearchFor;
  _ListTableDisplay _display = _ListTableDisplay.table;

  List<String> _searchHaystacks = const [];
  List<double> _tableColWidths = const [];
  List<int> _visibleIndices = const [];
  StatisticListTableModel? _indexedModel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_indexedModel != widget.model) {
      _rebuildIndexes();
    }
  }

  @override
  void didUpdateWidget(covariant RegionStatisticListTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      _rebuildIndexes();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _rebuildIndexes() {
    _indexedModel = widget.model;
    _searchHaystacks = buildStatisticRowSearchHaystacks(widget.model.rows);
    final theme = FTheme.of(context);
    final headerStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w700,
    );
    final cellStyle = theme.typography.body.xs;
    _tableColWidths = computeStatisticTableColumnWidths(
      columns: widget.model.columns,
      rows: widget.model.rows,
      headerStyle: headerStyle,
      cellStyle: cellStyle,
    );
    _visibleIndices = filterStatisticRowIndices(_searchHaystacks, _q);
  }

  void _onQueryChanged(String raw) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () {
      if (!mounted) return;
      final next = raw.trim();
      if (next == _q) return;
      final indices = filterStatisticRowIndices(_searchHaystacks, next);
      setState(() {
        _q = next;
        _visibleIndices = indices;
      });
      if (next.isEmpty || _loggedSearchFor == next) return;
      _loggedSearchFor = next;
      unawaited(
        AnalyticsService.instance.logExploreStatistikTableSearch(
          slug: widget.statisticSlug,
          resultCount: indices.length,
          queryLength: next.length,
        ),
      );
    });
  }

  void _selectDisplay(_ListTableDisplay next) {
    if (_display == next) return;
    setState(() => _display = next);
    unawaited(
      AnalyticsService.instance.logExploreStatistikTableLayout(
        slug: widget.statisticSlug,
        layout: next == _ListTableDisplay.table ? 'table' : 'list',
      ),
    );
  }

  void _openRow(Map<String, String> row) {
    unawaited(
      AnalyticsService.instance.logExploreStatistikTableRowOpen(
        slug: widget.statisticSlug,
      ),
    );
    unawaited(
      showStatisticTableRowSheet(
        context,
        columns: widget.model.columns,
        row: row,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final allRows = widget.model.rows;
    final visibleCount = _visibleIndices.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.model.title,
          style: theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Gap(8),
        FTextField(
          control: FTextFieldControl.managed(
            onChange: (v) => _onQueryChanged(v.text),
          ),
          hint: l10n.regionStatisticTableSearchHint,
          clearable: (value) => value.text.isNotEmpty,
          prefixBuilder: (context, style, variants) =>
              FTextField.prefixIconBuilder(
                context,
                style,
                variants,
                const Icon(FLucideIcons.search),
              ),
        ),
        const Gap(8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            _layoutChip(
              theme: theme,
              label: l10n.exploreStatistikTableLayoutTable,
              selected: _display == _ListTableDisplay.table,
              onTap: () => _selectDisplay(_ListTableDisplay.table),
            ),
            _layoutChip(
              theme: theme,
              label: l10n.exploreStatistikTableLayoutCards,
              selected: _display == _ListTableDisplay.list,
              onTap: () => _selectDisplay(_ListTableDisplay.list),
            ),
          ],
        ),
        Gap(_display == _ListTableDisplay.list ? 4 : 8),
        if (visibleCount == 0 && _q.isNotEmpty)
          Text(
            l10n.regionStatisticTableSearchEmpty,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          )
        else if (_display == _ListTableDisplay.table)
          RepaintBoundary(
            child: _BorderedDataTable(
              columns: widget.model.columns,
              allRows: allRows,
              visibleIndices: _visibleIndices,
              colWidths: _tableColWidths,
              onRowTap: _openRow,
            ),
          )
        else
          RepaintBoundary(
            child: _SimpleListRows(
              columns: widget.model.columns,
              allRows: allRows,
              visibleIndices: _visibleIndices,
              onRowTap: _openRow,
            ),
          ),
      ],
    );
  }

  Widget _layoutChip({
    required FThemeData theme,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: FBadge(
        variant: selected ? FBadgeVariant.primary : FBadgeVariant.secondary,
        child: Text(label),
      ),
    );
  }
}

class _BorderedDataTable extends StatefulWidget {
  const _BorderedDataTable({
    required this.columns,
    required this.allRows,
    required this.visibleIndices,
    required this.colWidths,
    required this.onRowTap,
  });

  final List<StatisticListColumn> columns;
  final List<Map<String, String>> allRows;
  final List<int> visibleIndices;
  final List<double> colWidths;
  final void Function(Map<String, String> row) onRowTap;

  @override
  State<_BorderedDataTable> createState() => _BorderedDataTableState();
}

class _BorderedDataTableState extends State<_BorderedDataTable> {
  final ScrollController _horizontalScroll = ScrollController();
  var _showLeftFade = false;
  var _showRightFade = false;

  @override
  void initState() {
    super.initState();
    _horizontalScroll.addListener(_syncFade);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncFade();
    });
  }

  @override
  void dispose() {
    _horizontalScroll.removeListener(_syncFade);
    _horizontalScroll.dispose();
    super.dispose();
  }

  void _syncFade() {
    if (!_horizontalScroll.hasClients) return;
    final pos = _horizontalScroll.position;
    final canScroll = pos.maxScrollExtent > 4;
    final nextRight = canScroll && pos.pixels < pos.maxScrollExtent - 4;
    final nextLeft = canScroll && pos.pixels > 4;
    if (nextRight == _showRightFade && nextLeft == _showLeftFade) return;
    setState(() {
      _showRightFade = nextRight;
      _showLeftFade = nextLeft;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final headerStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colors.mutedForeground,
    );
    final cellStyle = theme.typography.body.xs;
    final border = BorderSide(color: theme.colors.border);
    final tableWidth = widget.colWidths.fold<double>(0, (a, b) => a + b);
    final bg = theme.colors.background;

    return LayoutBuilder(
      builder: (context, constraints) {
        final overflows = tableWidth > constraints.maxWidth + 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (overflows) ...[
              Row(
                children: [
                  Icon(
                    FLucideIcons.moveHorizontal,
                    size: 14,
                    color: theme.colors.mutedForeground,
                  ),
                  const Gap(4),
                  Expanded(
                    child: Text(
                      l10n.regionStatisticTableScrollHint,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(6),
            ],
            Stack(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colors.border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SingleChildScrollView(
                      controller: _horizontalScroll,
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: tableWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: theme.colors.secondary,
                                border: Border(bottom: border),
                              ),
                              child: Row(
                                children: [
                                  for (var i = 0; i < widget.columns.length; i++)
                                    _headerCell(
                                      widget.columns[i],
                                      widget.colWidths[i],
                                      headerStyle,
                                    ),
                                ],
                              ),
                            ),
                            for (var index = 0;
                                index < widget.visibleIndices.length;
                                index++)
                              DecoratedBox(
                                key: ValueKey(widget.visibleIndices[index]),
                                decoration: BoxDecoration(
                                  color: index.isEven
                                      ? theme.colors.background
                                      : theme.colors.secondary,
                                  border: index == widget.visibleIndices.length - 1
                                      ? null
                                      : Border(bottom: border),
                                ),
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: InkWell(
                                    onTap: () => widget.onRowTap(
                                      widget.allRows[widget.visibleIndices[index]],
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        for (var i = 0;
                                            i < widget.columns.length;
                                            i++)
                                          _bodyCell(
                                            widget.allRows[widget
                                                        .visibleIndices[index]]
                                                    [widget.columns[i].field] ??
                                                '',
                                            widget.columns[i],
                                            widget.colWidths[i],
                                            cellStyle,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (overflows && _showLeftFade)
                  Positioned(
                    top: 0,
                    left: 0,
                    bottom: 0,
                    width: 28,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.horizontal(
                            left: Radius.circular(10),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                            colors: [
                              bg.withValues(alpha: 0),
                              bg.withValues(alpha: 0.92),
                            ],
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              FLucideIcons.chevronLeft,
                              size: 16,
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (overflows && _showRightFade)
                  Positioned(
                    top: 0,
                    right: 0,
                    bottom: 0,
                    width: 28,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(10),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              bg.withValues(alpha: 0),
                              bg.withValues(alpha: 0.92),
                            ],
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Icon(
                              FLucideIcons.chevronRight,
                              size: 16,
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _headerCell(
    StatisticListColumn col,
    double width,
    TextStyle style,
  ) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          col.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    );
  }

  Widget _bodyCell(
    String raw,
    StatisticListColumn col,
    double width,
    TextStyle style,
  ) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: buildStatisticListTableCell(
          col: col,
          raw: raw,
          textStyle: style,
        ),
      ),
    );
  }
}

class _SimpleListRows extends StatelessWidget {
  const _SimpleListRows({
    required this.columns,
    required this.allRows,
    required this.visibleIndices,
    required this.onRowTap,
  });

  final List<StatisticListColumn> columns;
  final List<Map<String, String>> allRows;
  final List<int> visibleIndices;
  final void Function(Map<String, String> row) onRowTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final primary = _primaryListColumn(columns);
    final noCol = columns.where((c) => c.field == 'no').firstOrNull;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < visibleIndices.length; index++) ...[
          if (index > 0) const Gap(2),
          _ListRowTile(
            theme: theme,
            row: allRows[visibleIndices[index]],
            primary: primary,
            noCol: noCol,
            columns: columns,
            compactTop: index == 0,
            onTap: () => onRowTap(allRows[visibleIndices[index]]),
          ),
        ],
      ],
    );
  }
}

class _ListRowTile extends StatelessWidget {
  const _ListRowTile({
    required this.theme,
    required this.row,
    required this.primary,
    required this.noCol,
    required this.columns,
    required this.compactTop,
    required this.onTap,
  });

  final FThemeData theme;
  final Map<String, String> row;
  final StatisticListColumn? primary;
  final StatisticListColumn? noCol;
  final List<StatisticListColumn> columns;
  final bool compactTop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = _itemTitle(row: row, primary: primary, noCol: noCol);
    final preview = _rowSubtitlePreview(
      columns: columns,
      row: row,
      titleCol: primary,
    );
    final noColumn = noCol;
    final noText = noColumn == null
        ? null
        : formatStatisticListCellText(noColumn, row[noColumn.field] ?? '');

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(0, compactTop ? 0 : 6, 0, 6),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (noText != null && noText.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.topCenter,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.secondary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: theme.colors.border),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          noText,
                          style: theme.typography.body.xs.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Gap(10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (preview != null) ...[
                        const Gap(2),
                        Text(
                          preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Gap(4),
                Align(
                  alignment: Alignment.center,
                  child: Icon(
                    FLucideIcons.chevronRight,
                    size: 16,
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _itemTitle({
    required Map<String, String> row,
    required StatisticListColumn? primary,
    required StatisticListColumn? noCol,
  }) {
    final titleCol = primary;
    final title = titleCol == null
        ? ''
        : formatStatisticListCellText(titleCol, row[titleCol.field] ?? '');
    if (title.isNotEmpty) return title;
    final no = noCol == null
        ? ''
        : formatStatisticListCellText(noCol, row[noCol.field] ?? '');
    return no.isNotEmpty ? no : '-';
  }
}