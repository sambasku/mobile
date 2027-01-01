import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Sheet verifikator: sunting teks jawaban lalu promote.
/// Return teks terkirim, atau null bila batal.
Future<String?> showJinyePromoteAskAnswerSheet(
  BuildContext context, {
  required String currentBody,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: _PromoteAskAnswerSheet(currentBody: currentBody),
      );
    },
  );
}

class _PromoteAskAnswerSheet extends StatefulWidget {
  const _PromoteAskAnswerSheet({required this.currentBody});

  final String currentBody;

  @override
  State<_PromoteAskAnswerSheet> createState() => _PromoteAskAnswerSheetState();
}

class _PromoteAskAnswerSheetState extends State<_PromoteAskAnswerSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.currentBody);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final text = _ctrl.text.trim();
    final canSubmit = text.isNotEmpty;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.jinyeAskAnswerPromoteTitle,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            FTextField(
              control: FTextFieldControl.managed(
                controller: _ctrl,
                onChange: (_) => setState(() {}),
              ),
              hint: l10n.jinyeAskAnswerHint,
              maxLines: 4,
            ),
            const SizedBox(height: 8),
            FButton(
              onPress: canSubmit ? () => Navigator.pop(context, text) : null,
              child: Text(l10n.jinyeAskAnswerPromoteCta),
            ),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => Navigator.pop(context),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    );
  }
}
