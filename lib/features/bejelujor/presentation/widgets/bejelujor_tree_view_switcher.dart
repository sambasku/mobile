import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Ganti tampilan Silsilah / Anggota Keluarga (melayang pojok kanan bawah).
class BejelujorTreeViewSwitcher extends StatelessWidget {
  const BejelujorTreeViewSwitcher({
    super.key,
    required this.onPressSearch,
    required this.canvasSelected,
    required this.onSelectCanvas,
    required this.onSelectList,
    required this.searchSemanticsLabel,
    required this.canvasSemanticsLabel,
    required this.listSemanticsLabel,
  });

  final VoidCallback onPressSearch;
  final bool canvasSelected;
  final VoidCallback onSelectCanvas;
  final VoidCallback onSelectList;
  final String searchSemanticsLabel;
  final String canvasSemanticsLabel;
  final String listSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colors.border.withValues(alpha: 0.65)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ViewIconButton(
              icon: FLucideIcons.search,
              selected: false,
              semanticsLabel: searchSemanticsLabel,
              onPress: onPressSearch,
            ),
            const Gap(2),
            _ViewIconButton(
              icon: FLucideIcons.network,
              selected: canvasSelected,
              semanticsLabel: canvasSemanticsLabel,
              onPress: onSelectCanvas,
            ),
            const Gap(2),
            _ViewIconButton(
              icon: FLucideIcons.users,
              selected: !canvasSelected,
              semanticsLabel: listSemanticsLabel,
              onPress: onSelectList,
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewIconButton extends StatelessWidget {
  const _ViewIconButton({
    required this.icon,
    required this.selected,
    required this.semanticsLabel,
    required this.onPress,
  });

  final IconData icon;
  final bool selected;
  final String semanticsLabel;
  final VoidCallback onPress;

  static const _size = 34.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final fg = selected ? theme.colors.primary : theme.colors.foreground;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticsLabel,
      child: Tooltip(
        message: semanticsLabel,
        child: FTappable(
          onPress: onPress,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected
                  ? theme.colors.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              border: selected
                  ? Border.all(
                      color: theme.colors.primary.withValues(alpha: 0.35),
                    )
                  : null,
            ),
            child: SizedBox(
              width: _size,
              height: _size,
              child: Center(child: Icon(icon, size: 17, color: fg)),
            ),
          ),
        ),
      ),
    );
  }
}
