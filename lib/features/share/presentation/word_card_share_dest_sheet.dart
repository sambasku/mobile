import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../tujuman/domain/tujuman_share.dart';

/// Tujuan share kartu lemma (pola Tujuman #488).
enum WordCardShareTarget { linimasa, jinye, system }

Future<WordCardShareTarget?> showWordCardShareDestSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<WordCardShareTarget>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                l10n.wordCardShareSheetTitle,
                style: sheetContext.theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            FTileGroup(
              children: [
                FTile(
                  prefix: const Icon(FLucideIcons.send),
                  title: Text(l10n.tujumanShareFeed),
                  subtitle: Text(l10n.wordCardShareTargetLinimasaSubtitle),
                  onPress: () => Navigator.pop(
                    sheetContext,
                    WordCardShareTarget.linimasa,
                  ),
                ),
                FTile(
                  prefix: const Icon(FLucideIcons.messageCircle),
                  title: Text(l10n.tujumanShareTargetJinye),
                  subtitle: Text(l10n.wordCardShareTargetJinyeSubtitle),
                  onPress: () =>
                      Navigator.pop(sheetContext, WordCardShareTarget.jinye),
                ),
                FTile(
                  prefix: const Icon(FLucideIcons.share2),
                  title: Text(l10n.tujumanShareTargetSystem),
                  subtitle: Text(l10n.tujumanShareTargetSystemSubtitle),
                  onPress: () =>
                      Navigator.pop(sheetContext, WordCardShareTarget.system),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<String?> showWordCardShareConfirmSheet(
  BuildContext context, {
  required WordCardShareTarget target,
  required String templatePreview,
  required int captionMax,
}) {
  return showModalBottomSheet<String?>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => _WordCardShareConfirmSheet(
      target: target,
      templatePreview: templatePreview,
      captionMax: captionMax,
    ),
  );
}

class _WordCardShareConfirmSheet extends StatefulWidget {
  const _WordCardShareConfirmSheet({
    required this.target,
    required this.templatePreview,
    required this.captionMax,
  });

  final WordCardShareTarget target;
  final String templatePreview;
  final int captionMax;

  @override
  State<_WordCardShareConfirmSheet> createState() =>
      _WordCardShareConfirmSheetState();
}

class _WordCardShareConfirmSheetState extends State<_WordCardShareConfirmSheet> {
  late final TextEditingController _captionCtrl;
  var _captionTooLong = false;

  @override
  void initState() {
    super.initState();
    _captionCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  void _onSend() {
    final trimmed = _captionCtrl.text.trim();
    if (trimmed.length > widget.captionMax) {
      setState(() => _captionTooLong = true);
      return;
    }
    Navigator.pop(context, trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final canEditCaption = widget.captionMax > 0;

    final title = switch (widget.target) {
      WordCardShareTarget.linimasa => l10n.wordCardShareConfirmLinimasaTitle,
      WordCardShareTarget.jinye => l10n.wordCardShareConfirmJinyeTitle,
      WordCardShareTarget.system => l10n.wordCardShareConfirmSystemTitle,
    };
    final body = switch (widget.target) {
      WordCardShareTarget.linimasa => l10n.wordCardShareConfirmLinimasaBody,
      WordCardShareTarget.jinye => l10n.wordCardShareConfirmJinyeBody,
      WordCardShareTarget.system => l10n.wordCardShareConfirmSystemBody,
    };

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(6),
            Text(
              body,
              style: theme.typography.body.sm,
            ),
            if (widget.templatePreview.isNotEmpty) ...[
              const Gap(12),
              Text(
                l10n.tujumanShareTemplateLabel,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(2),
              Text(
                widget.templatePreview,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
            if (canEditCaption) ...[
              const Gap(12),
              FTextField(
                control: FTextFieldControl.managed(
                  controller: _captionCtrl,
                  onChange: (_) {
                    if (_captionTooLong) {
                      setState(() => _captionTooLong = false);
                    }
                  },
                ),
                hint: l10n.tujumanShareCaptionHint,
                maxLines: 3,
                maxLength: widget.captionMax,
              ),
              if (_captionTooLong)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    l10n.tujumanShareCaptionTooLong,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.destructive,
                    ),
                  ),
                ),
            ],
            const Gap(12),
            FButton(
              onPress: _onSend,
              child: Text(l10n.tujumanShareConfirmSend),
            ),
            const Gap(6),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => Navigator.pop(context, null),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    );
  }
}

int wordCardShareCaptionMax(WordCardShareTarget target, String template) {
  return target == WordCardShareTarget.jinye
      ? (kJinyeBodyMax - template.length - 2).clamp(0, kJinyeBodyMax)
      : kTujumanShareCaptionMax;
}