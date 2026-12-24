import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pedigree_view/pedigree_view.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/share_pdf.dart';
import '../../data/bejelujor_pdf.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_living.dart';
import '../../domain/bejelujor_models.dart';
import '../bejelujor_export_living_sheet.dart';
import '../pedigree/bejelujor_pedigree_graph_adapter.dart';
import '../widgets/bejelujor_fan_chart_painter.dart';
import '../widgets/bejelujor_select_chips.dart';

/// Bagan leluhur (ancestor fan) untuk satu fokus orang.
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
    required BejelujorGraphSnapshot snapshot,
    required String title,
  }) async {
    final l10n = AppLocalizations.of(context);
    final includeLiving = await showBejelujorExportLivingSheet(
      context: context,
    );
    if (includeLiving == null || !mounted) return;

    setState(() => _sharing = true);
    try {
      final masked = maskBejelujorGraphForExport(
        snapshot,
        includeLiving: includeLiving,
      );
      if (masked.personById(widget.focalPersonId) == null) {
        if (!mounted) return;
        showFToast(
          context: context,
          title: Text(l10n.bejelujorExportLivingEmpty),
        );
        return;
      }
      final pedigree = bejelujorToPedigreeGraphData(masked, l10n);
      final layout = PedigreeFanLayout.build(
        graph: pedigree,
        focalPersonId: widget.focalPersonId,
        generations: _generations,
        ringPitch: 88,
        focusRadius: 42,
        cellPad: 36,
      );
      if (layout == null) {
        if (!mounted) return;
        showFToast(
          context: context,
          title: Text(l10n.bejelujorExportLivingEmpty),
        );
        return;
      }
      final bytes = await BejelujorPdf.fanChart(
        layout: layout,
        graph: pedigree,
        title: title,
      );
      if (!mounted) return;
      await sharePdfBytes(
        context: context,
        bytes: bytes,
        filename: 'bagan_leluhur.pdf',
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
        error: (e, _) => Center(child: Text(safeErrorText(e))),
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
            ringPitch: 88,
            focusRadius: 42,
            cellPad: 36,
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
                                snapshot: snapshot,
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
                        labelStyle: context.theme.typography.body.sm.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: context.theme.colors.foreground,
                          height: 1.1,
                        ),
                        metaStyle: context.theme.typography.body.xs.copyWith(
                          fontSize: 8,
                          color: context.theme.colors.mutedForeground,
                          height: 1.05,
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
    required this.labelStyle,
    required this.metaStyle,
  });

  final PedigreeFanLayout layout;
  final PedigreeGraphData graph;
  final TextStyle labelStyle;
  final TextStyle metaStyle;

  @override
  Widget build(BuildContext context) {
    final size = layout.canvasBounds.size;
    return InteractiveViewer(
      constrained: false,
      boundaryMargin: const EdgeInsets.all(48),
      minScale: 0.35,
      maxScale: 3,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: CustomPaint(
          size: size,
          painter: BejelujorFanChartPainter(
            layout: layout,
            graph: graph,
            labelStyle: labelStyle,
            metaStyle: metaStyle,
          ),
        ),
      ),
    );
  }
}
