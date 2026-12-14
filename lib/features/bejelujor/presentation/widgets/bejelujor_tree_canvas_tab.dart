import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/bejelujor_canvas_hint_prefs.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_models.dart';
import '../pedigree/bejelujor_pedigree_layout_facade.dart';
import 'bejelujor_pedigree_canvas.dart';
import 'bejelujor_pedigree_selection_dock.dart';
import 'bejelujor_pedigree_viewport.dart';

/// Tab Silsilah: kanvas pedigree + simpan viewport pan/zoom.
class BejelujorTreeCanvasTab extends ConsumerStatefulWidget {
  const BejelujorTreeCanvasTab({
    super.key,
    required this.treeId,
    required this.graph,
    this.onCanvasSelectionChanged,
    this.focusPersonRequest,
    required this.onPersonAddRelation,
    required this.onPersonEdit,
    required this.onPersonDelete,
    required this.onPersonSetFocal,
    required this.onPersonMore,
  });

  final String treeId;
  final BejelujorGraphSnapshot graph;

  /// Setiap seleksi kartu berubah (untuk judul overlay).
  final ValueChanged<String?>? onCanvasSelectionChanged;
  final ValueListenable<String?>? focusPersonRequest;
  final void Function(BejelujorPerson person) onPersonAddRelation;
  final void Function(BejelujorPerson person) onPersonEdit;
  final void Function(BejelujorPerson person) onPersonDelete;
  final void Function(BejelujorPerson person) onPersonSetFocal;
  final void Function(BejelujorPerson person) onPersonMore;

  @override
  ConsumerState<BejelujorTreeCanvasTab> createState() =>
      _BejelujorTreeCanvasTabState();
}

