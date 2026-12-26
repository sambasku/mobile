import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/f_colors_x.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';

/// Kotak keterangan singkat, misalnya akibat menyetujui usulan.
class ReviewInfoNote extends StatelessWidget {
  const ReviewInfoNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.muted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              FLucideIcons.info,
              size: 18,
              color: theme.colors.mutedForeground,
            ),
            const Gap(8),
            Expanded(child: Text(text, style: theme.typography.body.sm)),
          ],
        ),
      ),
    );
  }
}

/// Judul bagian di halaman detail usulan.
class ReviewSectionTitle extends StatelessWidget {
  const ReviewSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(
      text,
      style: context.theme.typography.body.md.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Perbandingan satu isian: yang tayang sekarang, lalu usulannya.
class ReviewChangeBlock extends StatelessWidget {
  const ReviewChangeBlock({
    super.key,
    required this.label,
    this.current,
    this.proposed,
  });

  final String label;
  final String? current;

  /// Null atau kosong = usulan mengosongkan isian ini.
  final String? proposed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    final hasCurrent = current?.trim().isNotEmpty == true;
    final hasProposed = proposed?.trim().isNotEmpty == true;
    return _LabeledBlock(
      label: label,
      children: [
        _Side(
          label: l10n.reviewChangeCurrent,
          text: hasCurrent ? current!.trim() : l10n.reviewChangeEmpty,
          accent: colors.border,
          muted: true,
        ),
        const Gap(8),
        _Side(
          label: l10n.reviewChangeProposed,
          text: hasProposed ? proposed!.trim() : l10n.reviewChangeCleared,
          accent: hasProposed ? colors.success : colors.destructive,
        ),
      ],
    );
  }
}

/// Daftar nilai yang ditambah atau dihapus, misalnya kategori kata.
class ReviewListChangeBlock extends StatelessWidget {
  const ReviewListChangeBlock({
    super.key,
    required this.label,
    this.added = const [],
    this.removed = const [],
  });

  final String label;
  final List<String> added;
  final List<String> removed;

  @override
  Widget build(BuildContext context) {
    if (added.isEmpty && removed.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    return _LabeledBlock(
      label: label,
      children: [
        if (removed.isNotEmpty)
          _Side(
            label: l10n.reviewChangeRemoved,
            text: removed.join(', '),
            accent: colors.destructive,
            muted: true,
          ),
        if (removed.isNotEmpty && added.isNotEmpty) const Gap(8),
        if (added.isNotEmpty)
          _Side(
            label: l10n.reviewChangeAdded,
            text: added.join(', '),
            accent: colors.success,
          ),
      ],
    );
  }
}

class _LabeledBlock extends StatelessWidget {
  const _LabeledBlock({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const Gap(6),
        ...children,
      ],
    ),
  );
}

class _Side extends StatelessWidget {
  const _Side({
    required this.label,
    required this.text,
    required this.accent,
    this.muted = false,
  });

  final String label;
  final String text;
  final Color accent;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.typography.body.xs2.copyWith(
                color: theme.colors.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(2),
            Text(
              text,
              style: theme.typography.body.sm.copyWith(
                color: muted ? theme.colors.mutedForeground : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Deretan foto usulan. Ketuk untuk melihat ukuran penuh.
class ReviewImageStrip extends StatelessWidget {
  const ReviewImageStrip({super.key, required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: urls.length,
      separatorBuilder: (_, _) => const Gap(8),
      itemBuilder: (context, index) => Semantics(
        button: true,
        image: true,
        label: AppLocalizations.of(context).reviewExploreImagesSection,
        child: GestureDetector(
          onTap: () =>
              showImagePreview(context, urls: urls, initialIndex: index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox.square(
              dimension: 112,
              child: CachedNetworkImageWithFallback(
                imageUrl: displayImageUrl(urls[index]) ?? urls[index],
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
