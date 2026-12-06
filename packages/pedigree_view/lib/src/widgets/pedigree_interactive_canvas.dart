import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../layout/pedigree_focal_visibility.dart';
import '../layout/pedigree_graph_topology.dart';
import '../layout/pedigree_layout_engine.dart';
import '../layout/pedigree_layout_metrics.dart';
import '../models/pedigree_graph_data.dart';
import '../models/pedigree_node_data.dart';
import '../theme/pedigree_view_theme.dart';
import 'pedigree_dot_background.dart';
import 'pedigree_default_node_card.dart';
import 'pedigree_edges_painter.dart';
import 'pedigree_node_build_context.dart';

/// Di bawah skala ini, kartu tidak dipasang sebagai widget penuh melainkan
/// digambar ringan lewat satu [CustomPainter] (LOD) supaya ribuan node tetap
/// halus saat zoom-out penuh.
const double kPedigreeLodOverviewScale = 0.2;

/// Kanvas silsilah generik: dot background, pan/zoom, garis, node builder
/// dengan viewport culling dan LOD zoom-out.
class PedigreeInteractiveCanvas extends StatefulWidget {
  const PedigreeInteractiveCanvas({
    super.key,
    required this.graph,
    required this.focalPersonId,
    required this.theme,
    required this.transform,
    required this.selectionListenable,
    required this.nodeBuilder,
    required this.onTogglePersonSelected,
    this.onClearSelection,
    this.collapsedBranchesByPersonId = const {},
    this.onCollapsedBranchPress,
    this.hiddenDescendantsByPersonId = const {},
    this.layout,
    this.emptyWidget,
    this.preparingWidget,
    this.minScale = 0.08,
    this.maxScale = 5,
    this.edgeStrokeWidth = kPedigreeEdgeStrokeWidth,
    this.lodOverviewScale = kPedigreeLodOverviewScale,
  });

  final PedigreeGraphData graph;
  final String focalPersonId;
  final PedigreeViewTheme theme;
  final PedigreeLayout? layout;
  final TransformationController transform;
  final ValueListenable<String?> selectionListenable;
  final PedigreeNodeBuilder nodeBuilder;
  final void Function(String personId) onTogglePersonSelected;

  /// Tap kanvas kosong (bukan avatar/toolbar): batalkan seleksi.
  final VoidCallback? onClearSelection;

  final Map<String, PedigreeCollapsedBranch> collapsedBranchesByPersonId;
  final void Function(String pivotPersonId)? onCollapsedBranchPress;

  /// Jumlah keturunan leluhur yang dilipat. Tap chip = [onCollapsedBranchPress]
  /// dengan id leluhur itu (jadikan sudut pandang untuk membuka cabangnya).
  final Map<String, int> hiddenDescendantsByPersonId;

  final Widget? emptyWidget;
  final Widget? preparingWidget;
  final double minScale;
  final double maxScale;
  final double edgeStrokeWidth;
  final double lodOverviewScale;

  @override
  State<PedigreeInteractiveCanvas> createState() =>
      _PedigreeInteractiveCanvasState();
}

class _PedigreeInteractiveCanvasState extends State<PedigreeInteractiveCanvas> {
  PedigreeLayout? _resolvedLayout;
  List<MapEntry<String, Offset>> _sortedEntries = const [];
  Map<String, List<String>> _childToParents = const {};
  Map<String, List<String>> _parentToChildren = const {};
  Map<String, List<String>> _kinSpouses = const {};

  String? _cachedFlowPersonId;
  Set<String> _cachedAncestorIds = const {};
  Set<String> _cachedDescendantIds = const {};

  Size _viewportSize = Size.zero;
  Rect? _cullWorldRect;
  bool _isOverview = false;

  @override
  void initState() {
    super.initState();
    _rebuildTopologyAndLayout();
    widget.transform.addListener(_onTransformChanged);
  }

