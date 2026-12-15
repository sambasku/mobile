import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';

/// Palet seri chart statistik wilayah (line / bar).
const kRegionStatisticSeriesColors = <Color>[
  Color(0xFF0F766E),
  Color(0xFFB45309),
  Color(0xFF1D4ED8),
  Color(0xFFBE123C),
  // Extra untuk overlay bandingkan (kecamatan × seri).
  Color(0xFF7C3AED),
  Color(0xFF0EA5E9),
  Color(0xFF65A30D),
  Color(0xFFEA580C),
];

/// Mulai H-scroll setelah N titik/kategori X.
const kRegionStatisticHScrollAfter = 8;

/// Lebar minimum per titik/grup saat chart melebar horizontal.
const kRegionStatisticHScrollPitch = 52.0;

const kRegionStatisticLeftTitlesReserved = 40.0;

/// H-scroll chart: buka di ujung kanan (index terakhir), fade + chevron kiri/kanan.
class RegionStatisticHScrollViewport extends StatefulWidget {
  const RegionStatisticHScrollViewport({
    super.key,
    required this.height,
    required this.contentWidth,
    required this.child,
    this.semanticsLabel,
  });

  final double height;
  final double contentWidth;
  final Widget child;
  final String? semanticsLabel;

  @override
  State<RegionStatisticHScrollViewport> createState() =>
      _RegionStatisticHScrollViewportState();
}

class _RegionStatisticHScrollViewportState
    extends State<RegionStatisticHScrollViewport> {
  final _controller = ScrollController();
  var _showLeft = false;
  var _showRight = false;
  var _jumpedToEndForWidth = 0.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncEdges);
  }

  @override
  void didUpdateWidget(covariant RegionStatisticHScrollViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentWidth != widget.contentWidth) {
      _jumpedToEndForWidth = 0;
      _scheduleJumpToEnd();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncEdges);
    _controller.dispose();
    super.dispose();
  }

  void _syncEdges() {
    if (!_controller.hasClients) return;
    final p = _controller.position;
    final left = p.pixels > 1;
    final right = p.pixels < p.maxScrollExtent - 1;
    if (left == _showLeft && right == _showRight) return;
    setState(() {
      _showLeft = left;
      _showRight = right;
    });
  }

  void _scheduleJumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      if (_jumpedToEndForWidth == widget.contentWidth) return;
      final max = _controller.position.maxScrollExtent;
      if (max <= 0) return;
      _jumpedToEndForWidth = widget.contentWidth;
      _controller.jumpTo(max);
      _syncEdges();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final needScroll = widget.contentWidth > constraints.maxWidth + 0.5;
        if (!needScroll) {
          return SizedBox(height: widget.height, child: widget.child);
        }
        _scheduleJumpToEnd();
        final chart = SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: widget.child,
        );
        return SizedBox(
          height: widget.height,
          child: Semantics(
            label: widget.semanticsLabel,
            child: Stack(
              children: [
                chart,
                // Fade + chevron: user sadar masih ada data kiri/kanan.
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 28,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _showLeft ? 1 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colors.background,
                              theme.colors.background.withValues(alpha: 0),
                            ],
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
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
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 28,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _showRight ? 1 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colors.background.withValues(alpha: 0),
                              theme.colors.background,
                            ],
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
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
          ),
        );
      },
    );
  }
}

/// Label manusiawi `chart_type` wire (bukan raw `bar_vertical`, dll).
String regionStatisticChartTypeLabel(
  AppLocalizations l10n,
  String chartType,
) {
  return switch (chartType) {
    'line' => l10n.regionStatisticChartTypeLine,
    'bar_vertical' => l10n.regionStatisticChartTypeBarVertical,
    'bar_horizontal' => l10n.regionStatisticChartTypeBarHorizontal,
    'pie' => l10n.regionStatisticChartTypePie,
    'table' => l10n.regionStatisticChartTypeTable,
    _ => chartType,
  };
}

class RegionStatisticSeriesLegendChip extends StatelessWidget {
  const RegionStatisticSeriesLegendChip({
    super.key,
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: const SizedBox(width: 8, height: 8),
            ),
            const Gap(6),
            Text(
              label,
              style: theme.typography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Container nilai pada X yang dipilih: satu baris per seri.
/// Default terbuka; tap header + chevron untuk lipat (hemat ruang chart).
class RegionStatisticTapValuePanel extends StatefulWidget {
  const RegionStatisticTapValuePanel({
    super.key,
    required this.axisTitle,
    required this.hint,
    required this.rows,
  });

  final String axisTitle;
  final String hint;
  final List<({Color color, String label, int? value, String? unit})> rows;

  @override
  State<RegionStatisticTapValuePanel> createState() =>
      _RegionStatisticTapValuePanelState();
}

class _RegionStatisticTapValuePanelState
    extends State<RegionStatisticTapValuePanel> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: _expanded
                ? l10n.regionStatisticTapPanelCollapse
                : l10n.regionStatisticTapPanelExpand,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.axisTitle,
                        style: theme.typography.body.xs.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      _expanded
                          ? FLucideIcons.chevronUp
                          : FLucideIcons.chevronDown,
                      size: 16,
                      color: theme.colors.mutedForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _expanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.hint,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                            fontSize: 10,
                            height: 1.2,
                          ),
                        ),
                        const Gap(4),
                        for (var i = 0; i < widget.rows.length; i++) ...[
                          if (i > 0) const Gap(3),
                          _TapValueRow(
                            color: widget.rows[i].color,
                            label: widget.rows[i].label,
                            value: widget.rows[i].value,
                            unit: widget.rows[i].unit,
                          ),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _TapValueRow extends StatelessWidget {
  const _TapValueRow({
    required this.color,
    required this.label,
    required this.value,
    required this.unit,
  });

  final Color color;
  final String label;
  final int? value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final valueText = value == null ? '-' : formatRibuan(value!);
    final unitSuffix =
        value != null && unit != null && unit!.isNotEmpty ? ' $unit' : '';
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const SizedBox(width: 6, height: 6),
        ),
        const Gap(6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.body.xs,
          ),
        ),
        Text(
          '$valueText$unitSuffix',
          style: theme.typography.body.xs.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
