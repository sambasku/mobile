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

/// Baris Cara main / cari / kirim di layar sempit (360dp) - minWidth bawaan
/// outline touch bikin overflow kalau tiga tombol sekaligus.
const _compactActionStyle = FButtonStyleDelta.delta(
  contentStyle: FButtonContentStyleDelta.delta(
    padding: EdgeInsetsGeometryDelta.value(
      EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    constraints: BoxConstraints(minWidth: 0, minHeight: 36),
  ),
  iconContentStyle: FButtonIconContentStyleDelta.delta(
    constraints: BoxConstraints(minWidth: 36, minHeight: 36),
    padding: EdgeInsetsGeometryDelta.value(EdgeInsets.all(8)),
  ),
);

const _correctFill = Color(0xFF6AAA64);
const _presentFill = Color(0xFFC9B458);
const _absentFillLight = Color(0xFF787C7E);
const _absentFillDark = Color(0xFF3A3A3C);

/// Cegah antrean getar saat ketik cepat (Android bisa terasa lag).
const _letterHapticMinGapMs = 28;

int _lastLetterHapticMs = 0;

void _throttledLetterHaptic(bool enabled) {
  if (!enabled) return;
  final now = DateTime.now().millisecondsSinceEpoch;
  if (now - _lastLetterHapticMs < _letterHapticMinGapMs) return;
  _lastLetterHapticMs = now;
  HapticFeedback.selectionClick();
}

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
    this.draftController,
    this.haptic = true,
    this.submitLabel,
    this.helpLabel,
    this.onHelp,
    this.searchLabel,
    this.onSearch,
    this.searchSemanticsLabel,
    this.backspaceSemanticsLabel,
    this.keyStates = const {},
  });

  final ValueChanged<String> onLetter;
  final VoidCallback onBackspace;
  final VoidCallback? onSubmit;
  final bool enabled;

  /// When false, hapus disabled (typical: draft kosong).
  ///
  /// Diabaikan bila [draftController] di-set; tombol hapus baca draft dari sana
  /// tanpa rebuild baris huruf.
  final bool canBackspace;

  /// Draft tebakan aktif. Hanya tombol hapus yang listen perubahan teks.
  final TextEditingController? draftController;

  /// Ringan pada huruf/hapus; impact pada kirim/bantu.
  final bool haptic;
  final String? submitLabel;

  /// Tombol bantuan di samping submit; tampil bila [helpLabel] dan [onHelp] ada.
  final String? helpLabel;
  final VoidCallback? onHelp;

  /// Tombol cari kamus di antara help dan submit (mis. Tujuman latihan).
  final String? searchLabel;
  final VoidCallback? onSearch;
  final String? searchSemanticsLabel;
  final String? backspaceSemanticsLabel;

  /// Best-known state per uppercase letter (`A`–`Z`).
  final Map<String, LetterPadKeyState> keyStates;

  void _letterHaptic() => _throttledLetterHaptic(haptic);

  void _actionHaptic() {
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
              RepaintBoundary(
                child: _LetterRow(
                  letters: _row1,
                  keyWidth: keyWidth,
                  enabled: enabled,
                  keyStates: keyStates,
                  onLetter: onLetter,
                  onHaptic: _letterHaptic,
                ),
              ),
              const Gap(6),
              RepaintBoundary(
                child: _LetterRow(
                  letters: _row2,
                  keyWidth: keyWidth,
                  enabled: enabled,
                  keyStates: keyStates,
                  onLetter: onLetter,
                  onHaptic: _letterHaptic,
                ),
              ),
              const Gap(6),
              _BottomLetterRow(
                letters: _row3,
                keyWidth: keyWidth,
                enabled: enabled,
                canBackspace: canBackspace,
                draftController: draftController,
                keyStates: keyStates,
                onLetter: onLetter,
                onBackspace: onBackspace,
                onHaptic: _letterHaptic,
                backspaceSemanticsLabel: backspaceSemanticsLabel,
              ),
              const Gap(6),
              _PadActionBar(
                maxWidth: constraints.maxWidth,
                enabled: enabled,
                submitLabel: submitLabel,
                onSubmit: onSubmit,
                helpLabel: helpLabel,
                onHelp: onHelp,
                searchLabel: searchLabel,
                onSearch: onSearch,
                searchSemanticsLabel: searchSemanticsLabel,
                onActionHaptic: _actionHaptic,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Satu baris help+cari+kirim overflow di ~360dp; dua baris kalau ketiganya ada.
const _padActionStackMaxWidth = 400.0;

class _PadActionBar extends StatelessWidget {
  const _PadActionBar({
    required this.maxWidth,
    required this.enabled,
    required this.onActionHaptic,
    this.submitLabel,
    this.onSubmit,
    this.helpLabel,
    this.onHelp,
    this.searchLabel,
    this.onSearch,
    this.searchSemanticsLabel,
  });

  final double maxWidth;
  final bool enabled;
  final VoidCallback onActionHaptic;
  final String? submitLabel;
  final VoidCallback? onSubmit;
  final String? helpLabel;
  final VoidCallback? onHelp;
  final String? searchLabel;
  final VoidCallback? onSearch;
  final String? searchSemanticsLabel;

  bool get _hasHelp => helpLabel != null && onHelp != null;
  bool get _hasSearch => onSearch != null;

  Widget _helpButton(BuildContext context) {
    return FButton(
      style: _compactActionStyle,
      variant: .outline,
      mainAxisSize: .min,
      onPress: () {
        onActionHaptic();
        onHelp!();
      },
      child: Text(
        helpLabel!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _searchButton(BuildContext context) {
    return Semantics(
      label: searchSemanticsLabel ?? searchLabel,
      button: true,
      child: FButton(
        style: _compactActionStyle,
        variant: .outline,
        mainAxisSize: .min,
        onPress: () {
          onActionHaptic();
          onSearch!();
        },
        child: searchLabel != null
            ? Text(
                searchLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : const Icon(FLucideIcons.search, size: 18),
      ),
    );
  }

  Widget _submitButton(BuildContext context, {required bool fullWidth}) {
    final button = FButton(
      style: _compactActionStyle,
      onPress: enabled && onSubmit != null
          ? () {
              onActionHaptic();
              onSubmit!();
            }
          : null,
      child: Text(
        submitLabel ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
    );
    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }

  @override
  Widget build(BuildContext context) {
    final stackActions =
        _hasHelp && _hasSearch && maxWidth < _padActionStackMaxWidth;

    if (stackActions && onSubmit != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _submitButton(context, fullWidth: true),
          const Gap(6),
          Row(
            children: [
              _helpButton(context),
              const Gap(_keyGap * 2),
              _searchButton(context),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        if (_hasHelp) ...[
          _helpButton(context),
          const Gap(_keyGap * 2),
        ],
        if (_hasSearch) ...[
          _searchButton(context),
          const Gap(_keyGap * 2),
        ],
        if (onSubmit != null)
          Expanded(child: _submitButton(context, fullWidth: false)),
      ],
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
    this.draftController,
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
  final TextEditingController? draftController;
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
          child: _DraftAwareBackspace(
            enabled: enabled,
            canBackspace: canBackspace,
            draftController: draftController,
            semanticsLabel: backspaceSemanticsLabel,
            onBackspace: onBackspace,
            onHaptic: onHaptic,
          ),
        ),
      ],
    );
  }
}

class _DraftAwareBackspace extends StatelessWidget {
  const _DraftAwareBackspace({
    required this.enabled,
    required this.canBackspace,
    required this.draftController,
    required this.onBackspace,
    required this.onHaptic,
    this.semanticsLabel,
  });

  final bool enabled;
  final bool canBackspace;
  final TextEditingController? draftController;
  final VoidCallback onBackspace;
  final VoidCallback onHaptic;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final controller = draftController;
    if (controller == null) {
      return _HoldBackspaceKey(
        enabled: enabled && canBackspace,
        semanticsLabel: semanticsLabel,
        onBackspace: onBackspace,
        onHaptic: onHaptic,
      );
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return _HoldBackspaceKey(
          enabled: enabled && controller.text.isNotEmpty,
          semanticsLabel: semanticsLabel,
          onBackspace: onBackspace,
          onHaptic: onHaptic,
        );
      },
    );
  }
}

class _LetterKey extends StatefulWidget {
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
  State<_LetterKey> createState() => _LetterKeyState();
}

class _LetterKeyState extends State<_LetterKey> {
  bool _pointerDown = false;

  void _onPointerDown(PointerDownEvent event) {
    if (!widget.enabled || _pointerDown) return;
    _pointerDown = true;
    widget.onHaptic();
    widget.onLetter(widget.letter);
  }

  void _onPointerUp(PointerEvent event) {
    _pointerDown = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final dark = theme.colors.brightness == Brightness.dark;
    final enabled = widget.enabled;

    final Color? fill = switch (widget.state) {
      LetterPadKeyState.idle => null,
      LetterPadKeyState.correct => _correctFill,
      LetterPadKeyState.present => _presentFill,
      LetterPadKeyState.absent => dark ? _absentFillDark : _absentFillLight,
    };

    final visual = fill == null
        ? FButton(
            variant: .outline,
            size: .sm,
            mainAxisSize: .min,
            style: _compactKeyStyle,
            onPress: enabled ? () {} : null,
            child: Text(
              widget.letter,
              style: const TextStyle(
                fontSize: _keyFontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        : Container(
            constraints: const BoxConstraints(minHeight: _keyMinHeight),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              widget.letter,
              style: theme.typography.body.sm.copyWith(
                color: const Color(0xFFFFFFFF),
                fontSize: _keyFontSize,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          );

    if (!enabled) return visual;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onPointerDown,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerUp,
      child: IgnorePointer(child: visual),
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
  bool _holding = false;

  void _fire() {
    if (!widget.enabled) return;
    widget.onHaptic();
    widget.onBackspace();
  }

  void _startHold() {
    if (!widget.enabled || _holding) return;
    _holding = true;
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
    _holding = false;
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
