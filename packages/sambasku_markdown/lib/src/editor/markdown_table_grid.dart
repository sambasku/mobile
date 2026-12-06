import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show
        InputDecoration,
        OutlineInputBorder,
        TextEditingController,
        TextField;

import '../config/markdown_editor_strings.dart';

/// Grid sel tabel Markdown generik (edit atau preview).
class MarkdownTableGrid extends StatelessWidget {
  const MarkdownTableGrid.editable({
    super.key,
    required this.controllers,
    this.cellWidth = 72,
    this.maxHeight,
    this.headerHints = true,
    this.minColumnWidth = 48,
    this.maxColumnWidth = 220,
    this.strings = const SambaskuMarkdownStrings(),
  })  : rows = null,
        readOnly = false;

  const MarkdownTableGrid.preview({
    super.key,
    required this.rows,
    this.cellWidth = 56,
    this.maxHeight = 56,
    this.headerHints = false,
    this.minColumnWidth = 48,
    this.maxColumnWidth = 220,
    this.strings = const SambaskuMarkdownStrings(),
  })  : controllers = null,
        readOnly = true;

  final List<List<TextEditingController>>? controllers;
  final List<List<String>>? rows;
  final double cellWidth;
  final double? maxHeight;
  final bool headerHints;
  final bool readOnly;
  final double minColumnWidth;
  final double maxColumnWidth;
  final SambaskuMarkdownStrings strings;

  int get _rowCount =>
      readOnly ? (rows?.length ?? 0) : (controllers?.length ?? 0);

  int get _colCount {
    if (readOnly) {
      final tableRows = rows;
      if (tableRows == null || tableRows.isEmpty) return 0;
      return tableRows.first.length;
    }
    final tableControllers = controllers;
    if (tableControllers == null || tableControllers.isEmpty) return 0;
    return tableControllers.first.length;
  }

  @override
  Widget build(BuildContext context) {
    if (_rowCount == 0 || _colCount == 0) {
      return const SizedBox.shrink();
    }
    if (readOnly) {
      return _PreviewGrid(rows: rows!, cellWidth: cellWidth);
    }
    return _EditableResizableGrid(
      controllers: controllers!,
      defaultWidth: cellWidth,
      minColumnWidth: minColumnWidth,
      maxColumnWidth: maxColumnWidth,
      headerHints: headerHints,
      maxHeight: maxHeight,
      strings: strings,
    );
  }
}

class _EditableResizableGrid extends StatefulWidget {
  const _EditableResizableGrid({
    required this.controllers,
    required this.defaultWidth,
    required this.minColumnWidth,
    required this.maxColumnWidth,
    required this.headerHints,
    required this.strings,
    this.maxHeight,
  });

  final List<List<TextEditingController>> controllers;
  final double defaultWidth;
  final double minColumnWidth;
  final double maxColumnWidth;
  final bool headerHints;
  final double? maxHeight;
  final SambaskuMarkdownStrings strings;

  @override
  State<_EditableResizableGrid> createState() => _EditableResizableGridState();
}

class _EditableResizableGridState extends State<_EditableResizableGrid> {
  late List<double> _widths;
  final _hScroll = ScrollController();
  final _vScroll = ScrollController();
  var _canScrollLeft = false;
  var _canScrollRight = false;
  var _canScrollDown = false;

  int get _rowCount => widget.controllers.length;
  int get _colCount =>
      widget.controllers.isEmpty ? 0 : widget.controllers.first.length;

