import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/analytics_service.dart';
import '../../l10n/app_localizations.dart';
import '../models/content_related_link.dart';
import '../utils/content_related_nav.dart';

/// Section kartu tautan lintas fitur (detail artikel / lemma / eksplorasi).
class ContentRelatedSection extends StatelessWidget {
  const ContentRelatedSection({
    super.key,
    required this.items,
    this.title,
    this.filterKinds,
    this.fromKind,
  });

  final List<ContentRelatedLink> items;
  final String? title;

  /// Kind halaman asal (mis. `place`, `karya`) untuk analytics.
  final String? fromKind;

  /// Kalau diisi, hanya tampilkan kind ini (mis. artikel di detail lemma).
  final Set<String>? filterKinds;

  @override
  Widget build(BuildContext context) {
    final filtered = filterKinds == null
        ? items
        : items.where((e) => filterKinds!.contains(e.kind)).toList();
    if (filtered.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(24),
        Text(
          title ?? l10n.contentRelatedSection,
          style: theme.typography.display.sm.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Gap(8),
        FTileGroup(
          children: [
            for (final row in filtered)
              FTile(
                prefix: _RelatedKindLeading(kind: row.kind),
                title: Text(row.title),
                subtitle: Text(contentRelatedKindLabel(l10n, row.kind)),
                suffix: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                onPress: () {
                  unawaited(
                    AnalyticsService.instance.logContentRelatedOpen(
                      fromKind: fromKind,
                      toKind: row.kind,
                      toId: row.id,
                      toSlug: row.slug,
                    ),
                  );
                  openContentRelatedLink(context, row);
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// Ikon leading: SVG explore/home; lemma = Cari kata di beranda.
class _RelatedKindLeading extends StatelessWidget {
  const _RelatedKindLeading({required this.kind});

  final String kind;

  static const _size = 28.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final asset = contentRelatedKindIconAsset(kind);
    final fallback = Icon(
      contentRelatedKindIconData(kind),
      size: 22,
      color: theme.colors.foreground,
    );
    if (asset == null) return fallback;
    return SizedBox(
      width: _size,
      height: _size,
      child: SvgPicture.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
