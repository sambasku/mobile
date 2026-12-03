import 'package:flutter/widgets.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../core/widgets/image_preview.dart';
import '../../../l10n/app_localizations.dart';
import '../cached_network_image_with_fallback.dart';
import '../markdown_link_sheet.dart';
import 'app_markdown_strings.dart';

/// Renderer Markdown SambasKu yang membungkus [SambaskuMarkdownView] dengan
/// image cache + fullscreen preview dan bottom sheet tautan in-app.
class AppMarkdownView extends StatelessWidget {
  const AppMarkdownView({
    super.key,
    required this.data,
    this.selectable = true,
    this.useLinkChip = true,
    this.onTapLink,
    this.styleSheetBuilder,
  });

  final String data;
  final bool selectable;
  final bool useLinkChip;
  final MarkdownLinkTapHandler? onTapLink;
  final MarkdownStyleSheet Function(
    BuildContext context,
    MarkdownStyleSheet base,
  )?
  styleSheetBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SambaskuMarkdownView(
      data: data,
      selectable: selectable,
      strings: appMarkdownStrings(l10n),
      useLinkChip: useLinkChip,
      imageBuilder: buildAppMarkdownImage,
      onTapLink: onTapLink ?? openAppMarkdownLink,
      styleSheetBuilder: styleSheetBuilder,
    );
  }
}

/// Gambar di body markdown: lebar penuh, tinggi ikut rasio asli; tap -> preview.
Widget buildAppMarkdownImage(
  BuildContext context,
  Uri uri,
  String? title,
  String? alt,
) {
  final src = uri.toString();
  if (src.isEmpty) return const SizedBox.shrink();
  return GestureDetector(
    onTap: () => showImagePreview(context, urls: [src]),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Semantics(
        button: true,
        label: alt != null && alt.isNotEmpty
            ? alt
            : AppLocalizations.of(context).mdEditorImageAlt,
        child: CachedNetworkImageWithFallback(
          imageUrl: src,
          fallbackUrl: src,
          fit: BoxFit.contain,
          expand: false,
        ),
      ),
    ),
  );
}

/// Buka tautan markdown di bottomsheet in-app. Hanya https.
void openAppMarkdownLink(BuildContext context, Uri uri) {
  if (!uri.isScheme('https')) return;
  // ignore: discarded_futures - sheet async; caller onTap tidak await
  showMarkdownLinkSheet(context, uri: uri);
}
