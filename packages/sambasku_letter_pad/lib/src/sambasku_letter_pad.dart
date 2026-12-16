import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

const _row1 = 'QWERTYUIOP';
const _row2 = 'ASDFGHJKL';
const _row3 = 'ZXCVBNM';
const _maxKeysPerRow = 10;
const _keyGap = 4.0;
const _keyMinHeight = 44.0;
const _keyFontSize = 20.0;
const _keyIconSize = 24.0;

/// Wordle-style key tint after evaluated guesses. Priority: correct > present > absent.
enum LetterPadKeyState { idle, correct, present, absent }

/// Compact outline key. Touch [FButton].sm defaults to minWidth 40 + horizontal
/// padding 12, which overflows 10-key rows.
const _compactKeyStyle = FButtonStyleDelta.delta(
  contentStyle: FButtonContentStyleDelta.delta(
    padding: EdgeInsetsGeometryDelta.value(
      EdgeInsets.symmetric(horizontal: 2, vertical: 10),
    ),
    constraints: BoxConstraints(minWidth: 0, minHeight: _keyMinHeight),
  ),
);

const _correctFill = Color(0xFF6AAA64);
const _presentFill = Color(0xFFC9B458);
const _absentFillLight = Color(0xFF787C7E);
const _absentFillDark = Color(0xFF3A3A3C);

/// Border tombol hapus: merah destructive sedikit lebih gelap dari isi tombol.
Color _destructiveBorder(BuildContext context) {
  final hsl = HSLColor.fromColor(context.theme.colors.destructive);
  return hsl.withLightness((hsl.lightness - 0.15).clamp(0.0, 1.0)).toColor();
}

class SambaskuLetterPad extends StatelessWidget {
  const SambaskuLetterPad({
    super.key,
    required this.onLetter,
    required this.onBackspace,
    this.onSubmit,
    this.enabled = true,
    this.canBackspace = true,
    this.haptic = true,
    this.submitLabel,
    this.helpLabel,
    this.onHelp,
    this.backspaceSemanticsLabel,
    this.keyStates = const {},
  });

  final ValueChanged<String> onLetter;
  final VoidCallback onBackspace;
  final VoidCallback? onSubmit;
  final bool enabled;

  /// When false, hapus disabled (typical: draft kosong).
  final bool canBackspace;

  /// Light impact haptic on letter / hapus / kirim press.
  final bool haptic;
  final String? submitLabel;

  /// Tombol bantuan di samping submit; tampil bila [helpLabel] dan [onHelp] ada.
  final String? helpLabel;
  final VoidCallback? onHelp;
  final String? backspaceSemanticsLabel;

  /// Best-known state per uppercase letter (`A`–`Z`).
  final Map<String, LetterPadKeyState> keyStates;

  void _tapHaptic() {
    if (haptic) {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final keyWidth =
              (constraints.maxWidth - _keyGap * (_maxKeysPerRow - 1)) /
              _maxKeysPerRow;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LetterRow(
                letters: _row1,
                keyWidth: keyWidth,
                enabled: enabled,
                keyStates: keyStates,
                onLetter: onLetter,
                onHaptic: _tapHaptic,
              ),
              const Gap(6),
              _LetterRow(
                letters: _row2,
                keyWidth: keyWidth,
                enabled: enabled,
                keyStates: keyStates,
                onLetter: onLetter,
                onHaptic: _tapHaptic,
              ),
              const Gap(6),
              _BottomLetterRow(
                letters: _row3,
                keyWidth: keyWidth,
                enabled: enabled,
                canBackspace: canBackspace,
                keyStates: keyStates,
                onLetter: onLetter,
                onBackspace: onBackspace,
                onHaptic: _tapHaptic,
                backspaceSemanticsLabel: backspaceSemanticsLabel,
              ),
              const Gap(6),
              Row(
                children: [
                  if (helpLabel != null && onHelp != null) ...[
                    FButton(
                      variant: .outline,
                      mainAxisSize: .min,
                      onPress: () {
                        _tapHaptic();
                        onHelp!();
                      },
                      child: Text(helpLabel!),
                    ),
                    const Gap(_keyGap * 2),
                  ],
                  Expanded(
                    child: FButton(
                      onPress: enabled && onSubmit != null
                          ? () {
                              _tapHaptic();
                              onSubmit!();
                            }
                          : null,
                      child: Text(submitLabel ?? ''),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LetterRow extends StatelessWidget {
  const _LetterRow({
    required this.letters,
    required this.keyWidth,
    required this.enabled,
    required this.keyStates,
    required this.onLetter,
    required this.onHaptic,
  });

  final String letters;
  final double keyWidth;
  final bool enabled;
  final Map<String, LetterPadKeyState> keyStates;
  final ValueChanged<String> onLetter;
  final VoidCallback onHaptic;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < letters.length; i++) ...[
          if (i > 0) const Gap(_keyGap),
          SizedBox(
            width: keyWidth,
            child: _LetterKey(
              letter: letters[i],
              enabled: enabled,
              state: keyStates[letters[i]] ?? LetterPadKeyState.idle,
              onLetter: onLetter,
              onHaptic: onHaptic,
            ),
          ),
        ],
      ],
    );
  }
}

/// Gboard-style row 3: left spacer + letters + backspace (spacer/backspace 1.5x).
class _BottomLetterRow extends StatelessWidget {
  const _BottomLetterRow({
    required this.letters,
    required this.keyWidth,
    required this.enabled,
    required this.canBackspace,
    required this.keyStates,
    required this.onLetter,
    required this.onBackspace,
    required this.onHaptic,
    this.backspaceSemanticsLabel,
  });

  final String letters;
  final double keyWidth;
  final bool enabled;
  final bool canBackspace;
  final Map<String, LetterPadKeyState> keyStates;
  final ValueChanged<String> onLetter;
  final VoidCallback onBackspace;
  final VoidCallback onHaptic;
  final String? backspaceSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    // Gboard: spacer + hapus 1.5x huruf; +gap/2 agar baris 3 selebar baris 1.
    final wideWidth = keyWidth * 1.5 + _keyGap / 2;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: wideWidth),
        const Gap(_keyGap),
        for (var i = 0; i < letters.length; i++) ...[
          if (i > 0) const Gap(_keyGap),
          SizedBox(
            width: keyWidth,
            child: _LetterKey(
              letter: letters[i],
              enabled: enabled,
              state: keyStates[letters[i]] ?? LetterPadKeyState.idle,
              onLetter: onLetter,
              onHaptic: onHaptic,
            ),
          ),
        ],
        const Gap(_keyGap),
        SizedBox(
          width: wideWidth,
          child: _HoldBackspaceKey(
            enabled: enabled && canBackspace,
            semanticsLabel: backspaceSemanticsLabel,
            onBackspace: onBackspace,
            onHaptic: onHaptic,
          ),
        ),
      ],
    );
  }
}

