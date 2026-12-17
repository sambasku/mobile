import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';
import 'region_statistic_chart_chrome.dart';

/// Bar horizontal grouped: kategori `x` + batang per seri (warna = legend).
class RegionStatisticBarChart extends StatefulWidget {
  const RegionStatisticBarChart({super.key, required this.model});

  final StatisticChartModel model;

  @override
  State<RegionStatisticBarChart> createState() =>
      _RegionStatisticBarChartState();
}

class _RegionStatisticBarChartState extends State<RegionStatisticBarChart> {
  late StatisticXValue _selectedX;

  StatisticChartModel get _model => widget.model;

  @override
  void initState() {
    super.initState();
    _selectedX = _defaultX(_model);
  }

  @override
  void didUpdateWidget(covariant RegionStatisticBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.model != widget.model) {
      final cats = _categories(widget.model);
      if (!cats.any((c) => c.dedupeKey == _selectedX.dedupeKey)) {
        _selectedX = _defaultX(widget.model);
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

  static StatisticXValue _defaultX(StatisticChartModel model) {
    final cats = _categories(model);
    return cats.isEmpty ? const StatisticXString('-') : cats.last;
  }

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

    var maxY = 0;
    for (final p in _model.points) {
      if (p.y > maxY) maxY = p.y;
    }
    if (maxY <= 0) maxY = 1;

    final multiSeries = _model.seriesKeys.length > 1 ||
        (_model.seriesKeys.length == 1 && _model.seriesKeys.first.isNotEmpty);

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
            _selectedX.axisLabel,
          ),
          hint: l10n.regionStatisticTapHint(_model.xLabel),
          rows: [
            for (var i = 0; i < _model.seriesKeys.length; i++)
              (
                color: kRegionStatisticSeriesColors[
                    i % kRegionStatisticSeriesColors.length],
                label: _seriesDisplayLabel(_model.seriesKeys[i]),
                value: _valueAt(_model.seriesKeys[i], _selectedX),
                unit: _model.yUnit,
              ),
          ],
        ),
        const Gap(14),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colors.border),
            ),
          ),
          // Banyak kategori: viewport tetap + scroll vertikal di chart
          // (bukan melebar horizontal - batang sudah full width).
          child: categories.length > _kScrollAfterCategories
              ? SizedBox(
                  height: _kScrollViewportHeight,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: _CategoryRows(
                      categories: categories,
                      selectedX: _selectedX,
                      maxY: maxY,
                      seriesKeys: _model.seriesKeys,
                      valueAt: _valueAt,
                      onSelect: (x) => setState(() => _selectedX = x),
                    ),
                  ),
                )
              : _CategoryRows(
                  categories: categories,
                  selectedX: _selectedX,
                  maxY: maxY,
                  seriesKeys: _model.seriesKeys,
                  valueAt: _valueAt,
                  onSelect: (x) => setState(() => _selectedX = x),
                ),
        ),
      ],
    );
  }
}

/// Mulai scroll internal setelah N kategori supaya halaman tidak jangkung.
const _kScrollAfterCategories = 8;

/// Tinggi viewport ~8 baris (label di atas + single-series). Multi-series scroll.
const _kScrollViewportHeight = 420.0;

class _CategoryRows extends StatelessWidget {
  const _CategoryRows({
    required this.categories,
    required this.selectedX,
    required this.maxY,
    required this.seriesKeys,
    required this.valueAt,
    required this.onSelect,
  });

  final List<StatisticXValue> categories;
  final StatisticXValue selectedX;
  final int maxY;
  final List<String> seriesKeys;
  final int? Function(String seriesKey, StatisticXValue x) valueAt;
  final ValueChanged<StatisticXValue> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      children: [
        for (var ci = 0; ci < categories.length; ci++) ...[
          if (ci > 0)
            Divider(
              height: 1,
              thickness: 1,
              color: theme.colors.border.withValues(alpha: 0.7),
            ),
          _CategoryRow(
            label: categories[ci].axisLabel,
            selected: categories[ci].dedupeKey == selectedX.dedupeKey,
            onTap: () => onSelect(categories[ci]),
            maxY: maxY,
            rods: [
              for (var i = 0; i < seriesKeys.length; i++)
                (
                  color: kRegionStatisticSeriesColors[
                      i % kRegionStatisticSeriesColors.length],
                  value: valueAt(seriesKeys[i], categories[ci]),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.maxY,
    required this.rods,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int maxY;
  final List<({Color color, int? value})> rods;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    // Selected = tipografi bold + rod penuh; tidak selected = rod alpha 0.45
    // (sama dengan bar vertikal).
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                label,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? theme.colors.foreground
                      : theme.colors.mutedForeground,
                ),
              ),
              const Gap(6),
              for (var i = 0; i < rods.length; i++) ...[
                if (i > 0) const Gap(5),
                _HorizontalRod(
                  color: selected
                      ? rods[i].color
                      : rods[i].color.withValues(alpha: 0.45),
                  value: rods[i].value,
                  maxY: maxY,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalRod extends StatelessWidget {
  const _HorizontalRod({
    required this.color,
    required this.value,
    required this.maxY,
  });

  final Color color;
  final int? value;
  final int maxY;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final v = value ?? 0;
    // Minimum lebar supaya batang kecil tetap terbaca.
    var fraction = maxY <= 0 ? 0.0 : (v / maxY).clamp(0.0, 1.0);
    if (v > 0 && fraction < 0.04) fraction = 0.04;

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: theme.colors.border.withValues(alpha: 0.25),
                  ),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction,
                    child: ColoredBox(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(8),
        SizedBox(
          width: 64,
          child: Text(
            value == null ? '-' : formatRibuan(value!),
            textAlign: TextAlign.end,
            style: theme.typography.body.xs.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
