import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/empty_image_cta_slot.dart';
import '../../domain/karya.dart';
import 'karya_film_format.dart';
import 'karya_media_frame.dart';

/// Identitas atas detail karya buku - cover 2:3 + judul, CTA baca/beli.
class KaryaBookStage extends StatelessWidget {
  const KaryaBookStage({
    super.key,
    required this.item,
    this.ctaLabel,
    this.ctaKind,
    this.onCta,
    this.onAddCover,
  });

  final KaryaEntry item;

  /// Label CTA (Baca / Beli / teks tautan). Null = belum ada tautan.
  final String? ctaLabel;

  /// Kind tautan CTA (`read` / `buy` / lain) untuk ikon.
  final String? ctaKind;

  /// Buka tautan luar app. Null = tombol CTA disembunyikan.
  final VoidCallback? onCta;

  /// CTA cover kosong (pola lemma). Null = icon buku saja.
  final VoidCallback? onAddCover;

  static const double _coverWidth = 140;
  static const double _coverHeight = 210;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final author = karyaPrimaryAuthorName(item.credits);
    final meta = _metaLine(l10n);
    final canOpen = onCta != null && (ctaLabel ?? '').trim().isNotEmpty;
    final ctaIcon = ctaKind == 'buy' ? FLucideIcons.shoppingBag : FLucideIcons.bookOpen;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CoverArt(
              coverUrl: item.coverUrl,
              width: _coverWidth,
              height: _coverHeight,
              addLabel: l10n.karyaCoverCtaAddBook,
              onAddCover: onAddCover,
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  if (meta.isNotEmpty) ...[
                    const Gap(4),
                    Text(
                      meta,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (author != null) ...[
          const Gap(10),
          Text(
            author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const Gap(12),
        if (canOpen)
          FButton(
            size: .sm,
            onPress: onCta,
            prefix: Icon(ctaIcon),
            child: Text(ctaLabel!.trim()),
          )
        else
          Text(
            l10n.karyaBookAccessEmpty,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
      ],
    );
  }

  String _metaLine(AppLocalizations l10n) {
    final parts = <String>[
      if (item.year != null) l10n.karyaYearLabel(item.year!),
      ?_bookTypeLabel(l10n, item.bookType),
    ];
    return parts.join(' · ');
  }

  static String? _bookTypeLabel(AppLocalizations l10n, String? type) {
    return switch (type) {
      'novel' => l10n.karyaBookTypeNovel,
      'poetry' => l10n.karyaBookTypePoetry,
      'short_story' => l10n.karyaBookTypeShortStory,
      'nonfiction' => l10n.karyaBookTypeNonfiction,
      'other' => l10n.karyaBookTypeOther,
      _ => null,
    };
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({
    required this.coverUrl,
    required this.width,
    required this.height,
    required this.addLabel,
    this.onAddCover,
  });

  final String? coverUrl;
  final double width;
  final double height;
  final String addLabel;
  final VoidCallback? onAddCover;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final url = (coverUrl ?? '').trim();
    if (url.isEmpty) {
      if (onAddCover != null) {
        return EmptyImageCtaSlot(
          width: width,
          height: height,
          label: addLabel,
          onPress: onAddCover!,
          iconSize: 32,
          labelFontSize: 12,
        );
      }
      return KaryaMediaFrame(
        width: width,
        height: height,
        child: Center(
          child: Icon(
            FLucideIcons.book,
            size: 36,
            color: theme.colors.primary,
          ),
        ),
      );
    }
    final art = KaryaMediaFrame(
      width: width,
      height: height,
      child: CachedNetworkImageWithFallback(
        imageUrl: displayImageUrl(url, width: 256) ?? url,
        fallbackUrl: url,
        fit: BoxFit.cover,
        fallback: Center(
          child: Icon(
            FLucideIcons.book,
            size: 36,
            color: theme.colors.primary,
          ),
        ),
      ),
    );
    return GestureDetector(
      onTap: () => showImagePreview(context, urls: [url]),
      child: art,
    );
  }
}
