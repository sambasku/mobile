import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show showModalBottomSheet;

import '../../../l10n/app_localizations.dart';

/// Hasil sheet gambar: simpan alt, ganti file, atau hapus.
sealed class MarkdownImageSheetResult {
  const MarkdownImageSheetResult();
}

class MarkdownImageSheetSaveAlt extends MarkdownImageSheetResult {
  const MarkdownImageSheetSaveAlt(this.alt);
  final String alt;
}

class MarkdownImageSheetReplace extends MarkdownImageSheetResult {
  const MarkdownImageSheetReplace();
}

class MarkdownImageSheetRemove extends MarkdownImageSheetResult {
  const MarkdownImageSheetRemove();
}

Future<MarkdownImageSheetResult?> showMarkdownImageSheet(
  BuildContext context, {
  required String initialAlt,
  required String url,
}) {
  return showModalBottomSheet<MarkdownImageSheetResult>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _MarkdownImageSheet(
      initialAlt: initialAlt,
      url: url,
    ),
  );
}

class _MarkdownImageSheet extends StatefulWidget {
  const _MarkdownImageSheet({
    required this.initialAlt,
    required this.url,
  });

  final String initialAlt;
  final String url;

  @override
  State<_MarkdownImageSheet> createState() => _MarkdownImageSheetState();
}

class _MarkdownImageSheetState extends State<_MarkdownImageSheet> {
  late final TextEditingController _alt;

  @override
  void initState() {
    super.initState();
    _alt = TextEditingController(text: widget.initialAlt);
  }

  @override
  void dispose() {
    _alt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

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
                l10n.mdEditorImageEditTitle,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.url,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(controller: _alt),
                label: Text(l10n.mdEditorImageAltLabel),
                hint: l10n.mdEditorImageAlt,
              ),
              const SizedBox(height: 16),
              FButton(
                onPress: () => Navigator.pop(
                  context,
                  MarkdownImageSheetSaveAlt(_alt.text),
                ),
                child: Text(l10n.mdEditorImageSaveAlt),
              ),
              const SizedBox(height: 8),
              FButton(
                variant: .outline,
                onPress: () => Navigator.pop(
                  context,
                  const MarkdownImageSheetReplace(),
                ),
                child: Text(l10n.mdEditorImageReplace),
              ),
              const SizedBox(height: 8),
              FButton(
                variant: .destructive,
                onPress: () => Navigator.pop(
                  context,
                  const MarkdownImageSheetRemove(),
                ),
                child: Text(l10n.mdEditorImageRemove),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