class _BejelujorTreeCanvasTabState
    extends ConsumerState<BejelujorTreeCanvasTab> {
  late final TransformationController _transform;
  late final ValueNotifier<String?> _selectedPersonId;
  Timer? _persistTimer;
  var _restoredViewport = false;
  var _pendingInitialFocus = false;
  var _longPressHintChecked = false;
  int? _focusedForLayoutRevision;

  BejelujorGraphSnapshot? _cachedGraph;
  String? _cachedFocalId;
  String? _cachedLocale;
  BejelujorPedigreeDisplay? _cachedDisplay;
  Map<String, BejelujorPerson> _cachedPersonById = const {};

  BejelujorPedigreeDisplay? _displayFor(AppLocalizations l10n) {
    final focalId =
        widget.graph.tree.focalPersonId ?? widget.graph.persons.firstOrNull?.id;
    if (focalId == null) {
      _cachedGraph = widget.graph;
      _cachedFocalId = null;
      _cachedLocale = l10n.localeName;
      _cachedDisplay = null;
      _cachedPersonById = const {};
      return null;
    }
    if (identical(_cachedGraph, widget.graph) &&
        _cachedFocalId == focalId &&
        _cachedLocale == l10n.localeName) {
      return _cachedDisplay;
    }
    _cachedGraph = widget.graph;
    _cachedFocalId = focalId;
    _cachedLocale = l10n.localeName;
    _cachedPersonById = {for (final p in widget.graph.persons) p.id: p};
    _cachedDisplay = BejelujorPedigreeLayoutEngine.buildDisplay(
      snapshot: widget.graph,
      focalPersonId: focalId,
      l10n: l10n,
    );
    return _cachedDisplay;
  }

  @override
  void initState() {
    super.initState();
    _transform = TransformationController();
    _selectedPersonId = ValueNotifier(null);
    _selectedPersonId.addListener(_publishCanvasSelection);
    _transform.addListener(_onMatrixChanged);
    widget.focusPersonRequest?.addListener(_onFocusPersonRequest);
    _restoreViewportIfNeeded();
  }

  void _publishCanvasSelection() {
    widget.onCanvasSelectionChanged?.call(_selectedPersonId.value);
  }

  @override
  void didUpdateWidget(BejelujorTreeCanvasTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusPersonRequest != widget.focusPersonRequest) {
      oldWidget.focusPersonRequest?.removeListener(_onFocusPersonRequest);
      widget.focusPersonRequest?.addListener(_onFocusPersonRequest);
    }
    if (oldWidget.treeId != widget.treeId) {
      _restoredViewport = false;
      _pendingInitialFocus = true;
      _focusedForLayoutRevision = null;
      _selectedPersonId.value = null;
      _restoreViewportIfNeeded();
      return;
    }
    if (oldWidget.graph.tree.focalPersonId != widget.graph.tree.focalPersonId) {
      _pendingInitialFocus = true;
      _focusedForLayoutRevision = null;
      _selectedPersonId.value = widget.graph.tree.focalPersonId;
    }
    final selected = _selectedPersonId.value;
    if (selected != null && widget.graph.personById(selected) == null) {
      _selectedPersonId.value = null;
    }
  }

  void _restoreViewportIfNeeded() {
    if (_restoredViewport) return;
    _restoredViewport = true;
    _pendingInitialFocus = true;
  }

  @override
  void deactivate() {
    _persistTimer?.cancel();
    _transform.removeListener(_onMatrixChanged);
    unawaited(_persistViewportNow());
    super.deactivate();
  }

  @override
  void dispose() {
    widget.focusPersonRequest?.removeListener(_onFocusPersonRequest);
    _selectedPersonId.removeListener(_publishCanvasSelection);
    widget.onCanvasSelectionChanged?.call(null);
    _selectedPersonId.dispose();
    _persistTimer?.cancel();
    _transform.dispose();
    super.dispose();
  }

  void _onFocusPersonRequest() {
    final id = widget.focusPersonRequest?.value;
    if (id == null || !mounted) return;
    if (widget.graph.personById(id) != null) {
      _selectedPersonId.value = id;
    }
    _focusOnPerson(id);
    if (widget.focusPersonRequest is ValueNotifier<String?>) {
      (widget.focusPersonRequest as ValueNotifier<String?>).value = null;
    }
  }

  void _focusOnPerson(String personId) {
    final l10n = AppLocalizations.of(context);
    final layout = _displayFor(l10n)?.layout;
    if (layout == null || layout.nodeTopLeft[personId] == null) return;

    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    bejelujorFocusPedigreeOnPerson(
      controller: _transform,
      viewportSize: box.size,
      layout: layout,
      personId: personId,
    );
  }

  void _onMatrixChanged() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 400), () {
      unawaited(_persistViewportNow());
    });
  }

  Future<void> _persistViewportNow() async {
    if (!mounted) return;
    final m = _transform.value;
    final scale = m.getMaxScaleOnAxis();
    final t = m.getTranslation();
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    await repo.saveTreeViewport(widget.treeId, scale: scale, dx: t.x, dy: t.y);
  }

  Future<void> _maybeShowLongPressHint() async {
    if (_longPressHintChecked || !mounted) return;
    _longPressHintChecked = true;
    if (await BejelujorCanvasHintPrefs.isLongPressHintSeen()) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    showFToast(
      context: context,
      title: Text(l10n.bejelujorCanvasLongPressHint),
    );
    await BejelujorCanvasHintPrefs.markLongPressHintSeen();
  }

  int _layoutRevision() {
    return Object.hash(
      widget.graph.tree.updatedAt,
      widget.graph.persons.length,
      widget.graph.families.length,
      widget.graph.children.length,
      widget.graph.tree.focalPersonId,
    );
  }

  void _scheduleInitialFocusIfNeeded({
    required BuildContext context,
    required BejelujorPedigreeLayout? layout,
  }) {
    if (!_pendingInitialFocus || layout == null) return;
    final revision = _layoutRevision();
    if (_focusedForLayoutRevision == revision) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pendingInitialFocus) return;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;

      bejelujorFocusPedigreeOnFocal(
        controller: _transform,
        viewportSize: box.size,
        layout: layout,
      );
      // Hanya geser viewport; seleksi (toolbar) lewat tap avatar.
      _focusedForLayoutRevision = revision;
      _pendingInitialFocus = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final display = _displayFor(l10n);
    final layout = display?.layout;

    _scheduleInitialFocusIfNeeded(context: context, layout: layout);

    return Stack(
      fit: StackFit.expand,
      children: [
        BejelujorPedigreeCanvas(
          snapshot: widget.graph,
          display: display,
          layout: layout,
          personById: _cachedPersonById,
          transform: _transform,
          selectionListenable: _selectedPersonId,
          onTogglePersonSelected: (id) {
            final selecting = _selectedPersonId.value != id;
            if (selecting) {
              HapticFeedback.selectionClick();
              unawaited(_maybeShowLongPressHint());
            }
            _selectedPersonId.value = selecting ? id : null;
          },
          onClearSelection: () => _selectedPersonId.value = null,
          onPersonAddRelation: widget.onPersonAddRelation,
          onPersonEdit: widget.onPersonEdit,
          onPersonDelete: widget.onPersonDelete,
          onPersonSetFocal: widget.onPersonSetFocal,
        ),
        ValueListenableBuilder<String?>(
          valueListenable: _selectedPersonId,
          builder: (context, selectedId, _) {
            final person = selectedId == null
                ? null
                : _cachedPersonById[selectedId];
            if (person == null) return const SizedBox.shrink();
            final hiddenParents = display
                ?.focalView
                .collapsedBranchesByPersonId[person.id]
                ?.hiddenParentCount;
            return Positioned(
              left: 12,
              // Sisakan tempat untuk switcher tampilan di pojok kanan bawah.
              right: _switcherReserve,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BejelujorPedigreeSelectionDock(
                      l10n: l10n,
                      person: person,
                      isFocal: person.id == widget.graph.tree.focalPersonId,
                      setFocalOpensOtherTree: hiddenParents != null,
                      setFocalLabel: hiddenParents == null
                          ? null
                          : l10n.bejelujorPedigreeCollapsedParents(
                              hiddenParents,
                            ),
                      onAddRelation: () => widget.onPersonAddRelation(person),
                      onEdit: () => widget.onPersonEdit(person),
                      onDelete: () => widget.onPersonDelete(person),
                      onSetFocal: () => widget.onPersonSetFocal(person),
                      onMore: () => widget.onPersonMore(person),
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

  static const _switcherReserve = 132.0;
}
