import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../config/markdown_editor_strings.dart';

/// Toolbar format Markdown (undo/redo, bold/italic/strike, heading, list,
/// table, quote, code, hr, tautan, gambar, preview).
class MarkdownToolbar extends StatelessWidget {
  const MarkdownToolbar({
    super.key,
    required this.previewing,
    required this.uploading,
    required this.canUndo,
    required this.canRedo,
    required this.onPreserveSelection,
    required this.onUndo,
    required this.onRedo,
    required this.onBold,
    required this.onItalic,
    required this.onStrike,
    required this.onHeading,
    required this.onList,
    required this.onTable,
    required this.onQuote,
    required this.onCode,
    required this.onHr,
    required this.onLink,
    required this.onImage,
    required this.onTogglePreview,
    this.imageEnabled = true,
    this.formattingEnabled = true,
    this.showUndo = true,
    this.showRedo = true,
    this.showBold = true,
    this.showItalic = true,
    this.showStrike = true,
    this.showHeading = true,
    this.showList = true,
    this.showTable = true,
    this.showQuote = true,
    this.showCode = true,
    this.showHr = true,
    this.showLink = true,
    this.showImage = true,
    this.showPreview = true,
    this.trailingTools,
    this.strings = const SambaskuMarkdownStrings(),
  });

  final bool previewing;
  final bool uploading;
  final bool canUndo;
  final bool canRedo;
  final VoidCallback onPreserveSelection;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onBold;
  final VoidCallback onItalic;
  final VoidCallback onStrike;
  final VoidCallback onHeading;
  final VoidCallback onList;
  final VoidCallback onTable;
  final VoidCallback onQuote;
  final VoidCallback onCode;
  final VoidCallback onHr;
  final VoidCallback onLink;
  final VoidCallback onImage;
  final VoidCallback onTogglePreview;
  final bool imageEnabled;

  /// Kalau false: sembunyikan tombol format (bold..link/gambar).
  /// Undo/redo + preview tetap ada.
  final bool formattingEnabled;
  final bool showUndo;
  final bool showRedo;
  final bool showBold;
  final bool showItalic;
  final bool showStrike;
  final bool showHeading;
  final bool showList;
  final bool showTable;
  final bool showQuote;
  final bool showCode;
  final bool showHr;
  final bool showLink;
  final bool showImage;
  final bool showPreview;

  /// Widget tambahan setelah blok format, sebelum tombol pratinjau.
  final List<Widget>? trailingTools;
  final SambaskuMarkdownStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final writeEnabled = !previewing && !uploading;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.colors.border),
        ),
      ),
      child: ExcludeFocus(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => onPreserveSelection(),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                if (showUndo)
                  _Tool(
                    icon: FLucideIcons.undo2,
                    label: strings.editorUndo,
                    onPress: writeEnabled && canUndo ? onUndo : null,
                  ),
                if (showRedo)
                  _Tool(
                    icon: FLucideIcons.redo2,
                    label: strings.editorRedo,
                    onPress: writeEnabled && canRedo ? onRedo : null,
                  ),
                if (formattingEnabled) ...[
                  if (showBold)
                    _Tool(
                      icon: FLucideIcons.bold,
                      label: strings.editorBold,
                      onPress: writeEnabled ? onBold : null,
                    ),
                  if (showItalic)
                    _Tool(
                      icon: FLucideIcons.italic,
                      label: strings.editorItalic,
                      onPress: writeEnabled ? onItalic : null,
                    ),
                  if (showStrike)
                    _Tool(
                      icon: FLucideIcons.strikethrough,
                      label: strings.editorStrike,
                      onPress: writeEnabled ? onStrike : null,
                    ),
                  if (showHeading)
                    _Tool(
                      icon: FLucideIcons.heading,
                      label: strings.editorHeading,
                      onPress: writeEnabled ? onHeading : null,
                    ),
                  if (showList)
                    _Tool(
                      icon: FLucideIcons.list,
                      label: strings.editorList,
                      onPress: writeEnabled ? onList : null,
                    ),
                  if (showTable)
                    _Tool(
                      icon: FLucideIcons.table,
                      label: strings.editorTable,
                      onPress: writeEnabled ? onTable : null,
                    ),
                  if (showQuote)
                    _Tool(
                      icon: FLucideIcons.textQuote,
                      label: strings.editorQuote,
                      onPress: writeEnabled ? onQuote : null,
                    ),
                  if (showCode)
                    _Tool(
                      icon: FLucideIcons.code,
                      label: strings.editorCode,
                      onPress: writeEnabled ? onCode : null,
                    ),
                  if (showHr)
                    _Tool(
                      icon: FLucideIcons.minus,
                      label: strings.editorHr,
                      onPress: writeEnabled ? onHr : null,
                    ),
                  if (showLink)
                    _Tool(
                      icon: FLucideIcons.link,
                      label: strings.editorLink,
                      onPress: writeEnabled ? onLink : null,
                    ),
                  if (showImage && imageEnabled)
                    _Tool(
                      icon: FLucideIcons.image,
                      label: strings.editorImage,
                      onPress: writeEnabled ? onImage : null,
                      busy: uploading,
                    ),
                ],
                if (trailingTools != null) ...trailingTools!,
                if (showPreview)
                  _Tool(
                    icon: previewing ? FLucideIcons.pencil : FLucideIcons.eye,
                    label: previewing
                        ? strings.editorWrite
                        : strings.editorPreview,
                    onPress: uploading ? null : onTogglePreview,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    required this.icon,
    required this.label,
    required this.onPress,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPress;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final enabled = onPress != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: FButton.icon(
        variant: .ghost,
        size: .sm,
        onPress: onPress,
        semanticsLabel: label,
        child: busy
            ? const FCircularProgress(size: .sm)
            : Icon(
                icon,
                size: 18,
                color: enabled
                    ? theme.colors.foreground
                    : theme.colors.mutedForeground,
              ),
      ),
    );
  }
}
