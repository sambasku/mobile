import 'package:flutter/widgets.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:forui/forui.dart';
import 'package:markdown/markdown.dart' as md;

import '../config/markdown_editor_strings.dart';
import '../syntax/markdown_syntax.dart';

/// Handler tap tautan https pada [SambaskuMarkdownView].
typedef MarkdownLinkTapHandler = void Function(BuildContext context, Uri uri);

/// Builder gambar pada [SambaskuMarkdownView].
typedef MarkdownImageWidgetBuilder =
    Widget Function(
      BuildContext context,
      Uri uri,
      String? title,
      String? alt,
    );

/// Renderer Markdown bersama berbasis Forui + GFM.
///
/// Host app menginjeksi [imageBuilder] (cache + preview) dan [onTapLink]
/// (sheet in-app atau launch eksternal) agar package tetap bebas dari
/// ketergantungan jaringan/router/WebView app.
class SambaskuMarkdownView extends StatelessWidget {
  const SambaskuMarkdownView({
    super.key,
    required this.data,
    this.selectable = true,
    this.strings = const SambaskuMarkdownStrings(),
    this.imageBuilder,
    this.onTapLink,
    this.useLinkChip = true,
    this.styleSheetBuilder,
  });

  final String data;
  final bool selectable;
  final SambaskuMarkdownStrings strings;
  final MarkdownImageWidgetBuilder? imageBuilder;
  final MarkdownLinkTapHandler? onTapLink;
  final bool useLinkChip;
  final MarkdownStyleSheet Function(
    BuildContext context,
    MarkdownStyleSheet base,
  )?
  styleSheetBuilder;

  void _handleHref(BuildContext context, String? href) {
    if (href == null || href.isEmpty) return;
    final uri = Uri.tryParse(href);
    if (uri == null || !uri.isScheme('https')) return;
    onTapLink?.call(context, uri);
  }

  @override
  Widget build(BuildContext context) {
    final normalizedData = MarkdownSyntax.normalizePastedBulletList(data);
    if (normalizedData.trim().isEmpty) return const SizedBox.shrink();

    final baseStyle = sambaskuMarkdownStyleSheet(context);
    final styleSheet = styleSheetBuilder?.call(context, baseStyle) ?? baseStyle;

    return MarkdownBody(
      data: normalizedData,
      selectable: selectable,
      extensionSet: md.ExtensionSet.gitHubFlavored,
      bulletBuilder: sambaskuMarkdownBulletBuilder(context),
      listItemCrossAxisAlignment: MarkdownListItemCrossAxisAlignment.start,
      imageBuilder: imageBuilder == null
          ? null
          : (uri, title, alt) => Builder(
              builder: (ctx) => imageBuilder!(ctx, uri, title, alt),
            ),
      builders: useLinkChip
          ? {
              'a': SambaskuMarkdownLinkBuilder(
                strings: strings,
                onTapLink: onTapLink,
              ),
            }
          : const {},
      onTapLink: (text, href, title) => _handleHref(context, href),
      styleSheet: styleSheet,
    );
  }
}

MarkdownBulletBuilder sambaskuMarkdownBulletBuilder(BuildContext context) {
  final theme = context.theme;
  final typo = theme.typography.body;
  return (MarkdownBulletParameters parameters) {
    final bullet = switch (parameters.style) {
      BulletStyle.orderedList => '${parameters.index + 1}.',
      BulletStyle.unorderedList => switch (parameters.nestLevel % 3) {
        0 => '•',
        1 => '◦',
        _ => '▪',
      },
    };
    return Text(
      bullet,
      textAlign: parameters.style == BulletStyle.orderedList
          ? TextAlign.right
          : TextAlign.center,
      style: typo.sm,
    );
  };
}

