import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../config/markdown_editor_strings.dart';
import '../syntax/strip_markdown.dart';

/// Trigger form standar untuk input Markdown (berbasis `FTileGroup` + `FTile`).
///
/// Menampilkan label, ringkasan teks hasil [stripMarkdownToPlainText] (maks 2
/// baris) atau placeholder kosong, dan membuka editor saat ditekan.
class MarkdownFieldTile extends StatelessWidget {
  const MarkdownFieldTile({
    super.key,
    required this.label,
    required this.value,
    required this.onPress,
    this.placeholder,
    this.description,
    this.errorText,
    this.enabled = true,
    this.maxPreviewChars = 140,
    this.strings = const SambaskuMarkdownStrings(),
  });

  final String label;
  final String value;
  final VoidCallback? onPress;
  final String? placeholder;
  final String? description;
  final String? errorText;
  final bool enabled;
  final int maxPreviewChars;
  final SambaskuMarkdownStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final plain = stripMarkdownToPlainText(value);
    final isEmpty = plain.isEmpty;
    final snippet = plain.length > maxPreviewChars
        ? '${plain.substring(0, maxPreviewChars)}...'
        : plain;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            label,
            style: theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w500,
              color: errorText != null
                  ? theme.colors.destructive
                  : theme.colors.foreground,
            ),
          ),
        ),
        FTileGroup(
          children: [
            FTile(
              prefix: Icon(
                isEmpty ? FLucideIcons.filePenLine : FLucideIcons.fileText,
                size: 18,
                color: isEmpty
                    ? theme.colors.mutedForeground
                    : theme.colors.foreground,
              ),
              title: Text(
                isEmpty ? (placeholder ?? strings.fieldEmptyHint) : snippet,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.sm.copyWith(
                  color: isEmpty
                      ? theme.colors.mutedForeground
                      : theme.colors.foreground,
                ),
              ),
              suffix: Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
              onPress: enabled ? onPress : null,
            ),
          ],
        ),
        if (errorText != null && errorText!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              errorText!,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.destructive,
              ),
            ),
          )
        else if (description != null && description!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              description!,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}
