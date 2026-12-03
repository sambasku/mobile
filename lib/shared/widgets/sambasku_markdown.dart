import 'package:flutter/widgets.dart';

import 'markdown/app_markdown_view.dart';

export 'package:sambasku_markdown/sambasku_markdown.dart'
    show
        sambaskuMarkdownBulletBuilder,
        sambaskuMarkdownStyleSheet,
        stripMarkdownToPlainText;
export 'markdown/app_markdown_view.dart'
    show AppMarkdownView, buildAppMarkdownImage, openAppMarkdownLink;

/// Alias kompatibel ke [AppMarkdownView] untuk pemanggil lama
/// (artikel ensiklopedia, preview, dan test).
class SambaskuMarkdown extends StatelessWidget {
  const SambaskuMarkdown({
    super.key,
    required this.data,
    this.selectable = true,
  });

  final String data;
  final bool selectable;

  @override
  Widget build(BuildContext context) =>
      AppMarkdownView(data: data, selectable: selectable);
}

/// Wrapper kompatibel untuk pemanggil `MarkdownBody.imageBuilder` langsung
/// (mis. `AnnouncementBody`).
Widget buildSambaskuMarkdownImage(Uri uri, String? title, String? alt) =>
    Builder(builder: (context) => buildAppMarkdownImage(context, uri, title, alt));

/// Buka tautan markdown di bottomsheet in-app. Hanya https.
void openSambaskuMarkdownHref(BuildContext context, String? href) {
  if (href == null || href.isEmpty) return;
  final uri = Uri.tryParse(href);
  if (uri == null || !uri.isScheme('https')) return;
  openAppMarkdownLink(context, uri);
}
