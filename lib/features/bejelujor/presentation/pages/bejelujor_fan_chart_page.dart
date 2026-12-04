import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pedigree_view/pedigree_view.dart';
import 'package:printing/printing.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/bejelujor_pdf.dart';
import '../../data/bejelujor_providers.dart';
import '../pedigree/bejelujor_pedigree_graph_adapter.dart';
import '../widgets/bejelujor_select_chips.dart';

/// Kipas leluhur (ancestor fan) untuk satu fokus orang.
class BejelujorFanChartPage extends ConsumerStatefulWidget {
  const BejelujorFanChartPage({
    super.key,
    required this.treeId,
    required this.focalPersonId,
  });

  final String treeId;
  final String focalPersonId;

  @override
  ConsumerState<BejelujorFanChartPage> createState() =>
      _BejelujorFanChartPageState();
}

class _BejelujorFanChartPageState extends ConsumerState<BejelujorFanChartPage> {
  int _generations = 4;
  var _sharing = false;

  Future<void> _sharePdf({
    required PedigreeFanLayout layout,
    required PedigreeGraphData pedigree,
    required String title,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _sharing = true);
    try {
      final bytes = await BejelujorPdf.fanChart(
        layout: layout,
        graph: pedigree,
        title: title,
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'bagan_kipas.pdf',
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.bejelujorPdfShareFailed,
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final graphAsync = ref.watch(bejelujorGraphProvider(widget.treeId));

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.bejelujorFanChartTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/bejelujor/${widget.treeId}'),
          ),
        ],
      ),
      child: graphAsync.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (snapshot) {
          final focal = snapshot.personById(widget.focalPersonId);
          if (focal == null) {
            return Center(child: Text(l10n.bejelujorFanChartMissingFocal));
          }
          final pedigree = bejelujorToPedigreeGraphData(snapshot, l10n);
          final layout = PedigreeFanLayout.build(
            graph: pedigree,
            focalPersonId: widget.focalPersonId,
            generations: _generations,
          );
          final focalLabel = focal.displayLabel(l10n.bejelujorPersonUnknown);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        focalLabel,
                        style: context.theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (layout != null)
                      FButton(
                        variant: FButtonVariant.ghost,
                        onPress: _sharing
                            ? null
                            : () => _sharePdf(
                                layout: layout,
                                pedigree: pedigree,
                                title:
                                    '${l10n.bejelujorFanChartTitle}: $focalLabel',
                              ),
                        prefix: _sharing
                            ? const FCircularProgress(size: .sm)
                            : const Icon(FLucideIcons.share2, size: 16),
                        child: Text(l10n.bejelujorPdfShareAction),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                child: BejelujorSelectChips<int>(
                  options: const [4, 5, 6],
                  selected: _generations,
                  labelOf: (g) => l10n.bejelujorFanChartGenerations(g),
                  onChanged: (g) => setState(() => _generations = g),
                ),
              ),
              Expanded(
                child: layout == null
                    ? Center(child: Text(l10n.bejelujorFanChartEmpty))
                    : _FanChartCanvas(
                        layout: layout,
                        graph: pedigree,
                        accent: context.theme.colors.primary,
                        muted: context.theme.colors.mutedForeground,
                        labelStyle: context.theme.typography.body.sm.copyWith(
                          fontSize: 11,
                          color: context.theme.colors.foreground,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FanChartCanvas extends StatelessWidget {
  const _FanChartCanvas({
    required this.layout,
    required this.graph,
    required this.accent,
    required this.muted,
    required this.labelStyle,
  });

  final PedigreeFanLayout layout;
  final PedigreeGraphData graph;
  final Color accent;
  final Color muted;
  final TextStyle labelStyle;

  @override
  Widget build(BuildContext context) {
    final size = layout.canvasBounds.size;
    return InteractiveViewer(
      constrained: false,
      boundaryMargin: const EdgeInsets.all(48),
      minScale: 0.4,
      maxScale: 3,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: CustomPaint(
          size: size,
          painter: _FanChartPainter(
            layout: layout,
            graph: graph,
            accent: accent,
            muted: muted,
            labelStyle: labelStyle,
          ),
        ),
      ),
    );
  }
}

class _FanChartPainter extends CustomPainter {
  _FanChartPainter({
    required this.layout,
    required this.graph,
    required this.accent,
    required this.muted,
    required this.labelStyle,
  });

  final PedigreeFanLayout layout;
  final PedigreeGraphData graph;
  final Color accent;
  final Color muted;
  final TextStyle labelStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..color = muted.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final spokePaint = Paint()
      ..color = accent.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final fillPaint = Paint()
      ..color = accent.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    final nodeStroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final nodeDot = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;

    final origin = layout.origin;
    for (final r in layout.radiiByGeneration) {
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: r),
        -math.pi,
        math.pi,
        false,
        ringPaint,
      );
    }

    for (final entry in layout.ahnentafel.entries) {
      final center = layout.centers[entry.value];
      if (center == null) continue;
      canvas.drawLine(origin, center, spokePaint);
    }

    for (final entry in layout.centers.entries) {
      final id = entry.key;
      final c = entry.value;
      final isFocal = id == layout.focalPersonId;
      final radius = isFocal ? 10.0 : 7.0;
      canvas.drawCircle(c, radius, fillPaint);
      canvas.drawCircle(c, radius, nodeStroke);
      canvas.drawCircle(c, isFocal ? 4 : 3, nodeDot);

      final label = graph.nodeById(id)?.primaryLabel ?? id;
      final tp = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
      )..layout(maxWidth: 72);
      tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy + 10));
    }
  }

  @override
  bool shouldRepaint(covariant _FanChartPainter oldDelegate) {
    return oldDelegate.layout != layout ||
        oldDelegate.accent != accent ||
        oldDelegate.muted != muted;
  }
}
