import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Batas judul sama dengan API (`snapshotSchema` dan op `tree`).
const bejelujorTreeTitleMaxLength = 120;

/// Sheet ganti nama silsilah. Mengembalikan judul yang sudah dipangkas, atau
/// null kalau dibatalkan.
Future<String?> showBejelujorRenameTreeSheet(
  BuildContext context, {
  required String initialTitle,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _RenameTreeSheet(initialTitle: initialTitle),
  );
}

class _RenameTreeSheet extends StatefulWidget {
  const _RenameTreeSheet({required this.initialTitle});

  final String initialTitle;

  @override
  State<_RenameTreeSheet> createState() => _RenameTreeSheetState();
}

class _RenameTreeSheetState extends State<_RenameTreeSheet> {
  late final TextEditingController _ctrl = TextEditingController(
    text: widget.initialTitle,
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final title = _ctrl.text.trim();
    final tooLong = title.length > bejelujorTreeTitleMaxLength;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bejelujorRenameTreeTitle,
              style: theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(12),
            FTextField(
              control: FTextFieldControl.managed(
                controller: _ctrl,
                onChange: (_) => setState(() {}),
              ),
              hint: l10n.bejelujorTreeTitleHint,
            ),
            if (tooLong) ...[
              const Gap(6),
              Text(
                l10n.bejelujorRenameTreeTooLong,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.destructive,
                ),
              ),
            ],
            const Gap(12),
            FButton(
              onPress: title.isEmpty || tooLong
                  ? null
                  : () => Navigator.pop(context, title),
              child: Text(l10n.bejelujorRenameTreeSave),
            ),
          ],
        ),
      ),
    );
  }
}
