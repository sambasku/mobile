import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../features/encyclopedia/presentation/widgets/encyclopedia_article_hero.dart';
import '../../sambasku_markdown.dart';

/// Preview setia layout detail artikel (hero 16:10 + body markdown).
///
/// Dipakai harness spike - bukan rute produksi.
class EncyclopediaArticlePreviewPage extends StatelessWidget {
  const EncyclopediaArticlePreviewPage({
    super.key,
    required this.title,
    required this.bodyMd,
    this.excerpt,
    this.coverUrl,
    this.coverOri,
  });

  final String title;
  final String bodyMd;
  final String? excerpt;
  final String? coverUrl;
  final String? coverOri;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cover = coverUrl?.trim();
    final hasCover = cover != null && cover.isNotEmpty;
    final body = bodyMd.trim().isEmpty ? '_Isi masih kosong._' : bodyMd;

    return FScaffold(
      header: FHeader.nested(
        title: const Text('Preview artikel'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.of(context).pop()),
        ],
      ),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          if (hasCover)
            EncyclopediaArticleHero(
              coverUrl: cover,
              coverOri: coverOri,
              title: title.trim().isEmpty ? 'Tanpa judul' : title.trim(),
              excerpt: excerpt,
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.trim().isEmpty ? 'Tanpa judul' : title.trim(),
                    style: theme.typography.body.xl.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (excerpt != null && excerpt!.trim().isNotEmpty) ...[
                    const Gap(8),
                    Text(
                      excerpt!.trim(),
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: SambaskuMarkdown(data: body),
          ),
        ],
      ),
    );
  }
}
