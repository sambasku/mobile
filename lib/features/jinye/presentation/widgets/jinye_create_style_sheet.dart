import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/hsv_color_picker.dart';
import '../../domain/jinye_canvas_colors.dart';
import '../../domain/jinye_hex_color.dart';

enum _JinyeStyleColorTarget { canvas, text }

class JinyeCreateStyleResult {
  const JinyeCreateStyleResult({
    required this.canvasHex,
    required this.textHex,
  });

  final String canvasHex;
  final String textHex;
}

/// Sheet: latar + teks, preset dan picker HSV bebas.
Future<JinyeCreateStyleResult?> showJinyeCreateStyleSheet(
  BuildContext context, {
  required String canvasHex,
  required String textHex,
}) {
  return showModalBottomSheet<JinyeCreateStyleResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => _JinyeCreateStyleSheetBody(
      initialCanvasHex: canvasHex,
      initialTextHex: textHex,
    ),
  );
}

class _JinyeCreateStyleSheetBody extends HookWidget {
  const _JinyeCreateStyleSheetBody({
    required this.initialCanvasHex,
    required this.initialTextHex,
  });

  final String initialCanvasHex;
  final String initialTextHex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final target = useState(_JinyeStyleColorTarget.canvas);
    final canvasHex = useState(
      JinyeHexColor.normalize(initialCanvasHex) ??
          JinyeCanvasColors.defaultHex,
    );
    final textHex = useState(
      JinyeHexColor.normalize(initialTextHex) ?? '#FFFFFF',
    );

    final editingCanvas = target.value == _JinyeStyleColorTarget.canvas;
    final activeHex = editingCanvas ? canvasHex.value : textHex.value;
    final activeColor = JinyeHexColor.toColor(
      activeHex,
      fallback: editingCanvas ? Colors.black : Colors.white,
    );

    void setActive(Color color) {
      final hex = JinyeHexColor.toHex(color);
      if (editingCanvas) {
        canvasHex.value = hex;
      } else {
        textHex.value = hex;
      }
    }

    final presetHexes = editingCanvas
        ? JinyeCanvasColors.values
        : <String>[
            '#FFFFFF',
            '#000000',
            '#FACC15',
            '#F87171',
            '#60A5FA',
          ];

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.jinyeCreateStyleSheetTitle,
            style: theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(8),
          // Chip FBadge - sama pola filter feed / BejelujorSelectChips.
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _JinyeStyleColorTarget.values.length,
              separatorBuilder: (_, _) => const Gap(6),
              itemBuilder: (context, i) {
                final option = _JinyeStyleColorTarget.values[i];
                final selected = option == target.value;
                final label = option == _JinyeStyleColorTarget.canvas
                    ? l10n.jinyeCreateColorTabCanvas
                    : l10n.jinyeCreateColorTabText;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => target.value = option,
                  child: FBadge(
                    variant: selected
                        ? FBadgeVariant.primary
                        : FBadgeVariant.secondary,
                    child: Text(label),
                  ),
                );
              },
            ),
          ),
          const Gap(8),
          SizedBox(
            height: 30,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: presetHexes.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final hex = presetHexes[index];
                final selected = editingCanvas
                    ? canvasHex.value == hex
                    : textHex.value == hex;
                return _MiniSwatch(
                  color: JinyeHexColor.toColor(
                    hex,
                    fallback: Colors.black,
                  ),
                  selected: selected,
                  onTap: () {
                    if (editingCanvas) {
                      canvasHex.value = hex;
                    } else {
                      textHex.value = hex;
                    }
                  },
                );
              },
            ),
          ),
          const Gap(8),
          HsvColorPicker(
            color: activeColor,
            onChanged: setActive,
            compact: true,
            planeHeight: 96,
            areaSemanticsLabel: l10n.stickerTextColorPickerArea,
            hueSemanticsLabel: l10n.stickerTextColorPickerHue,
          ),
          const Gap(10),
          FButton(
            onPress: () => Navigator.of(context).pop(
              JinyeCreateStyleResult(
                canvasHex: canvasHex.value,
                textHex: textHex.value,
              ),
            ),
            child: Text(l10n.jinyeCreateStyleSheetDone),
          ),
        ],
      ),
    );
  }
}

class _MiniSwatch extends StatelessWidget {
  const _MiniSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  static const _size = 28.0;

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? context.theme.colors.primary
                : context.theme.colors.border,
            width: selected ? 2.5 : 1,
          ),
        ),
      ),
    );
  }
}