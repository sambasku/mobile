import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/cover_hero.dart';

const encyclopediaHeroAspect = 16 / 10;

/// Hero sampul artikel: inset rounded 16:10. Judul/excerpt di bawah cover
/// (body detail), bukan overlay di foto.
class EncyclopediaArticleHero extends StatelessWidget {
  const EncyclopediaArticleHero({
    super.key,
    required this.coverUrl,
    this.coverOri,
  });

  /// Sampul crop 16:10 untuk tampilan hero.
  final String coverUrl;

  /// Foto asli; tap preview. Null = fallback [coverUrl] (data lama).
  final String? coverOri;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final previewUrl = () {
      final ori = coverOri?.trim();
      if (ori != null && ori.isNotEmpty) return ori;
      return coverUrl;
    }();

    return GestureDetector(
      onTap: () => showImagePreview(context, urls: [previewUrl]),
      child: Semantics(
        button: true,
        label: l10n.encyclopediaCoverSemantics,
        child: InsetRoundedMedia(
          child: AspectRatio(
            aspectRatio: encyclopediaHeroAspect,
            child: ColoredBox(
              color: theme.colors.muted,
              child: CachedNetworkImageWithFallback(
                imageUrl: coverUrl,
                fallbackUrl: coverUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
