import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show TextInputAction, showModalBottomSheet;

import '../../../core/utils/https_url.dart';
import '../../../l10n/app_localizations.dart';
import '../pasteable_url_field.dart';

/// Hasil sheet tautan: simpan atribut, atau hapus span.
sealed class MarkdownLinkSheetResult {
  const MarkdownLinkSheetResult();
}

class MarkdownLinkSheetSave extends MarkdownLinkSheetResult {
  const MarkdownLinkSheetSave({required this.label, required this.url});
  final String label;
  final String url;
}

class MarkdownLinkSheetRemove extends MarkdownLinkSheetResult {
  const MarkdownLinkSheetRemove();
}

Future<MarkdownLinkSheetResult?> showMarkdownLinkSheet(
  BuildContext context, {
  String initialLabel = '',
  String initialUrl = '',
  bool editing = false,
}) {
  return showModalBottomSheet<MarkdownLinkSheetResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _MarkdownLinkSheet(
      initialLabel: initialLabel,
      initialUrl: initialUrl,
      editing: editing,
    ),
  );
}

class _MarkdownLinkSheet extends StatefulWidget {
  const _MarkdownLinkSheet({
    required this.initialLabel,
    required this.initialUrl,
    required this.editing,
  });

  final String initialLabel;
  final String initialUrl;
  final bool editing;

  @override
  State<_MarkdownLinkSheet> createState() => _MarkdownLinkSheetState();
}

class _MarkdownLinkSheetState extends State<_MarkdownLinkSheet> {
  late final TextEditingController _label;
  late final TextEditingController _url;

  @override
  void initState() {
    super.initState();
    _label = TextEditingController(text: widget.initialLabel.trim());
    _url = TextEditingController(text: widget.initialUrl.trim());
  }

  @override
  void dispose() {
    _label.dispose();
    _url.dispose();
    super.dispose();
  }

  void _submit() {
    final normalized = normalizeHttpsUrl(_url.text);
    if (normalized == null) return;
    Navigator.pop(
      context,
      MarkdownLinkSheetSave(label: _label.text, url: normalized),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final url = _url.text.trim();
    final canSave = normalizeHttpsUrl(url) != null;
    final showInvalid = url.isNotEmpty && !canSave;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.editing
                    ? l10n.mdEditorLinkEditTitle
                    : l10n.mdEditorLinkSheetTitle,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(controller: _label),
                label: Text(l10n.mdEditorLinkLabel),
                hint: l10n.mdEditorLinkLabelHint,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              PasteableUrlField(
                controller: _url,
                onChanged: (_) => setState(() {}),
                label: Text(l10n.mdEditorLinkUrl),
                hint: l10n.mdEditorLinkUrlHint,
                textInputAction: TextInputAction.done,
                autofocus: !widget.editing,
                autocorrect: false,
                error: showInvalid ? Text(l10n.mdEditorLinkInvalid) : null,
                onSubmit: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              FButton(
                onPress: canSave ? _submit : null,
                child: Text(
                  widget.editing
                      ? l10n.mdEditorLinkSave
                      : l10n.mdEditorLinkInsert,
                ),
              ),
              if (widget.editing) ...[
                const SizedBox(height: 8),
                FButton(
                  variant: .destructive,
                  onPress: () =>
                      Navigator.pop(context, const MarkdownLinkSheetRemove()),
                  child: Text(l10n.mdEditorLinkRemove),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
