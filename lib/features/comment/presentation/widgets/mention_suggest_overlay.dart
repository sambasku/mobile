import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/parse_mentions.dart';
import '../providers/mention_suggest_providers.dart';

/// Overlay saran @username dekat caret composer.
///
/// Listener `controller` tetap di pemilik composer agar `onTextChanged`
/// terpanggil. Insert = ganti token aktif via [insertMention], lalu
/// [MentionSuggestController.dismiss].
///
/// Posisi lewat [OverlayPortal] + caret [RenderEditable].
class MentionSuggestOverlay extends ConsumerStatefulWidget {
  const MentionSuggestOverlay({
    super.key,
    required this.onSelect,
    required this.controller,
  });

  /// Dipanggil dengan username terpilih; wajib menyisipkan ke composer.
  final void Function(String username) onSelect;

  /// Controller field yang sedang di-mention (untuk lokasi caret).
  final TextEditingController controller;

  @override
  ConsumerState<MentionSuggestOverlay> createState() =>
      _MentionSuggestOverlayState();
}

class _MentionSuggestOverlayState extends ConsumerState<MentionSuggestOverlay> {
  final OverlayPortalController _portalController = OverlayPortalController();
  int _highlightedIndex = 0;
  Offset? _caretGlobal;
  double _caretHeight = 18;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerTick);
    // Portal selalu "showing"; isi kosong saat !isVisible supaya finder/test
    // dan caret update tidak tergantung race show/hide.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_portalController.isShowing) {
        _portalController.show();
      }
      _refreshCaret();
    });
  }

  @override
  void didUpdateWidget(covariant MentionSuggestOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerTick);
      widget.controller.addListener(_onControllerTick);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerTick);
    if (_portalController.isShowing) {
      _portalController.hide();
    }
    super.dispose();
  }

  void _onControllerTick() {
    if (!ref.read(mentionSuggestControllerProvider).isVisible) return;
    _refreshCaret();
  }

  void _refreshCaret() {
    final caret = _resolveCaretGlobal(widget.controller);
    if (!mounted) return;
    if (caret == null) return;
    if (_caretGlobal == caret.offset && _caretHeight == caret.height) return;
    setState(() {
      _caretGlobal = caret.offset;
      _caretHeight = caret.height;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mentionSuggestControllerProvider);

    ref.listen(mentionSuggestControllerProvider, (prev, next) {
      if (next.isVisible &&
          (prev == null ||
              prev.items.length != next.items.length ||
              prev.isLoading != next.isLoading)) {
        if (next.items.isNotEmpty &&
            _highlightedIndex >= next.items.length) {
          _highlightedIndex = next.items.length - 1;
        }
        if (!next.isVisible) _highlightedIndex = 0;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!_portalController.isShowing) _portalController.show();
        _refreshCaret();
      });
    });

    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: (overlayContext) {
        if (!state.isVisible) return const SizedBox.shrink();
        return _CaretAnchoredMentionPanel(
          caretGlobal: _caretGlobal,
          caretHeight: _caretHeight,
          child: _MentionSuggestPanel(
            state: state,
            highlightedIndex: _highlightedIndex,
            onHighlight: (i) => setState(() => _highlightedIndex = i),
            onSelect: (username) {
              widget.onSelect(username);
              ref.read(mentionSuggestControllerProvider.notifier).dismiss();
            },
            onKey: _handleKey,
          ),
        );
      },
      child: const SizedBox.shrink(),
    );
  }

  void _handleKey(KeyEvent event) {
    final state = ref.read(mentionSuggestControllerProvider);
    if (!state.isVisible || event is! KeyDownEvent) return;
    if (state.items.isEmpty) {
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        ref.read(mentionSuggestControllerProvider.notifier).dismiss();
      }
      return;
    }

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      setState(() {
        _highlightedIndex = (_highlightedIndex + 1) % state.items.length;
      });
      return;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      setState(() {
        _highlightedIndex =
            (_highlightedIndex - 1 + state.items.length) % state.items.length;
      });
      return;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      widget.onSelect(state.items[_highlightedIndex].username);
      ref.read(mentionSuggestControllerProvider.notifier).dismiss();
      return;
    }
    if (key == LogicalKeyboardKey.escape) {
      ref.read(mentionSuggestControllerProvider.notifier).dismiss();
    }
  }
}

class _CaretRect {
  const _CaretRect({required this.offset, required this.height});
  final Offset offset;
  final double height;
}

