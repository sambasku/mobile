import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';
import 'region_statistic_chart_chrome.dart';

/// Line chart statistik wilayah. Tap titik → container nilai per seri.
class RegionStatisticLineChart extends StatefulWidget {
  const RegionStatisticLineChart({super.key, required this.model});

  final StatisticChartModel model;

  @override
  State<RegionStatisticLineChart> createState() =>
      _RegionStatisticLineChartState();
}

class _RegionStatisticLineChartState extends State<RegionStatisticLineChart> {
  /// Plot-X terpilih (tahun / int / index kategori).
  late double _selectedPlotX;

  StatisticChartModel get _model => widget.model;

  @override
  void initState() {
    super.initState();
    _selectedPlotX = _defaultPlotX(_model);
  }

  @override
  void didUpdateWidget(covariant RegionStatisticLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      final xs = _plotXs(widget.model);
      if (!xs.contains(_selectedPlotX)) {
        _selectedPlotX = _defaultPlotX(widget.model);
      }
    }
  }

  static List<double> _plotXs(StatisticChartModel model) {
    final axis = _XAxisLayout.from(model);
    if (axis == null) return const [];
    final xs = <double>{
      for (final p in model.points) axis.plotX(p.x),
    }.toList()..sort();
    return xs;
  }

  static double _defaultPlotX(StatisticChartModel model) {
    final xs = _plotXs(model);
    return xs.isEmpty ? 0 : xs.last;
  }

  /// Margin plot-X supaya radius dot ujung tidak menempel / kepotong tepi.
  static double _edgeXPad(double minX, double maxX) {
    final range = maxX - minX;
    if (range <= 0) return 0.4;
    return (range * 0.05).clamp(0.25, 0.6);
  }

  void _selectPlotX(double raw) {
    final xs = _plotXs(_model);
    if (xs.isEmpty) return;
    // Snap ke X terdekat yang punya data.
    var best = xs.first;
    var bestDist = (raw - best).abs();
    for (final x in xs) {
      final d = (raw - x).abs();
      if (d < bestDist) {
        best = x;
        bestDist = d;
      }
    }
    if (best == _selectedPlotX) return;
    setState(() => _selectedPlotX = best);
  }

  int? _valueAt(String seriesKey, double plotX, _XAxisLayout axis) {
    for (final p in _model.points) {
      if (p.seriesKey != seriesKey) continue;
      if ((axis.plotX(p.x) - plotX).abs() < 0.001) return p.y;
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

    final axis = _XAxisLayout.from(_model);
    if (axis == null) return const SizedBox.shrink();

    var maxY = 0.0;
    for (final p in _model.points) {
      if (p.y > maxY) maxY = p.y.toDouble();
    }
    if (maxY <= 0) maxY = 1;
    // Headroom kecil - garis dekat skala max tetap kebaca tanpa "melayang".
    final chartMaxY = maxY * 1.12;

    final selectedLabel = axis.labelAt(_selectedPlotX) ??
        _selectedPlotX.round().toString();
    final multiSeries = _model.seriesKeys.length > 1 ||
        (_model.seriesKeys.length == 1 && _model.seriesKeys.first.isNotEmpty);

    final bars = <LineChartBarData>[];
    for (var i = 0; i < _model.seriesKeys.length; i++) {
      final key = _model.seriesKeys[i];
      final color =
          kRegionStatisticSeriesColors[i % kRegionStatisticSeriesColors.length];
      final seriesPoints =
          _model.points.where((p) => p.seriesKey == key).toList()
            ..sort((a, b) => a.x.compareTo(b.x));
      for (final segment in axis.segments(seriesPoints)) {
        bars.add(
          LineChartBarData(
            spots: [
              for (final p in segment)
                FlSpot(axis.plotX(p.x), p.y.toDouble()),
            ],
            // Lurus = lebih "data"; curve sering bentrok antar seri dekat.
            isCurved: false,
            color: color,
            barWidth: 2.4,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) {
                final selected = (spot.x - _selectedPlotX).abs() < 0.001;
                return FlDotCirclePainter(
                  radius: selected ? 4.5 : 3,
                  color: color,
                  strokeWidth: selected ? 2 : 1.2,
                  strokeColor: theme.colors.background,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: 0.08),
            ),
          ),
        );
      }
    }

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
            selectedLabel,
          ),
          hint: l10n.regionStatisticTapHint(_model.xLabel),
          rows: [
            for (var i = 0; i < _model.seriesKeys.length; i++)
              (
                color: kRegionStatisticSeriesColors[
                    i % kRegionStatisticSeriesColors.length],
                label: _seriesDisplayLabel(_model.seriesKeys[i]),
                value: _valueAt(
                  _model.seriesKeys[i],
                  _selectedPlotX,
                  axis,
                ),
                unit: _model.yUnit,
              ),
          ],
        ),
        const Gap(10),
        LayoutBuilder(
          builder: (context, constraints) {
            final xs = _plotXs(_model);
            final needScroll = xs.length > kRegionStatisticHScrollAfter;
            final chartWidth = needScroll
                ? math.max(
                    constraints.maxWidth,
                    kRegionStatisticLeftTitlesReserved +
                        xs.length * kRegionStatisticHScrollPitch,
                  )
                : constraints.maxWidth;

            final chart = SizedBox(
              width: chartWidth,
              height: _kLineChartHeight,
              child: LineChart(
                LineChartData(
                  // Pad X biar dot index awal/akhir (radius ~4.5 + stroke) tidak
                  // kena clip di tepi plot.
                  minX: axis.minX - _edgeXPad(axis.minX, axis.maxX),
                  maxX: axis.maxX + _edgeXPad(axis.minX, axis.maxX),
                  minY: 0,
                  maxY: chartMaxY,
                  // Jangan clip kiri/kanan - FlClipData.all() potong setengah
                  // dot ujung.
                  clipData: const FlClipData.vertical(),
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
                  extraLinesData: ExtraLinesData(
                    verticalLines: [
                      VerticalLine(
                        x: _selectedPlotX,
                        color: theme.colors.primary.withValues(alpha: 0.28),
                        strokeWidth: 1.2,
                        dashArray: const [4, 4],
                      ),
                    ],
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
                        interval: 1,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final label = axis.labelAt(value);
                          if (label == null) return const SizedBox.shrink();
                          // H-scroll: tampilkan semua label (pitch cukup).
                          if (!needScroll && !axis.shouldShowLabel(value)) {
                            return const SizedBox.shrink();
                          }
                          final selected =
                              (value - _selectedPlotX).abs() < 0.001;
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              label,
                              style: theme.typography.body.xs.copyWith(
                                color: selected
                                    ? theme.colors.foreground
                                    : theme.colors.mutedForeground,
                                fontSize: 10,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    enabled: true,
                    handleBuiltInTouches: false,
                    touchSpotThreshold: 36,
                    getTouchedSpotIndicator: (barData, spotIndexes) => [
                      for (final _ in spotIndexes)
                        TouchedSpotIndicatorData(
                          const FlLine(color: Color(0x00000000)),
                          FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, bar, index) =>
                                FlDotCirclePainter(
                                  radius: 4.5,
                                  color: bar.color ?? theme.colors.primary,
                                  strokeWidth: 2,
                                  strokeColor: theme.colors.background,
                                ),
                          ),
                        ),
                    ],
                    touchCallback: (event, response) {
                      // Tap saja - pan biar H-scroll yang pegang.
                      if (event is! FlTapUpEvent) return;
                      final spot = response?.lineBarSpots?.firstOrNull;
                      if (spot == null) return;
                      _selectPlotX(spot.x);
                    },
                    touchTooltipData: const LineTouchTooltipData(
                      getTooltipItems: _emptyTooltipItems,
                    ),
                  ),
                  lineBarsData: bars,
                ),
                duration: Duration.zero,
              ),
            );

            return RegionStatisticHScrollViewport(
              height: _kLineChartHeight,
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

const _kLineChartHeight = 228.0;

List<LineTooltipItem?> _emptyTooltipItems(List<LineBarSpot> _) =>
    const <LineTooltipItem?>[];

/// Layout sumbu X generik: numerik (year/int) atau kategori (string → index).
class _XAxisLayout {
  _XAxisLayout._({
    required this.minX,
    required this.maxX,
    required this.plotX,
    required this.labelAt,
    required this.shouldShowLabel,
    required this.segments,
  });

  final double minX;
  final double maxX;
  final double Function(StatisticXValue x) plotX;
  final String? Function(double plot) labelAt;
  final bool Function(double plot) shouldShowLabel;
  final List<List<StatisticChartPoint>> Function(
    List<StatisticChartPoint> sorted,
  )
  segments;

  static _XAxisLayout? from(StatisticChartModel model) {
    switch (model.xType) {
      case StatisticFieldType.year:
      case StatisticFieldType.intType:
        return _numeric(model);
      case StatisticFieldType.string:
        return _categorical(model);
      case StatisticFieldType.image:
      case StatisticFieldType.url:
        return null;
    }
  }

  static _XAxisLayout _numeric(StatisticChartModel model) {
    final xs = <double>{};
    for (final p in model.points) {
      final n = p.x.plotNumber;
      if (n != null) xs.add(n);
    }
    final sorted = xs.toList()..sort();
    if (sorted.isEmpty) {
      return _XAxisLayout._(
        minX: 0,
        maxX: 1,
        plotX: (_) => 0,
        labelAt: (_) => null,
        shouldShowLabel: (_) => false,
        segments: (_) => const [],
      );
    }
    return _XAxisLayout._(
      minX: sorted.first,
      maxX: sorted.last,
      plotX: (x) => x.plotNumber ?? 0,
      // Exact match ke data-X saja. Pad tepi (+/_edgeXPad) bikin fl_chart
      // minta title di nilai pecahan; round() lama → label tahun ujung dobel
      // dan bertindih.
      labelAt: (plot) {
        for (final e in sorted) {
          if ((e - plot).abs() < 0.001) return '${e.round()}';
        }
        return null;
      },
      shouldShowLabel: (plot) {
        final idx = sorted.indexWhere((e) => (e - plot).abs() < 0.001);
        if (idx < 0) return false;
        if (sorted.length > 6 &&
            idx != 0 &&
            idx != sorted.length - 1 &&
            idx.isOdd) {
          return false;
        }
        return true;
      },
      segments: (seriesPoints) {
        if (seriesPoints.isEmpty) return const [];
        final out = <List<StatisticChartPoint>>[];
        var current = <StatisticChartPoint>[seriesPoints.first];
        for (var i = 1; i < seriesPoints.length; i++) {
          final prev = seriesPoints[i - 1].x.plotNumber;
          final next = seriesPoints[i].x.plotNumber;
          if (prev != null && next != null && next == prev + 1) {
            current.add(seriesPoints[i]);
          } else {
            out.add(current);
            current = [seriesPoints[i]];
          }
        }
        out.add(current);
        return out;
      },
    );
  }

  static _XAxisLayout _categorical(StatisticChartModel model) {
    final labels = <String>[];
    for (final p in model.points) {
      final label = p.x.axisLabel;
      if (!labels.contains(label)) labels.add(label);
    }
    if (labels.isEmpty) {
      return _XAxisLayout._(
        minX: 0,
        maxX: 1,
        plotX: (_) => 0,
        labelAt: (_) => null,
        shouldShowLabel: (_) => false,
        segments: (_) => const [],
      );
    }
    final indexOf = {for (var i = 0; i < labels.length; i++) labels[i]: i};
    return _XAxisLayout._(
      minX: 0,
      maxX: (labels.length - 1).toDouble(),
      plotX: (x) => (indexOf[x.axisLabel] ?? 0).toDouble(),
      labelAt: (plot) {
        final i = plot.round();
        // Tolak tick pad (nilai pecahan) biar label index 0 / terakhir tidak dobel.
        if ((plot - i).abs() > 0.001) return null;
        if (i < 0 || i >= labels.length) return null;
        return labels[i];
      },
      shouldShowLabel: (plot) {
        final i = plot.round();
        if ((plot - i).abs() > 0.001) return false;
        if (i < 0 || i >= labels.length) return false;
        if (labels.length > 6 && i != 0 && i != labels.length - 1 && i.isOdd) {
          return false;
        }
        return true;
      },
      segments: (seriesPoints) => seriesPoints.isEmpty
          ? const []
          : [List<StatisticChartPoint>.from(seriesPoints)],
    );
  }
}
