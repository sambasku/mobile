import 'package:fl_chart/fl_chart.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';
import 'region_statistic_chart_chrome.dart';

/// Pie statistik: 1 tahun = 1 pie; potongan = slice (Laki-laki / Perempuan, dll).
class RegionStatisticPieChart extends StatefulWidget {
  const RegionStatisticPieChart({super.key, required this.model});

  final StatisticChartModel model;

  @override
  State<RegionStatisticPieChart> createState() =>
      _RegionStatisticPieChartState();
}

class _RegionStatisticPieChartState extends State<RegionStatisticPieChart> {
  late StatisticXValue _selectedYear;
  String? _selectedSlice;

  StatisticChartModel get _model => widget.model;

  @override
  void initState() {
    super.initState();
    _selectedYear = _defaultYear(_model);
    _selectedSlice = _defaultSlice(_model, _selectedYear);
  }

  @override
  void didUpdateWidget(covariant RegionStatisticPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      final years = _years(widget.model);
      if (!years.any((y) => y.dedupeKey == _selectedYear.dedupeKey)) {
        _selectedYear = _defaultYear(widget.model);
      }
      final slices = _slicesForYear(widget.model, _selectedYear);
      if (_selectedSlice == null || !slices.contains(_selectedSlice)) {
        _selectedSlice = _defaultSlice(widget.model, _selectedYear);
      }
    }
  }

  static List<StatisticXValue> _years(StatisticChartModel model) {
    final seen = <String>{};
    final out = <StatisticXValue>[];
    final sorted = [...model.points]..sort((a, b) => a.x.compareTo(b.x));
    for (final p in sorted) {
      if (seen.add(p.x.dedupeKey)) out.add(p.x);
    }
    return out;
  }

  static StatisticXValue _defaultYear(StatisticChartModel model) {
    final years = _years(model);
    return years.isEmpty ? const StatisticXString('_') : years.last;
  }

  static List<String> _slicesForYear(
    StatisticChartModel model,
    StatisticXValue year,
  ) {
    final out = <String>[];
    for (final key in model.seriesKeys) {
      for (final p in model.points) {
        if (p.x.dedupeKey == year.dedupeKey && p.seriesKey == key) {
          out.add(key);
          break;
        }
      }
    }
    return out;
  }

  static String? _defaultSlice(
    StatisticChartModel model,
    StatisticXValue year,
  ) {
    final slices = _slicesForYear(model, year);
    return slices.isEmpty ? null : slices.first;
  }

  int? _valueAt(String slice, StatisticXValue year) {
    for (final p in _model.points) {
      if (p.seriesKey != slice) continue;
      if (p.x.dedupeKey == year.dedupeKey) return p.y;
    }
    return null;
  }

  int _totalForYear(StatisticXValue year) {
    var sum = 0;
    for (final p in _model.points) {
      if (p.x.dedupeKey == year.dedupeKey) sum += p.y;
    }
    return sum;
  }

  void _selectYear(StatisticXValue year) {
    if (year.dedupeKey == _selectedYear.dedupeKey) return;
    setState(() {
      _selectedYear = year;
      _selectedSlice = _defaultSlice(_model, year);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    if (_model.points.isEmpty) return const SizedBox.shrink();

    final years = _years(_model);
    final slices = _slicesForYear(_model, _selectedYear);
    if (slices.isEmpty) return const SizedBox.shrink();

    final total = _totalForYear(_selectedYear);
    final multiYear = years.length > 1;
    final showYearFacet = years.length > 1 ||
        (years.length == 1 && years.first.dedupeKey != 's:_');

    final sections = <PieChartSectionData>[];
    for (var i = 0; i < slices.length; i++) {
      final key = slices[i];
      final value = _valueAt(key, _selectedYear) ?? 0;
      if (value <= 0) continue;
      final color =
          kRegionStatisticSeriesColors[i % kRegionStatisticSeriesColors.length];
      final selected = key == _selectedSlice;
      final pct = total > 0 ? (value / total * 100) : 0.0;
      sections.add(
        PieChartSectionData(
          color: color,
          value: value.toDouble(),
          title: selected ? '${pct.round()}%' : '',
          radius: selected ? 58 : 50,
          titleStyle: theme.typography.body.xs.copyWith(
            color: theme.colors.background,
            fontWeight: FontWeight.w700,
            fontSize: 11,
          ),
          borderSide: selected
              ? BorderSide(color: theme.colors.background, width: 2)
              : BorderSide.none,
        ),
      );
    }

    if (sections.isEmpty) return const SizedBox.shrink();

    final selectedValue = _selectedSlice == null
        ? null
        : _valueAt(_selectedSlice!, _selectedYear);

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
        if (showYearFacet) ...[
          const Gap(8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final y in years)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _selectYear(y),
                  child: FBadge(
                    variant: y.dedupeKey == _selectedYear.dedupeKey
                        ? FBadgeVariant.primary
                        : FBadgeVariant.secondary,
                    child: Text(y.axisLabel),
                  ),
                ),
            ],
          ),
        ],
        const Gap(8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (var i = 0; i < slices.length; i++)
              RegionStatisticSeriesLegendChip(
                color: kRegionStatisticSeriesColors[
                    i % kRegionStatisticSeriesColors.length],
                label: slices[i],
              ),
          ],
        ),
        const Gap(10),
        RegionStatisticTapValuePanel(
          axisTitle: l10n.regionStatisticSelectedAxis(
            _model.seriesLabel ?? _model.xLabel,
            _selectedSlice ?? '-',
          ),
          hint: multiYear
              ? l10n.regionStatisticPieYearHint(_model.xLabel)
              : l10n.regionStatisticTapHint(
                  _model.seriesLabel ?? _model.xLabel,
                ),
          rows: [
            (
              color: kRegionStatisticSeriesColors[
                  slices.indexOf(_selectedSlice ?? slices.first) %
                      kRegionStatisticSeriesColors.length],
              label: _selectedSlice ?? '-',
              value: selectedValue,
              unit: _model.yUnit,
            ),
            if (total > 0)
              (
                color: theme.colors.mutedForeground,
                label: l10n.regionStatisticPieTotal,
                value: total,
                unit: _model.yUnit,
              ),
          ],
        ),
        const Gap(10),
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 36,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  if (!event.isInterestedForInteractions) return;
                  final idx = response?.touchedSection?.touchedSectionIndex;
                  if (idx == null || idx < 0 || idx >= slices.length) return;
                  // sections hanya value>0 - map balik ke slice ber-nilai.
                  final positive = <String>[
                    for (final s in slices)
                      if ((_valueAt(s, _selectedYear) ?? 0) > 0) s,
                  ];
                  if (idx >= positive.length) return;
                  setState(() => _selectedSlice = positive[idx]);
                },
              ),
              sections: sections,
            ),
          ),
        ),
      ],
    );
  }
}
