import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';
import 'region_statistic_chart_chrome.dart';

/// Tampilan tabel untuk model cartesian (baris = X, kolom = seri).
class RegionStatisticTableChart extends StatelessWidget {
  const RegionStatisticTableChart({super.key, required this.model});

  final StatisticChartModel model;

  static const double _minAxisCol = 88;
  static const double _minSeriesCol = 104;

  static List<StatisticXValue> _categories(StatisticChartModel model) {
    final seen = <String>{};
    final out = <StatisticXValue>[];
    final sorted = [...model.points]..sort((a, b) => a.x.compareTo(b.x));
    for (final p in sorted) {
      if (seen.add(p.x.dedupeKey)) out.add(p.x);
    }
    return out;
  }

  int? _valueAt(String seriesKey, StatisticXValue x) {
    for (final p in model.points) {
      if (p.seriesKey != seriesKey) continue;
      if (p.x.dedupeKey == x.dedupeKey) return p.y;
    }
    return null;
  }

  String _seriesLabel(String key) {
    if (key.isNotEmpty) return key;
    return model.seriesLabel ?? model.yLabel;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    if (model.points.isEmpty) return const SizedBox.shrink();

    final categories = _categories(model);
    if (categories.isEmpty) return const SizedBox.shrink();

    final series = model.seriesKeys.isEmpty ? [''] : model.seriesKeys;
    final headerStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colors.mutedForeground,
    );
    final cellStyle = theme.typography.body.xs;
    final border = BorderSide(color: theme.colors.border);
    final evenRow = theme.colors.background;
    final oddRow = theme.colors.secondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          model.title,
          style: theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (model.yUnit != null) ...[
          const Gap(2),
          Text(
            '${model.yLabel} (${model.yUnit})',
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (series.length > 1 ||
            (series.length == 1 && series.first.isNotEmpty)) ...[
          const Gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (var i = 0; i < series.length; i++)
                RegionStatisticSeriesLegendChip(
                  color: kRegionStatisticSeriesColors[
                      i % kRegionStatisticSeriesColors.length],
                  label: _seriesLabel(series[i]),
                ),
            ],
          ),
        ],
        const Gap(10),
        LayoutBuilder(
          builder: (context, constraints) {
            final minTotal =
                _minAxisCol + (_minSeriesCol * series.length);
            final tableWidth = math.max(constraints.maxWidth, minTotal);
            final axisW = _minAxisCol;
            final seriesW =
                (tableWidth - axisW) / series.length;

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
                    width: tableWidth,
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
                              _Cell(
                                text: l10n.regionStatisticTableAxisColumn(
                                  model.xLabel,
                                ),
                                style: headerStyle,
                                width: axisW,
                              ),
                              for (final key in series)
                                _Cell(
                                  text: _seriesLabel(key),
                                  style: headerStyle,
                                  width: seriesW,
                                  alignEnd: true,
                                ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < categories.length; i++)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: i.isEven ? evenRow : oddRow,
                              border: i == categories.length - 1
                                  ? null
                                  : Border(bottom: border),
                            ),
                            child: Row(
                              children: [
                                _Cell(
                                  text: categories[i].axisLabel,
                                  style: cellStyle.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  width: axisW,
                                ),
                                for (final key in series)
                                  _Cell(
                                    text: () {
                                      final v =
                                          _valueAt(key, categories[i]);
                                      return v == null
                                          ? '-'
                                          : formatRibuan(v);
                                    }(),
                                    style: cellStyle,
                                    width: seriesW,
                                    alignEnd: true,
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
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.text,
    required this.style,
    required this.width,
    this.alignEnd = false,
  });

  final String text;
  final TextStyle style;
  final double width;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: style,
        ),
      ),
    );
  }
}
