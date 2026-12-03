import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

/// Strip tipis untuk edit/hapus inline Markdown (link, gambar, tabel).
class MarkdownInlineEditBar extends StatelessWidget {
  const MarkdownInlineEditBar({
    super.key,
    required this.icon,
    required this.summary,
    required this.editLabel,
    required this.onEdit,
    this.removeLabel,
    this.onRemove,
    this.enabled = true,
  });

  final IconData icon;
  final String summary;
  final String editLabel;
  final VoidCallback onEdit;
  final String? removeLabel;
  final VoidCallback? onRemove;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colors.border),
        ),
        color: theme.colors.background,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 2, 2, 2),
        child: Row(
          children: [
            Icon(icon, size: 12, color: theme.colors.mutedForeground),
            const Gap(4),
            Expanded(
              child: Text(
                summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
            FButton.icon(
              variant: .ghost,
              onPress: enabled ? onEdit : null,
              child: Icon(
                FLucideIcons.pencil,
                size: 14,
                semanticLabel: editLabel,
              ),
            ),
            if (onRemove != null)
              FButton.icon(
                variant: .ghost,
                onPress: enabled ? onRemove : null,
                child: Icon(
                  FLucideIcons.trash2,
                  size: 14,
                  semanticLabel: removeLabel,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
