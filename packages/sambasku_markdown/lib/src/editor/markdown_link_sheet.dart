import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show TextInputAction, showModalBottomSheet;

import '../config/markdown_editor_strings.dart';
import '../syntax/https_url.dart';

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

Future<MarkdownLinkSheetResult?> showMarkdownLinkEditSheet(
  BuildContext context, {
  String initialLabel = '',
  String initialUrl = '',
  bool editing = false,
  SambaskuMarkdownStrings strings = const SambaskuMarkdownStrings(),
}) {
  return showModalBottomSheet<MarkdownLinkSheetResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _MarkdownLinkSheet(
      initialLabel: initialLabel,
      initialUrl: initialUrl,
      editing: editing,
      strings: strings,
    ),
  );
}

class _MarkdownLinkSheet extends StatefulWidget {
  const _MarkdownLinkSheet({
    required this.initialLabel,
    required this.initialUrl,
    required this.editing,
    required this.strings,
  });

  final String initialLabel;
  final String initialUrl;
  final bool editing;
  final SambaskuMarkdownStrings strings;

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

  Future<void> _pasteUrl() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty) {
      showFToast(
        context: context,
        title: Text(widget.strings.commonClipboardEmpty),
      );
      return;
    }
    final normalized = normalizeHttpsUrl(text) ?? text;
    _url
      ..text = normalized
      ..selection = TextSelection.collapsed(offset: normalized.length);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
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
                widget.editing ? s.editorLinkEditTitle : s.editorLinkSheetTitle,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(controller: _label),
                label: Text(s.editorLinkLabel),
                hint: s.editorLinkLabelHint,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(
                  controller: _url,
                  onChange: (_) => setState(() {}),
                ),
                label: Text(s.editorLinkUrl),
                hint: s.editorLinkUrlHint,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
                autofocus: !widget.editing,
                autocorrect: false,
                error: showInvalid ? Text(s.editorLinkInvalid) : null,
                onSubmit: (_) => _submit(),
                suffixBuilder: (context, style, variants) {
                  final disabled = variants.contains(FTextFieldVariant.disabled);
                  return Padding(
                    padding: style.clearButtonPadding,
                    child: FButton.icon(
                      style: style.clearButtonStyle,
                      onPress: disabled ? null : _pasteUrl,
                      child: Icon(
                        FLucideIcons.clipboardPaste,
                        semanticLabel: s.commonPaste,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              FButton(
                onPress: canSave ? _submit : null,
                child: Text(
                  widget.editing ? s.editorLinkSave : s.editorLinkInsert,
                ),
              ),
              if (widget.editing) ...[
                const SizedBox(height: 8),
                FButton(
                  variant: .destructive,
                  onPress: () =>
                      Navigator.pop(context, const MarkdownLinkSheetRemove()),
                  child: Text(s.editorLinkRemove),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
