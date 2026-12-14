import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

const _row1 = 'QWERTYUIOP';
const _row2 = 'ASDFGHJKL';
const _row3 = 'ZXCVBNM';

class SambaskuLetterPad extends StatelessWidget {
  const SambaskuLetterPad({
    super.key,
    required this.onLetter,
    required this.onBackspace,
    this.onSubmit,
    this.enabled = true,
    this.submitLabel,
    this.backspaceSemanticsLabel,
  });

  final ValueChanged<String> onLetter;
  final VoidCallback onBackspace;
  final VoidCallback? onSubmit;
  final bool enabled;
  final String? submitLabel;
  final String? backspaceSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LetterRow(letters: _row1, enabled: enabled, onLetter: onLetter),
          const Gap(6),
          _LetterRow(letters: _row2, enabled: enabled, onLetter: onLetter),
          const Gap(6),
          _LetterRow(letters: _row3, enabled: enabled, onLetter: onLetter),
          const Gap(6),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: backspaceSemanticsLabel,
                  button: true,
                  child: FButton(
                    variant: .secondary,
                    onPress: enabled ? onBackspace : null,
                    prefix: const Icon(FLucideIcons.delete),
                    child: const SizedBox.shrink(),
                  ),
                ),
              ),
              const Gap(8),
              Expanded(
                flex: 2,
                child: FButton(
                  onPress: enabled && onSubmit != null
                      ? () => onSubmit!()
                      : null,
                  child: Text(submitLabel ?? ''),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LetterRow extends StatelessWidget {
  const _LetterRow({
    required this.letters,
    required this.enabled,
    required this.onLetter,
  });

  final String letters;
  final bool enabled;
  final ValueChanged<String> onLetter;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < letters.length; i++) ...[
          if (i > 0) const Gap(4),
          Expanded(
            child: _LetterKey(
              letter: letters[i],
              enabled: enabled,
              onLetter: onLetter,
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact outline key (~29dp wide on 360dp phones). Touch [FButton].sm defaults
/// to minWidth 40 + horizontal padding 12, which overflows 10-key rows.
class _LetterKey extends StatelessWidget {
  const _LetterKey({
    required this.letter,
    required this.enabled,
    required this.onLetter,
  });

  final String letter;
  final bool enabled;
  final ValueChanged<String> onLetter;

  static const _compactKeyStyle = FButtonStyleDelta.delta(
    contentStyle: FButtonContentStyleDelta.delta(
      padding: EdgeInsetsGeometryDelta.value(
        EdgeInsets.symmetric(horizontal: 2, vertical: 12),
      ),
      constraints: BoxConstraints(minWidth: 0, minHeight: 40),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return FButton(
      variant: .outline,
      size: .sm,
      mainAxisSize: .min,
      style: _compactKeyStyle,
      onPress: enabled ? () => onLetter(letter) : null,
      child: Text(letter),
    );
  }
}
