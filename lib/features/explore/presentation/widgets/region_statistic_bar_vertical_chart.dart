import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';
import 'region_statistic_chart_chrome.dart';

/// Bar vertikal grouped: sumbu X = kategori, batang tegak per seri.
class RegionStatisticBarVerticalChart extends StatefulWidget {
  const RegionStatisticBarVerticalChart({super.key, required this.model});

  final StatisticChartModel model;

  @override
  State<RegionStatisticBarVerticalChart> createState() =>
      _RegionStatisticBarVerticalChartState();
}

class _RegionStatisticBarVerticalChartState
    extends State<RegionStatisticBarVerticalChart> {
  late int _selectedIndex;

  StatisticChartModel get _model => widget.model;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _defaultIndex(_categories(_model));
  }

  @override
  void didUpdateWidget(covariant RegionStatisticBarVerticalChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      final cats = _categories(widget.model);
      if (_selectedIndex >= cats.length) {
        _selectedIndex = _defaultIndex(cats);
      }
    }
  }

  static List<StatisticXValue> _categories(StatisticChartModel model) {
    final seen = <String>{};
    final out = <StatisticXValue>[];
    final sorted = [...model.points]..sort((a, b) => a.x.compareTo(b.x));
    for (final p in sorted) {
      if (seen.add(p.x.dedupeKey)) out.add(p.x);
    }
    return out;
  }

  static int _defaultIndex(List<StatisticXValue> cats) =>
      cats.isEmpty ? 0 : cats.length - 1;

  int? _valueAt(String seriesKey, StatisticXValue x) {
    for (final p in _model.points) {
      if (p.seriesKey != seriesKey) continue;
      if (p.x.dedupeKey == x.dedupeKey) return p.y;
    }
    return null;
  }

  String _seriesDisplayLabel(String key) {
    if (key.isNotEmpty) return key;
    return _model.seriesLabel ?? '-';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    if (_model.points.isEmpty) return const SizedBox.shrink();

    final categories = _categories(_model);
    if (categories.isEmpty) return const SizedBox.shrink();

    final selected = categories[_selectedIndex.clamp(0, categories.length - 1)];

    var maxY = 0.0;
    for (final p in _model.points) {
      if (p.y > maxY) maxY = p.y.toDouble();
    }
    if (maxY <= 0) maxY = 1;
    final chartMaxY = maxY * 1.12;

    final multiSeries = _model.seriesKeys.length > 1 ||
        (_model.seriesKeys.length == 1 && _model.seriesKeys.first.isNotEmpty);

    final seriesCount = _model.seriesKeys.length.clamp(1, 4);
    final rodWidth = switch (seriesCount) {
      1 => 18.0,
      2 => 12.0,
      3 => 9.0,
      _ => 7.0,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _model.title,
          style: theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (_model.yUnit != null) ...[
          const Gap(2),
          Text(
            '${_model.yLabel} (${_model.yUnit})',
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
        if (multiSeries) ...[
          const Gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (var i = 0; i < _model.seriesKeys.length; i++)
                RegionStatisticSeriesLegendChip(
                  color: kRegionStatisticSeriesColors[
                      i % kRegionStatisticSeriesColors.length],
                  label: _seriesDisplayLabel(_model.seriesKeys[i]),
                ),
            ],
          ),
        ],
        const Gap(10),
        RegionStatisticTapValuePanel(
          axisTitle: l10n.regionStatisticSelectedAxis(
            _model.xLabel,
            selected.axisLabel,
          ),
          hint: l10n.regionStatisticTapHint(_model.xLabel),
          rows: [
            for (var i = 0; i < _model.seriesKeys.length; i++)
              (
                color: kRegionStatisticSeriesColors[
                    i % kRegionStatisticSeriesColors.length],
                label: _seriesDisplayLabel(_model.seriesKeys[i]),
                value: _valueAt(_model.seriesKeys[i], selected),
                unit: _model.yUnit,
              ),
          ],
        ),
        const Gap(12),
        // Banyak kategori X: viewport lebar parent + scroll horizontal.
        LayoutBuilder(
          builder: (context, constraints) {
            final needScroll =
                categories.length > kRegionStatisticHScrollAfter;
            final rodsWidth =
                rodWidth * seriesCount + 3.0 * math.max(0, seriesCount - 1);
            final groupPitch =
                math.max(kRegionStatisticHScrollPitch, rodsWidth + 14);
            final chartWidth = needScroll
                ? math.max(
                    constraints.maxWidth,
                    kRegionStatisticLeftTitlesReserved +
                        categories.length * groupPitch,
                  )
                : constraints.maxWidth;

            final chart = SizedBox(
              width: chartWidth,
              height: _kChartHeight,
              child: BarChart(
                BarChartData(
                  minY: 0,
                  maxY: chartMaxY,
                  alignment: BarChartAlignment.spaceAround,
                  groupsSpace: 14,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: chartMaxY / 4,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: theme.colors.border.withValues(alpha: 0.55),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(color: theme.colors.border),
                      left: BorderSide(color: theme.colors.border),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: false, reservedSize: 0),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: kRegionStatisticLeftTitlesReserved,
                        interval: chartMaxY / 4,
                        getTitlesWidget: (value, meta) {
                          if (value < 0) return const SizedBox.shrink();
                          if ((value - meta.max).abs() < chartMaxY * 0.04) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Text(
                              value <= 0 ? '0' : formatCompactId(value),
                              style: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final i = value.round();
                          if (i < 0 || i >= categories.length) {
                            return const SizedBox.shrink();
                          }
                          // Tanpa scroll: tipiskan label agar tidak bentrok.
                          if (!needScroll &&
                              categories.length > 8 &&
                              i != _selectedIndex &&
                              i % 2 != 0) {
                            return const SizedBox.shrink();
                          }
                          final selectedLabel = i == _selectedIndex;
                          return SideTitleWidget(
                            meta: meta,
                            space: 6,
                            child: SizedBox(
                              width: needScroll ? groupPitch - 8 : null,
                              child: Text(
                                categories[i].axisLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.typography.body.xs.copyWith(
                                  fontSize: 10,
                                  fontWeight: selectedLabel
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                  color: selectedLabel
                                      ? theme.colors.foreground
                                      : theme.colors.mutedForeground,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var gi = 0; gi < categories.length; gi++)
                      BarChartGroupData(
                        x: gi,
                        barsSpace: 3,
                        barRods: [
                          for (var si = 0;
                              si < _model.seriesKeys.length;
                              si++)
                            BarChartRodData(
                              toY: (_valueAt(
                                        _model.seriesKeys[si],
                                        categories[gi],
                                      ) ??
                                      0)
                                  .toDouble(),
                              width: rodWidth,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(3),
                              ),
                              color: () {
                                final base = kRegionStatisticSeriesColors[
                                    si %
                                        kRegionStatisticSeriesColors.length];
                                if (gi == _selectedIndex) return base;
                                return base.withValues(alpha: 0.45);
                              }(),
                            ),
                        ],
                      ),
                  ],
                  barTouchData: BarTouchData(
                    enabled: true,
                    handleBuiltInTouches: false,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                          null,
                    ),
                    touchCallback: (event, response) {
                      // Tap saja - pan biar H-scroll yang pegang.
                      if (event is! FlTapUpEvent) return;
                      final idx = response?.spot?.touchedBarGroupIndex;
                      if (idx == null) return;
                      if (idx < 0 || idx >= categories.length) return;
                      if (idx == _selectedIndex) return;
                      setState(() => _selectedIndex = idx);
                    },
                  ),
                ),
                duration: Duration.zero,
              ),
            );

            return RegionStatisticHScrollViewport(
              height: _kChartHeight,
              contentWidth: chartWidth,
              semanticsLabel: l10n.regionStatisticChartHScrollSemantics,
              child: chart,
            );
          },
        ),
      ],
    );
  }
}

const _kChartHeight = 240.0;
