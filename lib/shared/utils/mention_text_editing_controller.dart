import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/thread_message.dart';

/// [TextEditingController] yang me-bold `@username` saat mengetik / setelah
/// insert mention (pola sama dengan [buildThreadMentionTextSpan] di feed).
///
/// Saat IME composing aktif, jatuh ke span bawaan supaya underline compose
/// tidak rusak.
class MentionTextEditingController extends TextEditingController {
  MentionTextEditingController({super.text});

  MentionTextEditingController.fromValue(super.value) : super.fromValue();

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    if (withComposing && value.isComposingRangeValid) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }

    final base = style ?? const TextStyle();
    // Hormati alpha style field (Jinye create: alpha 0 saat unfocus supaya
    // preview yang tampil). Primary jangan timpa jadi opaque = teks dobel.
    final baseColor = base.color;
    final primary = FTheme.of(context).colors.primary;
    final mentionColor = baseColor == null
        ? primary
        : primary.withValues(alpha: baseColor.a);
    final mentionStyle = base.copyWith(
      fontWeight: FontWeight.w800,
      color: mentionColor,
    );

    return buildThreadMentionTextSpan(
      text,
      baseStyle: base,
      mentionStyle: mentionStyle,
      hashtagStyle: mentionStyle,
    );
  }
}
