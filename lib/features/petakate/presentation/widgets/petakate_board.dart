import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/petakate_models.dart';
import 'petakate_tile_row.dart';

/// Grid Wordle 6×N: history berwarna, draft di baris aktif, sisa kosong.
class PetakateBoard extends StatelessWidget {
  const PetakateBoard({
    super.key,
    required this.letterCount,
    required this.guesses,
    required this.controller,
    required this.focusNode,
    required this.semanticsLabel,
    this.finished = false,
    this.shake = false,
    this.enabled = true,
    this.onSubmit,
  });

  final int letterCount;
  final List<PetakateGuess> guesses;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String semanticsLabel;
  final bool finished;
  final bool shake;
  final bool enabled;
  final VoidCallback? onSubmit;

  static final _letterFilter = FilteringTextInputFormatter.allow(
    RegExp(r'[A-Za-z\u00C0-\u024F\u02BC\u0027-]'),
  );

  void _ensureKeyboard() {
    if (!enabled || finished) return;
    if (focusNode.hasFocus) {
      // Fokus masih ada setelah user tutup keyboard - paksa IME muncul lagi.
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final draftIndex =
        !finished && guesses.length < kPetakateMaxGuesses ? guesses.length : -1;
    final canType = enabled && !finished;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = letterCount >= 7 ? 4.0 : 6.0;
        final usable = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 24;
        // Jangan clamp min: tile harus selalu muat di lebar tersedia.
        final rawTile = (usable - gap * (letterCount - 1)) / letterCount;
        final tile = rawTile > 52 ? 52.0 : rawTile;

        return Semantics(
          label: semanticsLabel,
          textField: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: canType ? _ensureKeyboard : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) {
                    final draft = controller.text;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < kPetakateMaxGuesses; i++) ...[
                          if (i > 0) Gap(gap),
                          _buildRow(
                            index: i,
                            draftIndex: draftIndex,
                            draft: draft,
                            tileSize: tile,
                            spacing: gap,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                // TextField transparan overlapping grid: tap = fokus field sungguhan
                // (bukan Offstage), supaya IME bisa dibuka ulang setelah dismiss.
                // Material transparan: TextField butuh ancestor Material di pohon Forui.
                Positioned.fill(
                  child: IgnorePointer(
                    ignoring: !canType,
                    child: Opacity(
                      opacity: 0,
                      child: Material(
                        type: MaterialType.transparency,
                        child: TextField(
                          controller: controller,
                          focusNode: focusNode,
                          enabled: canType,
                          autofocus: canType,
                          autocorrect: false,
                          enableSuggestions: false,
                          enableIMEPersonalizedLearning: false,
                          showCursor: false,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.done,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(letterCount),
                            _letterFilter,
                            _UpperCaseFormatter(),
                          ],
                          onTap: _ensureKeyboard,
                          onSubmitted: canType ? (_) => onSubmit?.call() : null,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                          ),
                          style: const TextStyle(
                            color: Color(0x00000000),
                            fontSize: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow({
    required int index,
    required int draftIndex,
    required String draft,
    required double tileSize,
    required double spacing,
  }) {
    if (index < guesses.length) {
      final g = guesses[index];
      return PetakateTileRow(
        kind: PetakateRowKind.evaluated,
        letterCount: letterCount,
        letters: g.guess,
        tiles: g.tiles,
        tileSize: tileSize,
        spacing: spacing,
      );
    }
    if (index == draftIndex) {
      return PetakateTileRow(
        kind: PetakateRowKind.draft,
        letterCount: letterCount,
        letters: draft,
        shake: shake,
        tileSize: tileSize,
        spacing: spacing,
      );
    }
    return PetakateTileRow(
      kind: PetakateRowKind.empty,
      letterCount: letterCount,
      tileSize: tileSize,
      spacing: spacing,
    );
  }
}

class _UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final up = newValue.text.toUpperCase();
    if (up == newValue.text) return newValue;
    return TextEditingValue(
      text: up,
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}