_CaretRect? _resolveCaretGlobal(TextEditingController controller) {
  final focus = FocusManager.instance.primaryFocus;
  final element = focus?.context;
  if (element == null) return null;

  EditableTextState? editableState;
  if (element is StatefulElement && element.state is EditableTextState) {
    editableState = element.state as EditableTextState;
  } else {
    editableState = element.findAncestorStateOfType<EditableTextState>();
  }
  if (editableState == null) return null;
  if (!identical(editableState.widget.controller, controller)) return null;

  final render = editableState.renderEditable;
  final rawOffset = controller.selection.isValid
      ? controller.selection.extentOffset
      : controller.text.length;
  final offset = rawOffset.clamp(0, controller.text.length);
  final local = render.getLocalRectForCaret(TextPosition(offset: offset));
  final global = render.localToGlobal(local.topLeft);
  return _CaretRect(offset: global, height: local.height);
}

/// Panel di atas caret; fallback bawah bila mentok status bar.
class _CaretAnchoredMentionPanel extends StatelessWidget {
  const _CaretAnchoredMentionPanel({
    required this.caretGlobal,
    required this.caretHeight,
    required this.child,
  });

  final Offset? caretGlobal;
  final double caretHeight;
  final Widget child;

  static const double _panelMaxWidth = 280;
  static const double _gap = 6;
  static const double _edge = 12;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final padding = media.padding;
    final caret = caretGlobal ??
        Offset(size.width / 2, size.height - media.viewInsets.bottom - 120);

    final panelWidth =
        (size.width - (_edge * 2)).clamp(0.0, _panelMaxWidth).toDouble();
    var left = caret.dx - 16;
    left = left.clamp(_edge, size.width - panelWidth - _edge);

    final spaceAbove = caret.dy - _gap - padding.top - _edge;
    final placeAbove = spaceAbove >= 48;
    final spaceBelow = size.height -
        media.viewInsets.bottom -
        padding.bottom -
        _edge -
        (caret.dy + caretHeight + _gap);
    final maxHeight = (placeAbove ? spaceAbove : spaceBelow)
        .clamp(40.0, 180.0)
        .toDouble();
    final panel = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: child,
    );

    if (placeAbove) {
      return Positioned(
        left: left,
        width: panelWidth,
        bottom: size.height - caret.dy + _gap,
        child: panel,
      );
    }
    return Positioned(
      left: left,
      width: panelWidth,
      top: caret.dy + caretHeight + _gap,
      child: panel,
    );
  }
}

class _MentionSuggestPanel extends StatelessWidget {
  const _MentionSuggestPanel({
    required this.state,
    required this.highlightedIndex,
    required this.onHighlight,
    required this.onSelect,
    required this.onKey,
  });

  final MentionSuggestState state;
  final int highlightedIndex;
  final void Function(int index) onHighlight;
  final void Function(String username) onSelect;
  final void Function(KeyEvent event) onKey;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Focus(
      // #129: autofocus=false - overlay tidak mencuri fokus dari TextField.
      onKeyEvent: (node, event) {
        onKey(event);
        return KeyEventResult.handled;
      },
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          decoration: BoxDecoration(
            color: theme.colors.card,
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: state.isLoading && state.items.isEmpty
              ? Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      const FCircularProgress(size: .xs),
                      const Gap(8),
                      Flexible(
                        child: Text(
                          AppLocalizations.of(context).commentMentionSearching,
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    final isHighlighted = index == highlightedIndex;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(item.username),
                      onTapDown: (_) => onHighlight(index),
                      child: Container(
                        color: isHighlighted
                            ? theme.colors.muted
                            : Colors.transparent,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 11,
                                backgroundImage: item.avatarUrl != null
                                    ? NetworkImage(item.avatarUrl!)
                                    : null,
                                child: item.avatarUrl == null
                                    ? Text(
                                        item.username.isNotEmpty
                                            ? item.username[0].toUpperCase()
                                            : '?',
                                        style: theme.typography.body.xs,
                                      )
                                    : null,
                              ),
                              const Gap(8),
                              Expanded(
                                child: Text(
                                  '@${item.username}',
                                  style: theme.typography.body.md.copyWith(
                                    // Sengaja lebih berat + primary supaya beda
                                    // jelas dari displayName (sering terlihat
                                    // sama bila font hanya w400–w600).
                                    fontWeight: FontWeight.w800,
                                    color: theme.colors.primary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (item.displayName != null &&
                                  item.displayName!.trim().isNotEmpty)
                                Flexible(
                                  child: Text(
                                    item.displayName!,
                                    style: theme.typography.body.xs.copyWith(
                                      color: theme.colors.mutedForeground,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

/// Sisip username terpilih ke [controller] pada token aktif.
void insertIntoComposer(
  TextEditingController controller,
  String username,
) {
  final selection = controller.selection;
  final cursor = selection.isValid && selection.baseOffset >= 0
      ? selection.baseOffset
      : controller.text.length;
  final result = insertMention(controller.text, cursor, username);
  controller
    ..text = result.text
    ..selection = TextSelection.collapsed(offset: result.cursor);
}
