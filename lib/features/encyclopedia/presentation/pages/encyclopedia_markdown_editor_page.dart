import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../../../shared/widgets/markdown/app_markdown_strings.dart';
import '../../../../shared/widgets/markdown/app_markdown_uploader.dart';
import '../../../../shared/widgets/markdown/app_markdown_view.dart';

/// Wrapper editor Markdown untuk usulan ensiklopedia (upload purpose=encyclopedia).
class EncyclopediaMarkdownEditorPage extends ConsumerWidget {
  const EncyclopediaMarkdownEditorPage({
    super.key,
    this.initialMarkdown = '',
    this.onChanged,
  });

  final String initialMarkdown;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uploader = ref.watch(appMarkdownImageUploaderProvider(l10n));
    return MarkdownEditorPage(
      initialMarkdown: initialMarkdown,
      onChanged: onChanged,
      title: l10n.mdEditorTitle,
      strings: appMarkdownStrings(l10n),
      onPickAndUploadImage: uploader.buildPickAndUpload(
        purpose: 'encyclopedia',
      ),
      previewBuilder: (_, md) => AppMarkdownView(data: md),
      editorWrapper: (_, child) => KeyboardDismissExclusion(child: child),
    );
  }
}
