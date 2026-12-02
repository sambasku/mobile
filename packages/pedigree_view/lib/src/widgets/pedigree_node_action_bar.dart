import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Tooltip;

import '../theme/pedigree_view_theme.dart';

/// Satu tombol ikon di toolbar node terpilih.
class PedigreeNodeAction {
  const PedigreeNodeAction({
    required this.icon,
    required this.semanticsLabel,
    required this.onPress,
    this.destructive = false,
    this.visible = true,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onPress;
  final bool destructive;
  final bool visible;
}

/// Bar aksi horizontal di atas avatar.
class PedigreeNodeActionBar extends StatelessWidget {
  const PedigreeNodeActionBar({
    super.key,
    required this.theme,
    required this.actions,
    this.gap = 3,
  });

  final PedigreeViewTheme theme;
  final List<PedigreeNodeAction> actions;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final visible = actions.where((a) => a.visible).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final action in visible)
          _PedigreeNodeIconAction(
            theme: theme,
            icon: action.icon,
            tooltip: action.semanticsLabel,
            onPress: action.onPress,
            destructive: action.destructive,
          ),
      ],
    );
  }
}

class _PedigreeNodeIconAction extends StatefulWidget {
  const _PedigreeNodeIconAction({
    required this.theme,
    required this.icon,
    required this.tooltip,
    required this.onPress,
    this.destructive = false,
  });

  final PedigreeViewTheme theme;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPress;
  final bool destructive;

  @override
  State<_PedigreeNodeIconAction> createState() =>
      _PedigreeNodeIconActionState();
}

class _PedigreeNodeIconActionState extends State<_PedigreeNodeIconAction> {
  static const _size = 20.0;
  static const _slop = 18.0;

  Offset? _down;

  @override
  Widget build(BuildContext context) {
    final fg = widget.destructive
        ? widget.theme.destructive
        : widget.theme.foreground;

    return Semantics(
      button: true,
      label: widget.tooltip,
      child: Tooltip(
        message: widget.tooltip,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) => _down = event.localPosition,
          onPointerCancel: (_) => _down = null,
          onPointerUp: (event) {
            final down = _down;
            _down = null;
            if (down == null) return;
            if ((event.localPosition - down).distance > _slop) return;
            widget.onPress();
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: widget.theme.background.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: widget.theme.border.withValues(alpha: 0.75),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 2,
                  offset: Offset(0, 1),
                ),
              ],
            ),
            child: SizedBox(
              width: _size,
              height: _size,
              child: Center(child: Icon(widget.icon, size: 13, color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}
