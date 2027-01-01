import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/small_button.dart';
import '../../domain/jinye_models.dart';

/// Lead di atas lemma. Nama penanya tidak ditulis: sudah ada di baris penulis.
String? jinyeAskPromptText(AppLocalizations l10n, {required String? askLemma}) {
  final lemma = askLemma?.trim() ?? '';
  if (lemma.isEmpty) return null;
  return l10n.jinyeAskPrompt;
}

/// Pratinjau ketik: belum ada, atau sudah ada plus makna terverifikasi.
class JinyeAskLemmaPreview extends StatelessWidget {
  const JinyeAskLemmaPreview({super.key, required this.preview});

  final JinyeAskPreview? preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final style = theme.typography.body.xs.copyWith(
      color: Colors.white,
      height: 1.35,
      shadows: const [Shadow(color: Color(0x99000000), blurRadius: 8)],
    );
    if (preview == null) {
      return const Align(
        alignment: Alignment.center,
        child: FCircularProgress(size: .sm),
      );
    }
    if (preview!.lemma.isEmpty) return const SizedBox.shrink();
    final meanings = preview!.meanings.take(3).toList();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          preview!.found
              ? l10n.jinyeAskPreviewFound
              : l10n.jinyeAskPreviewMissing,
          textAlign: TextAlign.center,
          style: style.copyWith(fontWeight: FontWeight.w700),
        ),
        for (final meaning in meanings)
          Text(
            meaning,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
      ],
    );
  }
}

/// Lemma tanya di tengah canvas (pola quote Instagram Stories).
class JinyeAskCenterQuote extends StatelessWidget {
  const JinyeAskCenterQuote({
    super.key,
    required this.lemma,
    this.onCanvas = false,
    this.textColor,
    this.horizontalPadding = 28,
  });

  final String lemma;
  final bool onCanvas;
  final Color? textColor;

  /// Story full-bleed pakai 28. Kartu detail lebih rapat.
  final double horizontalPadding;

