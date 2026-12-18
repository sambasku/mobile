import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../domain/statistic_ast.dart';

/// Tabel kolom bebas (Open Data daftar hotel, dll.).
class RegionStatisticListTable extends StatelessWidget {
  const RegionStatisticListTable({super.key, required this.model});

  final StatisticListTableModel model;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final headerStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colors.mutedForeground,
    );
    final cellStyle = theme.typography.body.xs;
    final border = BorderSide(color: theme.colors.border);
    const noColWidth = 44.0;
    const textColMin = 120.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          model.title,
          style: theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Gap(10),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = model.columns;
            final flexCols = cols.where((c) => c.field != 'no').length;
            final tableWidth = constraints.maxWidth;
            final noW = cols.any((c) => c.field == 'no') ? noColWidth : 0.0;
            final restW = tableWidth - noW;
            final colW =
                flexCols > 0 ? (restW / flexCols).clamp(textColMin, restW) : restW;

            return DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: theme.colors.border),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: noW + colW * flexCols,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: theme.colors.secondary,
                            border: Border(bottom: border),
                          ),
                          child: Row(
                            children: [
                              for (final col in cols)
                                _headerCell(
                                  col,
                                  col.field == 'no' ? noW : colW,
                                  headerStyle,
                                ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < model.rows.length; i++)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: i.isEven
                                  ? theme.colors.background
                                  : theme.colors.secondary,
                              border: i == model.rows.length - 1
                                  ? null
                                  : Border(bottom: border),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final col in cols)
                                  _bodyCell(
                                    model.rows[i][col.field] ?? '',
                                    col,
                                    col.field == 'no' ? noW : colW,
                                    cellStyle,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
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
        child: Text(col.label, style: style),
      ),
    );
  }

  Widget _bodyCell(
    String raw,
    StatisticListColumn col,
    double width,
    TextStyle style,
  ) {
    final text = col.type == StatisticFieldType.intType
        ? (int.tryParse(raw) != null ? formatRibuan(int.parse(raw)) : raw)
        : raw;
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          text,
          maxLines: col.field == 'no' ? 1 : 4,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            fontWeight: col.field == 'no' ? FontWeight.w600 : null,
          ),
        ),
      ),
    );
  }
}