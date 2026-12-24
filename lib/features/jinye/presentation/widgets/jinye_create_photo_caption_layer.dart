import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/jinye_hex_color.dart';

/// Caption di atas foto: TextField selalu di pohon (supaya requestFocus jalan).
class JinyeCreatePhotoCaptionLayer extends StatelessWidget {
  const JinyeCreatePhotoCaptionLayer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.textColorHex,
    required this.maxLength,
    required this.enabled,
    required this.bodyCountWarnAt,
    required this.countMutedColor,
    required this.destructiveColor,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String textColorHex;
  final int maxLength;
  final bool enabled;
  final int bodyCountWarnAt;
  final Color countMutedColor;
  final Color destructiveColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final textColor = JinyeHexColor.toColor(textColorHex);
    final bodyStyle = theme.typography.body.md.copyWith(
      color: textColor,
      height: 1.35,
      fontWeight: FontWeight.w600,
      // Tanpa blurRadius: blur teks digambar ulang tiap ketikan dan bikin
      // lag di HP kelas bawah. Kontras sudah dari scrim gradien di bawah.
      shadows: const [Shadow(color: Color(0x99000000), offset: Offset(0, 1))],
    );

    TextStyle countStyleFor(int bodyLength) =>
        theme.typography.body.xs3.copyWith(
          color: bodyLength >= bodyCountWarnAt
              ? destructiveColor
              : countMutedColor,
        );

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0),
              Colors.black.withValues(alpha: 0.5),
              Colors.black.withValues(alpha: 0.82),
            ],
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Material(
              type: MaterialType.transparency,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  TextField(
                    controller: controller,
                    focusNode: focusNode,
                    maxLines: 6,
                    minLines: 2,
                    maxLength: maxLength,
                    enabled: enabled,
                    textAlign: TextAlign.center,
                    style: bodyStyle,
                    cursorColor: textColor,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      isDense: true,
                      counterText: '',
                      border: InputBorder.none,
                      filled: false,
                      hintText: l10n.jinyeCreatePhotoCaptionHint,
                      hintMaxLines: 2,
                      hintStyle: bodyStyle.copyWith(
                        color: textColor.withValues(alpha: 0.65),
                        fontWeight: FontWeight.w500,
                      ),
                      contentPadding: const EdgeInsets.fromLTRB(4, 6, 4, 22),
                    ),
                  ),
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final bodyLength = controller.text.characters.length;
                      return PositionedDirectional(
                        end: 0,
                        bottom: 0,
                        child: IgnorePointer(
                          child: Text(
                            l10n.jinyeCreateBodyCharCount(
                              bodyLength,
                              maxLength,
                            ),
                            style: countStyleFor(bodyLength),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