  @override
  void didUpdateWidget(covariant PedigreeInteractiveCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transform != widget.transform) {
      oldWidget.transform.removeListener(_onTransformChanged);
      widget.transform.addListener(_onTransformChanged);
      _cullWorldRect = null;
    }
    if (!identical(oldWidget.graph, widget.graph) ||
        oldWidget.focalPersonId != widget.focalPersonId ||
        !identical(oldWidget.layout, widget.layout)) {
      _rebuildTopologyAndLayout();
      _cachedFlowPersonId = null;
    }
  }

  @override
  void dispose() {
    widget.transform.removeListener(_onTransformChanged);
    super.dispose();
  }

  void _rebuildTopologyAndLayout() {
    if (widget.graph.nodes.isEmpty) {
      _resolvedLayout = null;
      _sortedEntries = const [];
      _childToParents = const {};
      _parentToChildren = const {};
      _kinSpouses = const {};
      return;
    }
    _childToParents = pedigreeChildToParents(widget.graph);
    _parentToChildren = pedigreeParentToChildren(widget.graph);
    _kinSpouses = pedigreeKinSpouseIds(
      widget.graph,
      childToParents: _childToParents,
    );
    _resolvedLayout =
        widget.layout ??
        PedigreeLayoutEngine.build(
          graph: widget.graph,
          focalPersonId: widget.focalPersonId,
        );
    final layout = _resolvedLayout;
    if (layout == null) {
      _sortedEntries = const [];
      return;
    }
    if (layout.detachedSpouseIds.isNotEmpty) {
      final merged = <String, List<String>>{
        for (final e in _kinSpouses.entries) e.key: [...e.value],
      };
      for (final e in layout.detachedSpouseIds.entries) {
        final list = merged.putIfAbsent(e.key, () => []);
        for (final id in e.value) {
          if (!list.contains(id)) list.add(id);
        }
      }
      _kinSpouses = merged;
    }
    _sortedEntries = layout.nodeTopLeft.entries.toList()
      ..sort((a, b) {
        final dy = a.value.dy.compareTo(b.value.dy);
        if (dy != 0) {
          // Baris atas dicat terakhir supaya tap tidak tertutup generasi bawah.
          return -dy;
        }
        // Node kanan dicat terakhir (cocok untuk baris yang rata kanan).
        return a.value.dx.compareTo(b.value.dx);
      });
  }

  void _ensureFlowCache(String selectedId) {
    if (_cachedFlowPersonId == selectedId) return;
    _cachedFlowPersonId = selectedId;
    _cachedAncestorIds = pedigreeAncestorIds(
      widget.graph,
      selectedId,
      childToParents: _childToParents,
    );
    _cachedDescendantIds = pedigreeDescendantIds(
      widget.graph,
      selectedId,
      parentToChildren: _parentToChildren,
    );
  }

  void _onTransformChanged() {
    if (!mounted || _viewportSize.isEmpty) return;
    _syncCullWindow(notify: true);
  }

  void _syncCullWindow({required bool notify}) {
    final matrix = widget.transform.value;
    final scale = _matrixScale2D(matrix);
    final visible = _visibleWorldRect(matrix, _viewportSize, scale);
    if (visible == null) return;

    final nextOverview = scale < widget.lodOverviewScale;
    final currentCull = _cullWorldRect;
    final escaped = currentCull == null || !_containsRect(currentCull, visible);

    if (!escaped && nextOverview == _isOverview) return;

    final margin = math.max(
      320.0,
      math.max(visible.width, visible.height) * 0.35,
    );
    final nextCull = visible.inflate(margin);

    if (notify) {
      setState(() {
        _cullWorldRect = nextCull;
        _isOverview = nextOverview;
      });
    } else {
      _cullWorldRect = nextCull;
      _isOverview = nextOverview;
    }
  }

  double _matrixScale2D(Matrix4 matrix) {
    final s = matrix.storage;
    return math.sqrt(s[0] * s[0] + s[1] * s[1]);
  }

  Rect? _visibleWorldRect(Matrix4 matrix, Size viewport, double scale) {
    if (viewport.isEmpty || scale <= 0.0001) return null;
    final t = matrix.getTranslation();
    return Rect.fromLTWH(
      -t.x / scale,
      -t.y / scale,
      viewport.width / scale,
      viewport.height / scale,
    );
  }

  bool _containsRect(Rect outer, Rect inner) {
    return inner.left >= outer.left &&
        inner.top >= outer.top &&
        inner.right <= outer.right &&
        inner.bottom <= outer.bottom;
  }

  void _handleOverviewTap(Offset worldPosition) {
    final layout = _resolvedLayout;
    if (layout != null) {
      for (final entry in _sortedEntries.reversed) {
        final tl = entry.value;
        if (worldPosition.dx >= tl.dx &&
            worldPosition.dx <= tl.dx + kPedigreeNodeWidth &&
            worldPosition.dy >= tl.dy &&
            worldPosition.dy <= tl.dy + kPedigreeNodeHeight) {
          widget.onTogglePersonSelected(entry.key);
          return;
        }
      }
    }
    if (widget.selectionListenable.value != null) {
      widget.onClearSelection?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.graph.nodes.isEmpty) {
      return widget.emptyWidget ?? const SizedBox.shrink();
    }

    final resolvedLayout = _resolvedLayout;
    final canvasSize =
        resolvedLayout?.canvasSize ?? PedigreeLayoutEngine.defaultCanvas;

    return LayoutBuilder(
      builder: (context, constraints) {
        final nextSize = constraints.biggest;
        if (nextSize != _viewportSize && !nextSize.isEmpty) {
          _viewportSize = nextSize;
          _syncCullWindow(notify: false);
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            PedigreeDotBackground(theme: widget.theme),
            InteractiveViewer(
              transformationController: widget.transform,
              boundaryMargin: const EdgeInsets.all(double.infinity),
              minScale: widget.minScale,
              maxScale: widget.maxScale,
              clipBehavior: Clip.none,
              // false: child boleh lebih besar dari viewport, jadi kartu yang
              // digeser masuk layar tetap kena tap (bukan cuma yang x < lebar).
              constrained: false,
              panEnabled: true,
              scaleEnabled: true,
              child: SizedBox(
                width: canvasSize.width,
                height: canvasSize.height,
                child: ListenableBuilder(
                  listenable: widget.selectionListenable,
                  builder: (context, _) {
                    final selectedId = widget.selectionListenable.value;
                    if (selectedId != null) {
                      _ensureFlowCache(selectedId);
                    }

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: _PedigreeCanvasChrome(
                            onTapUp: _isOverview
                                ? (details) =>
                                      _handleOverviewTap(details.localPosition)
                                : selectedId != null &&
                                      widget.onClearSelection != null
                                ? (_) => widget.onClearSelection!()
                                : null,
                            edgePainter: PedigreeEdgesPainter(
                              segments: resolvedLayout?.segments ?? const [],
                              lineColor: widget.theme.edgeColor,
                              dissolvedColor: widget.theme.destructive,
                              spouseColor: widget.theme.success,
                              strokeWidth: widget.edgeStrokeWidth,
                            ),
                            flow: selectedId == null
                                ? null
                                : PedigreeActiveEdgeFlow(
                                    segments:
                                        resolvedLayout?.segments ?? const [],
                                    ancestorIds: _cachedAncestorIds,
                                    descendantIds: _cachedDescendantIds,
                                    color: widget.theme.primary,
                                    dissolvedColor: widget.theme.destructive,
                                    spouseColor: widget.theme.success,
                                  ),
                          ),
                        ),
                        if (resolvedLayout != null && _isOverview)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: _PedigreeLodNodesPainter(
                                  entries: _sortedEntries,
                                  nodes: widget.graph.nodes,
                                  focalPersonId: widget.focalPersonId,
                                  selectedPersonId: selectedId,
                                  theme: widget.theme,
                                ),
                              ),
                            ),
                          ),
                        if (resolvedLayout != null)
                          _PedigreeNodeLayer(
                            graph: widget.graph,
                            layout: resolvedLayout,
                            sortedEntries: _sortedEntries,
                            kinSpouses: _kinSpouses,
                            focalPersonId: widget.focalPersonId,
                            selectedPersonId: selectedId,
                            cullWorldRect: _cullWorldRect,
                            overviewMode: _isOverview,
                            nodeBuilder: widget.nodeBuilder,
                            onTogglePersonSelected:
                                widget.onTogglePersonSelected,
                            collapsedBranchesByPersonId:
                                widget.collapsedBranchesByPersonId,
                            onCollapsedBranchPress:
                                widget.onCollapsedBranchPress,
                            hiddenDescendantsByPersonId:
                                widget.hiddenDescendantsByPersonId,
                          )
                        else
                          widget.preparingWidget ?? const SizedBox.shrink(),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Painter LOD saat zoom-out jauh: satu CustomPaint menggambar semua kartu
/// yang terlihat tanpa memasang ratusan/ribuan widget subtree.
class _PedigreeLodNodesPainter extends CustomPainter {
  _PedigreeLodNodesPainter({
    required this.entries,
    required this.nodes,
    required this.focalPersonId,
    required this.selectedPersonId,
    required this.theme,
  });

  final List<MapEntry<String, Offset>> entries;
  final Map<String, PedigreeNodeData> nodes;
  final String focalPersonId;
  final String? selectedPersonId;
  final PedigreeViewTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    if (entries.isEmpty) return;
    final clip = canvas.getLocalClipBounds().inflate(kPedigreeNodeWidth);

    // Warna netral dari foreground transparan, supaya ikut tema terang/gelap
    // dan tidak jadi hitam di dark mode.
    final avatarFill = Paint()
      ..color = theme.foreground.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    final avatarBorder = Paint()
      ..color = theme.border
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    final labelFill = Paint()
      ..color = theme.foreground.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    const labelBarW = kPedigreeNodeWidth - kPedigreeLabelPaddingH * 2;
    const labelBarH = 8.0;
    const labelBarDx = kPedigreeLabelPaddingH;
    final nameBarDy = kPedigreePhotoHeight + kPedigreeContentPaddingV;
    final factBarDy =
        nameBarDy + kPedigreePrimaryLabelHeight + kPedigreeLabelGap;

    for (final entry in entries) {
      final tl = entry.value;
      if (tl.dx + kPedigreeNodeWidth < clip.left ||
          tl.dx > clip.right ||
          tl.dy + kPedigreeNodeHeight < clip.top ||
          tl.dy > clip.bottom) {
        continue;
      }
      final id = entry.key;
      final isSelected = id == selectedPersonId;
      final isFocal = id == focalPersonId;

      final avatarRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(tl.dx, tl.dy, kPedigreeNodeWidth, kPedigreePhotoHeight),
        topLeft: const Radius.circular(kPedigreePersonCardRadius),
        topRight: const Radius.circular(kPedigreePersonCardRadius),
      );
      canvas.drawRRect(avatarRect, avatarFill);
      canvas.drawRRect(avatarRect, avatarBorder);

      for (final dy in [nameBarDy, factBarDy]) {
        final labelRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(tl.dx + labelBarDx, tl.dy + dy, labelBarW, labelBarH),
          const Radius.circular(3),
        );
        canvas.drawRRect(labelRect, labelFill);
      }
      if (isSelected) {
        paintPedigreeDashedRRect(
          canvas,
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              tl.dx,
              tl.dy,
              kPedigreeNodeWidth,
              kPedigreeNodeHeight,
            ),
            const Radius.circular(kPedigreePersonCardRadius),
          ),
          color: nodes[id]?.accentColor ?? theme.primary,
        );
      }
      if (isFocal) {
        final dot = Offset(
          tl.dx + kPedigreeNodeWidth - 9,
          tl.dy + kPedigreePhotoHeight - 9,
        );
        canvas.drawCircle(dot, 5, Paint()..color = const Color(0xFF16A34A));
        canvas.drawCircle(
          dot,
          5,
          Paint()
            ..color = theme.background
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PedigreeLodNodesPainter oldDelegate) {
    return oldDelegate.entries != entries ||
        !identical(oldDelegate.nodes, nodes) ||
        oldDelegate.focalPersonId != focalPersonId ||
        oldDelegate.selectedPersonId != selectedPersonId ||
        oldDelegate.theme != theme;
  }
}

class _PedigreeNodeLayer extends StatelessWidget {
  const _PedigreeNodeLayer({
    required this.graph,
    required this.layout,
    required this.sortedEntries,
    required this.kinSpouses,
    required this.focalPersonId,
    required this.selectedPersonId,
    required this.cullWorldRect,
    required this.overviewMode,
    required this.nodeBuilder,
    required this.onTogglePersonSelected,
    this.collapsedBranchesByPersonId = const {},
    this.onCollapsedBranchPress,
    this.hiddenDescendantsByPersonId = const {},
  });

  final PedigreeGraphData graph;
  final PedigreeLayout layout;
  final List<MapEntry<String, Offset>> sortedEntries;
  final Map<String, List<String>> kinSpouses;
  final String focalPersonId;
  final String? selectedPersonId;
  final Rect? cullWorldRect;
  final bool overviewMode;
  final PedigreeNodeBuilder nodeBuilder;
  final void Function(String personId) onTogglePersonSelected;
  final Map<String, PedigreeCollapsedBranch> collapsedBranchesByPersonId;
  final void Function(String pivotPersonId)? onCollapsedBranchPress;
  final Map<String, int> hiddenDescendantsByPersonId;

  @override
  Widget build(BuildContext context) {
    final visibleEntries = <MapEntry<String, Offset>>[];
    if (overviewMode) {
      // Di mode LOD overview, hanya node terpilih yang dipasang sebagai widget
      // supaya toolbar tetap interaktif; sisanya digambar oleh CustomPainter.
      if (selectedPersonId != null) {
        final tl = layout.nodeTopLeft[selectedPersonId!];
        if (tl != null) {
          visibleEntries.add(MapEntry(selectedPersonId!, tl));
        }
      }
    } else {
      final cull = cullWorldRect;
      for (final entry in sortedEntries) {
        final id = entry.key;
        final tl = entry.value;
        final keepPinned = id == selectedPersonId || id == focalPersonId;
        if (!keepPinned && cull != null) {
          if (tl.dx + kPedigreeNodeWidth < cull.left ||
              tl.dx > cull.right ||
              tl.dy + kPedigreeNodeHeight < cull.top ||
              tl.dy > cull.bottom) {
            continue;
          }
        }
        visibleEntries.add(entry);
      }
    }

    if (visibleEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    void bringToFront(String personId) {
      final found = visibleEntries.indexWhere((e) => e.key == personId);
      if (found >= 0 && found < visibleEntries.length - 1) {
        visibleEntries.add(visibleEntries.removeAt(found));
      }
    }

    // Focal di atas tetangga, tapi node terpilih paling depan supaya
    // toolbar (+ relasi) tidak ketutup kartu parent.
    if (focalPersonId != selectedPersonId) {
      bringToFront(focalPersonId);
    }
    if (selectedPersonId != null) {
      bringToFront(selectedPersonId!);
    }

    final toolbar = _selectedToolbarRect(layout, selectedPersonId);
    final children = <Widget>[];
    for (final entry in visibleEntries) {
      final personId = entry.key;
      final topLeft = entry.value;
      final person = graph.nodeById(personId);
      if (person == null) continue;

      final branch = collapsedBranchesByPersonId[personId];
      final isSelected = selectedPersonId == personId;
      final coveredByToolbar =
          !isSelected &&
          toolbar != null &&
          toolbar.overlaps(
            Rect.fromLTWH(
              topLeft.dx,
              topLeft.dy,
              kPedigreeNodeWidth,
              kPedigreeNodeHeight,
            ),
          );
      children.add(
        Positioned(
          key: ValueKey<String>(personId),
          left: topLeft.dx,
          top: topLeft.dy,
          child: IgnorePointer(
            ignoring: coveredByToolbar,
            child: nodeBuilder(
              context,
              PedigreeNodeBuildContext(
                person: person,
                personId: personId,
                isSelected: isSelected,
                isFocal: focalPersonId == personId,
                onToggle: () => onTogglePersonSelected(personId),
                collapsedParentCount: branch?.hiddenParentCount,
                onCollapsedBranchPress:
                    branch == null || onCollapsedBranchPress == null
                    ? null
                    : () => onCollapsedBranchPress!(branch.pivotPersonId),
                kinSpouseIds: kinSpouses[personId] ?? const [],
                hiddenDescendantCount: hiddenDescendantsByPersonId[personId],
                onHiddenDescendantsPress:
                    hiddenDescendantsByPersonId[personId] == null ||
                        onCollapsedBranchPress == null
                    ? null
                    : () => onCollapsedBranchPress!(personId),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(clipBehavior: Clip.none, children: children);
  }
}

Rect? _selectedToolbarRect(PedigreeLayout layout, String? selectedPersonId) {
  if (selectedPersonId == null) return null;
  final topLeft = layout.nodeTopLeft[selectedPersonId];
  if (topLeft == null) return null;
  return Rect.fromLTWH(
    topLeft.dx,
    topLeft.dy,
    kPedigreeNodeWidth,
    kPedigreeAvatarBandHeight,
  );
}

/// Latar kanvas: garis (non-interaktif) + tap kosong / tap LOD overview.
class _PedigreeCanvasChrome extends StatelessWidget {
  const _PedigreeCanvasChrome({
    required this.edgePainter,
    this.flow,
    this.onTapUp,
  });

  final PedigreeEdgesPainter edgePainter;
  final Widget? flow;
  final GestureTapUpCallback? onTapUp;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapUp: onTapUp,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: edgePainter, child: const SizedBox.expand()),
          ?flow,
        ],
      ),
    );
  }
}