/// Style sheet artikel berbasis token Forui (issue #160).
MarkdownStyleSheet sambaskuMarkdownStyleSheet(BuildContext context) {
  final theme = context.theme;
  final typo = theme.typography.body;
  final colors = theme.colors;
  const bold = FontWeight.w700;
  // Tangga sedang (body seksi, bukan judul hero): h1 xl > h2 lg > h3 md > p sm.
  return MarkdownStyleSheet(
    p: typo.sm.copyWith(height: 1.45),
    pPadding: EdgeInsets.zero,
    h1: typo.xl.copyWith(fontWeight: bold, height: 1.25),
    h2: typo.lg.copyWith(fontWeight: bold, height: 1.25),
    h3: typo.md.copyWith(fontWeight: bold, height: 1.25),
    h4: typo.sm.copyWith(fontWeight: bold, height: 1.25),
    h5: typo.xs.copyWith(fontWeight: bold, height: 1.25),
    h6: typo.xs.copyWith(
      fontWeight: bold,
      height: 1.25,
      color: colors.mutedForeground,
    ),
    h1Padding: const EdgeInsets.only(top: 12, bottom: 3),
    h2Padding: const EdgeInsets.only(top: 10, bottom: 2),
    h3Padding: const EdgeInsets.only(top: 8, bottom: 2),
    h4Padding: const EdgeInsets.only(top: 6, bottom: 2),
    // Tanpa fontSize: inherit ukuran parent (heading tetap besar saat styled).
    a: TextStyle(
      color: colors.primary,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    ),
    em: const TextStyle(fontStyle: FontStyle.italic),
    strong: const TextStyle(fontWeight: bold),
    del: TextStyle(
      decoration: TextDecoration.lineThrough,
      decorationColor: colors.foreground,
      decorationThickness: 1.5,
      color: colors.mutedForeground,
    ),
    code: TextStyle(
      fontFamily: 'monospace',
      backgroundColor: colors.muted,
    ),
    codeblockPadding: const EdgeInsets.all(8),
    codeblockDecoration: BoxDecoration(
      color: colors.muted,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: colors.border),
    ),
    listBullet: typo.sm,
    listIndent: 16,
    blockSpacing: 6,
    tableColumnWidth: const IntrinsicColumnWidth(),
    tableHead: typo.sm.copyWith(fontWeight: bold),
    tableBody: typo.sm,
    tableHeadAlign: TextAlign.left,
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    tableBorder: TableBorder.all(color: colors.border),
    blockquote: typo.sm.copyWith(
      color: colors.foreground,
      height: 1.45,
    ),
    blockquotePadding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
    blockquoteDecoration: BoxDecoration(
      color: colors.secondary,
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(6)),
      border: Border(
        left: BorderSide(color: colors.primary, width: 3),
      ),
    ),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(top: BorderSide(color: colors.border)),
    ),
  );
}

/// Tautan markdown: chip redup + icon link; tap diteruskan ke [onTapLink].
class SambaskuMarkdownLinkBuilder extends MarkdownElementBuilder {
  SambaskuMarkdownLinkBuilder({
    this.strings = const SambaskuMarkdownStrings(),
    this.onTapLink,
  });

  final SambaskuMarkdownStrings strings;
  final MarkdownLinkTapHandler? onTapLink;

  @override
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final href = element.attributes['href'];
    final uri = href == null || href.isEmpty ? null : Uri.tryParse(href);
    if (uri == null || !uri.isScheme('https')) {
      return null;
    }
    final theme = context.theme;
    final raw = element.textContent.trim();
    final label = raw.isNotEmpty ? raw : strings.linkChipFallback;
    final fg = theme.colors.mutedForeground;
    return GestureDetector(
      onTap: () => onTapLink?.call(context, uri),
      child: Semantics(
        button: true,
        label: strings.linkChipSemantics,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.72,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.secondary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: theme.colors.border.withValues(alpha: 0.5),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FLucideIcons.link, size: 12, color: fg),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      style: theme.typography.body.xs.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w500,
                        height: 1.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
