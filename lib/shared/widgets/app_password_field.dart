import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'interaction_motion.dart';

/// Password field yang tidak menyalakan `obscureText`.
///
/// Flutter Android menambah `FLAG_SECURE` saat `obscureText` true, jadi
/// scrcpy merekam jendela hitam. Huruf ditutup `•` lewat [TextEditingController.buildTextSpan].
/// Tombol mata hanya menukar tampilan. Nilai [controller] tetap teks asli.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    this.enabled = true,
    this.label,
    this.hint,
    this.error,
    this.textInputAction = TextInputAction.next,
    this.onSubmit,
    this.autofillHints = const [AutofillHints.password],
  });

  final TextEditingController controller;
  final bool enabled;
  final Widget? label;
  final String? hint;
  final Widget? error;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmit;
  final Iterable<String> autofillHints;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  late _MirrorController _mirror;
  var _revealed = false;

  @override
  void initState() {
    super.initState();
    _mirror = _MirrorController(widget.controller);
  }

  @override
  void didUpdateWidget(AppPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    _mirror.dispose();
    _mirror = _MirrorController(widget.controller)..revealed = _revealed;
  }

  @override
  void dispose() {
    _mirror.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _revealed = !_revealed;
      _mirror.revealed = _revealed;
      _mirror.refreshMask();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FTextField(
      control: .managed(controller: _mirror),
      enabled: widget.enabled,
      label: widget.label,
      hint: widget.hint,
      error: widget.error == null || MediaQuery.disableAnimationsOf(context)
          ? widget.error
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.pop,
              child: widget.error,
              builder: (_, t, child) => Transform.translate(
                offset: Offset(4 * (1 - t) * math.sin(4 * math.pi * t), 0),
                child: child,
              ),
            ),
      textInputAction: widget.textInputAction,
      onSubmit: widget.onSubmit,
      obscureText: false,
      autocorrect: false,
      enableSuggestions: false,
      enableInteractiveSelection: _revealed,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: widget.autofillHints,
      suffixBuilder: (context, style, variants) {
        final localizations = FLocalizations.of(context) ?? FDefaultLocalizations();
        final disabled = variants.contains(FTextFieldVariant.disabled);
        return Padding(
          padding: style.obscureButtonPadding,
          child: FButton.icon(
            style: style.obscureButtonStyle,
            onPress: disabled ? null : _toggle,
            child: _revealed
                ? context.theme.icons.eyeClosed(
                    context,
                    semanticsLabel: localizations.passwordFieldObscureTextButtonSemanticsLabel,
                  )
                : context.theme.icons.eye(
                    context,
                    semanticsLabel: localizations.passwordFieldUnobscureTextButtonSemanticsLabel,
                  ),
          ),
        );
      },
    );
  }
}

class _MirrorController extends TextEditingController {
  _MirrorController(this.source) : super.fromValue(source.value) {
    source.addListener(_fromSource);
  }

  final TextEditingController source;
  var revealed = false;
  var _syncing = false;

  void _fromSource() {
    if (_syncing) return;
    if (value == source.value) return;
    _syncing = true;
    value = source.value;
    _syncing = false;
  }

  void refreshMask() {
    notifyListeners();
  }

  @override
  set value(TextEditingValue newValue) {
    super.value = newValue;
    if (_syncing) return;
    if (source.value == newValue) return;
    _syncing = true;
    source.value = newValue;
    _syncing = false;
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (revealed) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(text: '•' * text.length, style: style);
  }

  @override
  void dispose() {
    source.removeListener(_fromSource);
    super.dispose();
  }
}