  @override
  void initState() {
    super.initState();
    _widths = List<double>.filled(_colCount, widget.defaultWidth);
    _hScroll.addListener(_syncEdges);
    _vScroll.addListener(_syncEdges);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncEdges());
  }

  @override
  void didUpdateWidget(covariant _EditableResizableGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    final cols = _colCount;
    if (_widths.length != cols) {
      if (_widths.length < cols) {
        _widths = [
          ..._widths,
          for (var i = _widths.length; i < cols; i++) widget.defaultWidth,
        ];
      } else {
        _widths = _widths.sublist(0, cols);
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncEdges());
  }

  @override
  void dispose() {
    _hScroll.removeListener(_syncEdges);
    _vScroll.removeListener(_syncEdges);
    _hScroll.dispose();
    _vScroll.dispose();
    super.dispose();
  }

  void _syncEdges() {
    final h = _hScroll.hasClients ? _hScroll.position : null;
    final v = _vScroll.hasClients ? _vScroll.position : null;
    final left = h != null && h.pixels > 0.5;
    final right = h != null &&
        h.maxScrollExtent > 0.5 &&
        h.pixels < h.maxScrollExtent - 0.5;
    final down = v != null &&
        v.maxScrollExtent > 0.5 &&
        v.pixels < v.maxScrollExtent - 0.5;
    if (left == _canScrollLeft &&
        right == _canScrollRight &&
        down == _canScrollDown) {
      return;
    }
    setState(() {
      _canScrollLeft = left;
      _canScrollRight = right;
      _canScrollDown = down;
    });
  }

  void _resizeColumn(int index, double delta) {
    setState(() {
      _widths[index] = (_widths[index] + delta)
          .clamp(widget.minColumnWidth, widget.maxColumnWidth);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncEdges());
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final theme = context.theme;

    Widget grid = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        controller: _hScroll,
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          controller: _vScroll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var r = 0; r < _rowCount; r++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      for (var c = 0; c < _colCount; c++)
                        _ResizableCell(
                          width: _widths[c],
                          onDrag: (dx) => _resizeColumn(c, dx),
                          child: TextField(
                            controller: widget.controllers[r][c],
                            style: theme.typography.body.xs,
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 6,
                              ),
                              hintText: widget.headerHints && r == 0
                                  ? (c == 0
                                      ? s.editorTableCol1
                                      : s.editorTableCol2)
                                  : null,
                              hintStyle: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.maxHeight != null) {
      grid = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxHeight!),
        child: grid,
      );
    }

    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (_) {
            _syncEdges();
            return false;
          },
          child: grid,
        ),
        if (_canScrollLeft)
          const Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: _EdgeFade(axis: Axis.horizontal, start: true),
          ),
        if (_canScrollRight)
          const Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: _EdgeFade(axis: Axis.horizontal, start: false),
          ),
        if (_canScrollDown)
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _EdgeFade(axis: Axis.vertical, start: false),
          ),
        if (_canScrollRight || _canScrollDown)
          Positioned(
            right: 4,
            bottom: 4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.background.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: theme.colors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  child: Icon(
                    _canScrollRight && _canScrollDown
                        ? FLucideIcons.move
                        : (_canScrollRight
                            ? FLucideIcons.moveHorizontal
                            : FLucideIcons.moveVertical),
                    size: 12,
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.axis, required this.start});

  final Axis axis;
  final bool start;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final bg = theme.colors.background;
    final colors = start
        ? [bg, bg.withValues(alpha: 0)]
        : [bg.withValues(alpha: 0), bg];
    final isH = axis == Axis.horizontal;
    return IgnorePointer(
      child: SizedBox(
        width: isH ? 16 : null,
        height: isH ? null : 14,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isH ? Alignment.centerLeft : Alignment.topCenter,
              end: isH ? Alignment.centerRight : Alignment.bottomCenter,
              colors: colors,
            ),
          ),
        ),
      ),
    );
  }
}

class _ResizableCell extends StatelessWidget {
  const _ResizableCell({
    required this.width,
    required this.child,
    required this.onDrag,
  });

  final double width;
  final Widget child;
  final ValueChanged<double> onDrag;

  static const _handleWidth = 8.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return SizedBox(
      width: width,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: child,
          ),
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: _handleWidth,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (details) {
                onDrag(details.delta.dx);
              },
              child: Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.border,
                    borderRadius: BorderRadius.circular(1),
                  ),
                  child: const SizedBox(width: 2, height: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewGrid extends StatelessWidget {
  const _PreviewGrid({
    required this.rows,
    required this.cellWidth,
  });

  final List<List<String>> rows;
  final double cellWidth;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var r = 0; r < rows.length; r++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  for (var c = 0; c < rows[r].length; c++)
                    Padding(
                      padding: const EdgeInsets.only(right: 2),
                      child: SizedBox(
                        width: cellWidth,
                        child: _PreviewCell(
                          text: rows[r][c],
                          isHeader: r == 0,
                          theme: theme,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewCell extends StatelessWidget {
  const _PreviewCell({
    required this.text,
    required this.isHeader,
    required this.theme,
  });

  final String text;
  final bool isHeader;
  final FThemeData theme;

  @override
  Widget build(BuildContext context) {
    final empty = text.trim().isEmpty;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(4),
        color: isHeader ? theme.colors.secondary : theme.colors.background,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          empty ? '·' : text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.typography.body.xs.copyWith(
            fontWeight: isHeader ? FontWeight.w700 : FontWeight.w400,
            color: empty
                ? theme.colors.mutedForeground
                : theme.colors.foreground,
          ),
        ),
      ),
    );
  }
}