class _LetterKey extends StatelessWidget {
  const _LetterKey({
    required this.letter,
    required this.enabled,
    required this.state,
    required this.onLetter,
    required this.onHaptic,
  });

  final String letter;
  final bool enabled;
  final LetterPadKeyState state;
  final ValueChanged<String> onLetter;
  final VoidCallback onHaptic;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final dark = theme.colors.brightness == Brightness.dark;

    final Color? fill = switch (state) {
      LetterPadKeyState.idle => null,
      LetterPadKeyState.correct => _correctFill,
      LetterPadKeyState.present => _presentFill,
      LetterPadKeyState.absent => dark ? _absentFillDark : _absentFillLight,
    };

    if (fill == null) {
      return FButton(
        variant: .outline,
        size: .sm,
        mainAxisSize: .min,
        style: _compactKeyStyle,
        onPress: enabled
            ? () {
                onHaptic();
                onLetter(letter);
              }
            : null,
        child: Text(
          letter,
          style: const TextStyle(
            fontSize: _keyFontSize,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return FTappable(
      onPress: enabled
          ? () {
              onHaptic();
              onLetter(letter);
            }
          : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: _keyMinHeight),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          letter,
          style: theme.typography.body.sm.copyWith(
            color: const Color(0xFFFFFFFF),
            fontSize: _keyFontSize,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Hapus: tap sekali + tahan untuk hapus berulang (Gboard).
class _HoldBackspaceKey extends StatefulWidget {
  const _HoldBackspaceKey({
    required this.enabled,
    required this.onBackspace,
    required this.onHaptic,
    this.semanticsLabel,
  });

  final bool enabled;
  final VoidCallback onBackspace;
  final VoidCallback onHaptic;
  final String? semanticsLabel;

  @override
  State<_HoldBackspaceKey> createState() => _HoldBackspaceKeyState();
}

class _HoldBackspaceKeyState extends State<_HoldBackspaceKey> {
  Timer? _delay;
  Timer? _repeat;

  void _fire() {
    if (!widget.enabled) return;
    widget.onHaptic();
    widget.onBackspace();
  }

  void _startHold() {
    if (!widget.enabled) return;
    _fire();
    _delay?.cancel();
    _repeat?.cancel();
    _delay = Timer(const Duration(milliseconds: 400), () {
      _repeat = Timer.periodic(const Duration(milliseconds: 50), (_) {
        if (!widget.enabled) {
          _stopHold();
          return;
        }
        widget.onBackspace();
      });
    });
  }

  void _stopHold() {
    _delay?.cancel();
    _repeat?.cancel();
    _delay = null;
    _repeat = null;
  }

  @override
  void didUpdateWidget(covariant _HoldBackspaceKey oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) _stopHold();
  }

  @override
  void dispose() {
    _stopHold();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel,
      button: true,
      enabled: widget.enabled,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: widget.enabled ? (_) => _startHold() : null,
        onPointerUp: (_) => _stopHold(),
        onPointerCancel: (_) => _stopHold(),
        child: IgnorePointer(
          // Foreground: border digambar di atas tombol, tidak menambah tinggi baris.
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(
                color: _destructiveBorder(context),
                width: 1.5,
              ),
              borderRadius: context.theme.style.borderRadius.md,
            ),
            child: FButton(
              variant: .destructive,
              size: .sm,
              mainAxisSize: .min,
              style: _compactKeyStyle,
              // Visual only; [Listener] owns tap + hold-repeat.
              onPress: widget.enabled ? () {} : null,
              child: const Icon(FLucideIcons.delete, size: _keyIconSize),
            ),
          ),
        ),
      ),
    );
  }
}