  /// Kutip tipografi supaya lemma terbaca sebagai kutipan.
  static String quoted(String lemma) => '\u201C$lemma\u201D';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final fg = textColor ?? (onCanvas ? Colors.white : theme.colors.foreground);
    final muted = (textColor ?? fg).withValues(alpha: onCanvas ? 0.72 : 0.65);
    final prompt =
        jinyeAskPromptText(l10n, askLemma: lemma) ?? l10n.jinyeAskQuestion;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lead dulu, lemma di bawah - hindari lemma dobel di satu kartu.
          Text(
            prompt,
            textAlign: TextAlign.center,
            style: theme.typography.body.xs.copyWith(
              color: muted,
              fontStyle: FontStyle.italic,
              height: 1.3,
              shadows: onCanvas
                  ? const [Shadow(color: Color(0x99000000), blurRadius: 8)]
                  : null,
            ),
          ),
          const Gap(8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              quoted(lemma),
              textAlign: TextAlign.center,
              maxLines: 1,
              style: theme.typography.display.xl3.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
                height: 1.1,
                shadows: onCanvas
                    ? const [Shadow(color: Color(0x99000000), blurRadius: 10)]
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lebar field compose = lebar glyph yang terlihat.
///
/// ponytail: [TextPainter], bukan [IntrinsicWidth]. Intrinsic width
/// [TextField] selalu max parent, jadi kutip diam di tepi. Upgrade path:
/// lebar caret dari [RenderEditable] kalau glyph + IME butuh lebih rapat.
double jinyeAskComposeFieldWidth({
  required String text,
  required String hint,
  required TextStyle textStyle,
  required TextStyle hintStyle,
  required TextDirection textDirection,
  required TextScaler textScaler,
}) {
  final empty = text.isEmpty;
  final sample = empty ? hint : text;
  final painter = TextPainter(
    text: TextSpan(
      text: sample.isEmpty ? '\u200B' : sample,
      style: empty ? hintStyle : textStyle,
    ),
    textDirection: textDirection,
    textScaler: textScaler,
    maxLines: 1,
  )..layout();
  // contentPadding horizontal 2+2, caret 2, slack subpixel.
  return painter.width + 10;
}

/// Compose Ask: prompt + kutip visual di sekitar field (kutip tidak ikut API).
class JinyeAskComposeOverlay extends StatelessWidget {
  const JinyeAskComposeOverlay({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.textColor,
    required this.enabled,
    required this.maxLength,
    required this.countStyleForLength,
    required this.hint,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Color textColor;
  final bool enabled;
  final int maxLength;
  final TextStyle Function(int bodyLength) countStyleForLength;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final muted = textColor.withValues(alpha: 0.72);
    final quoteStyle = theme.typography.display.xl3.copyWith(
      color: textColor,
      fontWeight: FontWeight.w700,
      height: 1.1,
    );
    final hintStyle = quoteStyle.copyWith(
      color: textColor.withValues(alpha: 0.45),
      fontWeight: FontWeight.w500,
    );

    final textField = TextField(
      controller: controller,
      focusNode: focusNode,
      maxLines: 1,
      maxLength: maxLength,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[\r\n]'))],
      textAlign: TextAlign.center,
      enabled: enabled,
      style: quoteStyle,
      cursorColor: textColor,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        isDense: true,
        counterText: '',
        border: InputBorder.none,
        filled: false,
        hintText: hint,
        hintStyle: hintStyle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.jinyeAskPrompt,
            textAlign: TextAlign.center,
            style: theme.typography.body.xs.copyWith(
              color: muted,
              fontStyle: FontStyle.italic,
              height: 1.3,
            ),
          ),
          const Gap(8),
          Material(
            type: MaterialType.transparency,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, child) {
                    final fieldWidth = jinyeAskComposeFieldWidth(
                      text: controller.text,
                      hint: hint,
                      textStyle: quoteStyle,
                      hintStyle: hintStyle,
                      textDirection: Directionality.of(context),
                      textScaler: MediaQuery.textScalerOf(context),
                    );
                    return FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text('\u201C', style: quoteStyle),
                          SizedBox(width: fieldWidth, child: child),
                          Text('\u201D', style: quoteStyle),
                        ],
                      ),
                    );
                  },
                  child: textField,
                ),
                ListenableBuilder(
                  listenable: Listenable.merge([focusNode, controller]),
                  builder: (context, _) {
                    if (!focusNode.hasFocus) {
                      return const SizedBox.shrink();
                    }
                    final bodyLength = controller.text.characters.length;
                    return PositionedDirectional(
                      end: 0,
                      bottom: -18,
                      child: IgnorePointer(
                        child: Semantics(
                          label: l10n.jinyeCreateBodyCharCount(
                            bodyLength,
                            maxLength,
                          ),
                          child: Text(
                            l10n.jinyeCreateBodyCharCount(
                              bodyLength,
                              maxLength,
                            ),
                            style: countStyleForLength(bodyLength),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Jawaban tanya arti (+ opsional lemma kecil bila [showHero]).
/// Di story, hero ada di [JinyeAskCenterQuote]; footer pakai [showHero]: false.
class JinyeAskCard extends StatelessWidget {
  const JinyeAskCard({
    super.key,
    required this.lemma,
    required this.answers,
    this.onCanvas = false,
    this.showHero = true,
    this.canPromote = false,
    this.onPromote,
  });

  final String lemma;
  final List<JinyeAskAnswer> answers;
  final bool onCanvas;
  final bool showHero;
  final bool canPromote;
  final ValueChanged<JinyeAskAnswer>? onPromote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final fg = onCanvas ? Colors.white : theme.colors.foreground;
    final muted = onCanvas
        ? Colors.white.withValues(alpha: 0.72)
        : theme.colors.mutedForeground;
    final shown = answers.take(5).toList();

    if (!showHero && shown.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showHero) ...[
          JinyeAskCenterQuote(lemma: lemma, onCanvas: onCanvas),
          if (shown.isNotEmpty) const Gap(12),
        ],
        for (final answer in shown) ...[
          _AnswerLine(
            answer: answer,
            fg: fg,
            muted: muted,
            pending: l10n.jinyeAskAnswerPending,
            verified: l10n.jinyeAskAnswerVerified,
            rejected: l10n.jinyeAskAnswerRejected,
            promoteLabel: l10n.jinyeAskAnswerPromoteAction,
            onPromote:
                canPromote &&
                    onPromote != null &&
                    !answer.verified &&
                    !answer.rejected
                ? () => onPromote!(answer)
                : null,
          ),
          const Gap(6),
        ],
      ],
    );
  }
}

class _AnswerLine extends StatelessWidget {
  const _AnswerLine({
    required this.answer,
    required this.fg,
    required this.muted,
    required this.pending,
    required this.verified,
    required this.rejected,
    required this.promoteLabel,
    this.onPromote,
  });

  final JinyeAskAnswer answer;
  final Color fg;
  final Color muted;
  final String pending;
  final String verified;
  final String rejected;
  final String promoteLabel;
  final VoidCallback? onPromote;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final status = answer.rejected
        ? rejected
        : answer.verified
        ? verified
        : pending;
    final name = answer.label;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: answer.wordId.isEmpty
                ? null
                : () => context.push('/words/${answer.wordId}'),
            child: Text.rich(
              TextSpan(
                style: theme.typography.body.xs.copyWith(
                  color: fg,
                  height: 1.35,
                ),
                children: [
                  if (name.isNotEmpty)
                    TextSpan(
                      text: '$name: ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  TextSpan(text: answer.body),
                  TextSpan(
                    text: ' - $status',
                    style: TextStyle(color: muted),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onPromote != null) ...[
          const Gap(6),
          SmallButton(label: promoteLabel, onPress: onPromote),
        ],
      ],
    );
  }
}
