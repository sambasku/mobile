import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../features/explore/domain/statistic_ast.dart';
import '../../../features/explore/presentation/widgets/region_statistic_bar_chart.dart';
import '../../../features/explore/presentation/widgets/region_statistic_bar_vertical_chart.dart';
import '../../../features/explore/presentation/widgets/region_statistic_line_chart.dart';
import '../../../features/explore/presentation/widgets/region_statistic_table_chart.dart';
import '../dev_tool_inspector.dart';

/// DevTool: simulasi chart statistik wilayah (dataset padat, tanpa API).
class StatisticChartInspector extends DevToolInspector {
  @override
  Color get color => const Color(0xFF0F766E);

  @override
  String get description =>
      'Simulasi horizontal/vertical bar, garis, tabel - dataset padat';

  @override
  IconData get icon => FLucideIcons.chartBar;

  @override
  String get name => 'Chart statistik';

  @override
  Widget buildPage(BuildContext context) => const _StatisticChartDevPage();
}

enum _ChartKind { horizontalBar, verticalBar, line, table }

class _StatisticChartDevPage extends StatefulWidget {
  const _StatisticChartDevPage();

  @override
  State<_StatisticChartDevPage> createState() => _StatisticChartDevPageState();
}

class _StatisticChartDevPageState extends State<_StatisticChartDevPage> {
  _ChartKind _kind = _ChartKind.horizontalBar;
  int _categories = 24;
  int _seriesCount = 2;

  StatisticChartModel _model() {
    final series = _seriesCount <= 1
        ? const ['']
        : const ['Laki-laki', 'Perempuan'];
    final points = <StatisticChartPoint>[];
    for (var i = 0; i < _categories; i++) {
      final year = 2000 + i;
      final x = StatisticXYear(year);
      for (var s = 0; s < series.length; s++) {
        points.add(
          StatisticChartPoint(
            x: x,
            y: 800 + (i * 41) + (s * 220) + ((i * (s + 1)) % 90),
            seriesKey: series[s],
          ),
        );
      }
    }
    return StatisticChartModel(
      title: 'Simulasi ${_labelFor(_kind)} ($_categories kategori)',
      xType: StatisticFieldType.year,
      xLabel: 'Tahun',
      yLabel: 'Jumlah',
      yUnit: 'jiwa',
      seriesLabel: _seriesCount > 1 ? 'Jenis kelamin' : null,
      points: points,
      seriesKeys: series,
    );
  }

  String _labelFor(_ChartKind kind) => switch (kind) {
        _ChartKind.horizontalBar => 'Horizontal Bar',
        _ChartKind.verticalBar => 'Vertikal Bar',
        _ChartKind.line => 'Garis',
        _ChartKind.table => 'Tabel',
      };

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final model = _model();

    return ListView(
      children: [
        Text(
          'Ubah jumlah kategori untuk uji chart padat. '
          'Horizontal bar: scroll vertikal di dalam chart bila >8 baris '
          '(batang sudah full width, bukan scroll ke samping).',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(12),
        Text(
          'Jenis chart',
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final kind in _ChartKind.values)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _kind = kind),
                child: FBadge(
                  variant: kind == _kind
                      ? FBadgeVariant.primary
                      : FBadgeVariant.secondary,
                  child: Text(_labelFor(kind)),
                ),
              ),
          ],
        ),
        const Gap(16),
        Text(
          'Kategori: $_categories',
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final n in const [8, 12, 20, 24, 40])
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _categories = n),
                child: FBadge(
                  variant: n == _categories
                      ? FBadgeVariant.primary
                      : FBadgeVariant.secondary,
                  child: Text('$n'),
                ),
              ),
          ],
        ),
        const Gap(16),
        Text(
          'Seri',
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        Wrap(
          spacing: 8,
          children: [
            GestureDetector(
              onTap: () => setState(() => _seriesCount = 1),
              child: FBadge(
                variant: _seriesCount == 1
                    ? FBadgeVariant.primary
                    : FBadgeVariant.secondary,
                child: const Text('1 seri'),
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _seriesCount = 2),
              child: FBadge(
                variant: _seriesCount == 2
                    ? FBadgeVariant.primary
                    : FBadgeVariant.secondary,
                child: const Text('2 seri'),
              ),
            ),
          ],
        ),
        const Gap(20),
        switch (_kind) {
          _ChartKind.horizontalBar => RegionStatisticBarChart(model: model),
          _ChartKind.verticalBar =>
            RegionStatisticBarVerticalChart(model: model),
          _ChartKind.line => RegionStatisticLineChart(model: model),
          _ChartKind.table => RegionStatisticTableChart(model: model),
        },
        const Gap(24),
      ],
    );
  }
}
