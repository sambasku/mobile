import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../dictionary_router.dart';
import '../providers/letter_words_providers.dart';

/// Strip shortcut huruf a-z (browse lemma).
///
/// Pakai [onLetterSelected] di halaman `/words`; tanpa callback navigasi
/// ke `/words?letter=` (kompatibel tautan `/huruf/` lewat redirect).
class AlphabetLetterStrip extends StatelessWidget {
  const AlphabetLetterStrip({
    super.key,
    this.activeLetter,
    this.onLetterSelected,
  });

  /// Huruf aktif (a-z). Null = semua huruf.
  final String? activeLetter;

  /// Dipanggil saat chip dipilih. Jika null, buka `/words?letter=`.
  final ValueChanged<String>? onLetterSelected;

  static const double _chipSize = 34;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final l in kAlphabetLetters.split(''))
          _LetterChip(
            letter: l,
            size: _chipSize,
            selected: l == activeLetter,
            theme: theme,
            onPress: () {
              final onSelect = onLetterSelected;
              if (onSelect != null) {
                onSelect(l);
                return;
              }
              final path = Uri(
                path: DictionaryRouter.list.path,
                queryParameters: {'letter': l},
              ).toString();
              context.push(path);
            },
          ),
      ],
    );
  }
}

class _LetterChip extends StatelessWidget {
  const _LetterChip({
    required this.letter,
    required this.size,
    required this.selected,
    required this.theme,
    required this.onPress,
  });

  final String letter;
  final double size;
  final bool selected;
  final FThemeData theme;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? theme.colors.primary : theme.colors.background;
    final fg = selected
        ? theme.colors.primaryForeground
        : theme.colors.foreground;
    final border = selected ? theme.colors.primary : theme.colors.border;

    final radius = BorderRadius.circular(8);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPress,
        borderRadius: radius,
        child: Ink(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: border),
          ),
          child: Center(
            child: Text(
              letter.toUpperCase(),
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}