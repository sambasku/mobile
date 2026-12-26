import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../../../core/models/external_link.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_number.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../shared/entity_comments/entity_comment.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/contributor_appreciation.dart';
import '../../../../shared/widgets/content_related_section.dart';
import '../../../../shared/widgets/markdown/app_markdown_view.dart';
import '../../../auth/auth_router.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../usaha/usaha_router.dart';
import '../../data/culinary_contribution_api.dart';
import '../../domain/entities/cuisine.dart';
import '../../explore_router.dart';
import '../providers/cuisine_providers.dart';
import '../utils/explore_back.dart';
import '../widgets/culinary_action_sheets.dart';
import '../../../../shared/entity_comments/photo_comment_key.dart';

const _heroAspect = 16 / 10;

void _back(BuildContext context) => popOrGoExplore(context);

/// Detail satu cuisine: pola detail acara - app bar nested di atas cover,
/// deskripsi, bahan, cara penyajian, tempat penyedia, sumber.
class CuisineDetailPage extends ConsumerWidget {
  const CuisineDetailPage({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuisineAsync = ref.watch(cuisineBySlugProvider(slug));
    final l10n = AppLocalizations.of(context);
    final item = cuisineAsync.asData?.value?.toEntity();

    return FScaffold(
      childPad: false,
      // EntryBar sudah punya top border - jangan dobel dengan footerDecoration.
      scaffoldStyle: .delta(footerDecoration: .value(const BoxDecoration())),
      header: FHeader.nested(
        title: Text(l10n.cuisineListTitle),
        prefixes: [FHeaderAction.back(onPress: () => _back(context))],
      ),
      footer: item == null
          ? null
          : EntityCommentEntryBar(
              target: EntityCommentTarget.cuisine,
              entityId: item.id,
            ),
      child: cuisineAsync.when(
        loading: () => const Center(child: FCircularProgress(size: .sm)),
        error: (_, _) => AppStateView(
          icon: FLucideIcons.searchX,
          title: l10n.exploreNotFoundTitle,
          message: l10n.exploreNotFoundBody,
        ),
        data: (dto) {
          if (dto == null) {
            return AppStateView(
              icon: FLucideIcons.searchX,
              title: l10n.exploreNotFoundTitle,
              message: l10n.exploreNotFoundBody,
            );
          }
          return _Body(item: dto.toEntity());
        },
      ),
    );
  }
}

class _Body extends ConsumerStatefulWidget {
  const _Body({required this.item});

  final Cuisine item;

  @override
  ConsumerState<_Body> createState() => _BodyState();
}

class _BodyState extends ConsumerState<_Body> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(
        AnalyticsService.instance.logCuisineOpen(slug: widget.item.slug),
      );
      unawaited(_recordView());
    });
  }

  Future<void> _recordView() async {
    try {
      await ref.read(cuisineRepositoryProvider).recordView(widget.item.slug);
    } catch (_) {
      // best-effort
    }
  }

  Future<void> _report() async {
    if (await culinaryNeedsAuth(context, ref)) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    if (!mounted) return;
    final reason = await showCulinaryReasonSheet(context, isPlace: false);
    if (reason == null || !mounted) return;
    try {
      await ref
          .read(culinaryContributionApiProvider)
          .reportCuisine(widget.item.slug, reasonCode: reason);
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        title: l10n.usahaReportSent,
        message: l10n.cuisineDetailReportSentBody,
      );
    } on CulinaryException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        title: l10n.culinaryReportFailed,
        message: e.message,
      );
    }
  }

  void _addPhoto() {
    final authed = ref.read(authStatusProvider).value?.isAuth == true;
    if (!authed) {
      context.push(AuthRouter.login.path);
      return;
    }
    context.push(ExploreRouter.cuisineAddPhotoPath(widget.item.slug));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final item = widget.item;
    final loggedIn = ref.watch(authStatusProvider).value?.isAuth == true;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(cuisineBySlugProvider(item.slug));
        await ref.read(cuisineBySlugProvider(item.slug).future);
      },
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _Hero(images: item.images),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.typography.body.xl.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                if (item.tags.isNotEmpty) ...[
                  const Gap(8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in item.tags)
                        FBadge(
                          variant: FBadgeVariant.secondary,
                          child: Text(tag),
                        ),
                    ],
                  ),
                ],
                if (item.images.isNotEmpty) _PhotoGrid(images: item.images),
                if (item.description.trim().isNotEmpty) ...[
                  const Gap(16),
                  // Region disembunyikan: promosi kuliner di level
                  // kabupaten, tidak perlu badge "Sambas" per item.
                  AppMarkdownView(data: item.description),
                ],
                if (item.author case final author?)
                  ContributorAppreciationSection(
                    label: l10n.usahaContributorProposedBy,
                    contributors: [
                      ContributorCredit(
                        username: author.username,
                        displayName: author.displayName,
                      ),
                    ],
                  ),
                if (item.ingredients != null &&
                    item.ingredients!.trim().isNotEmpty) ...[
                  const Gap(20),
                  Text(
                    l10n.cuisineDetailIngredients,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(8),
                  AppMarkdownView(data: item.ingredients!),
                ],
                if (item.servingSuggestion != null) ...[
                  const Gap(20),
                  Text(
                    l10n.cuisineDetailServing,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(8),
                  Text(
                    item.servingSuggestion!,
                    style: theme.typography.body.sm.copyWith(height: 1.5),
                  ),
                ],
                if (item.usahas.isNotEmpty) ...[
                  const Gap(20),
                  Text(
                    l10n.cuisineDetailPlacesTitle,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(8),
                  FTileGroup(
                    children: [
                      for (final usaha in item.usahas)
                        FTile(
                          title: Text(usaha.usahaName),
                          subtitle: Text(_usahaSubtitle(l10n, usaha)),
                          prefix: const Icon(FLucideIcons.store, size: 18),
                          suffix: const Icon(
                            FLucideIcons.chevronRight,
                            size: 16,
                          ),
                          onPress: () => context.push(
                            UsahaRouter.detailPath(usaha.usahaSlug),
                          ),
                        ),
                    ],
                  ),
                ],
                if (item.sources.isNotEmpty) ...[
                  const Gap(20),
                  for (final s in item.sources)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _CreditLine(
                        label: l10n.cuisineDetailSource,
                        name: s.name,
                        nameUrl: s.address,
                        license: s.license,
                        licenseUrl: s.licenseUrl,
                      ),
                    ),
                ],
                ContentRelatedSection(items: item.related, fromKind: 'cuisine'),
                const Gap(20),
                FTileGroup(
                  label: Text(l10n.cuisineDetailHelpTitle),
                  children: [
                    FTile(
                      prefix: const Icon(FLucideIcons.imagePlus, size: 18),
                      title: Text(l10n.cuisineActionAddPhoto),
                      subtitle: Text(
                        loggedIn
                            ? l10n.cuisineAddPhotoBody
                            : l10n.placeAddPhotoLoginGate,
                      ),
                      suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                      onPress: _addPhoto,
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.pencil, size: 18),
                      title: Text(l10n.culinarySuggestEdit),
                      subtitle: Text(l10n.cuisineDetailSuggestEditBody),
                      suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                      onPress: () async {
                        if (await culinaryNeedsAuth(context, ref)) return;
                        if (!context.mounted) return;
                        await showCulinaryEditSheet(
                          context,
                          ref,
                          target: CulinaryEditTarget.cuisine(
                            id: item.id,
                            name: item.name,
                            description: item.description,
                            ingredients: item.ingredients,
                          ),
                        );
                      },
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.history, size: 18),
                      title: Text(l10n.historyTitle),
                      subtitle: Text(l10n.cuisineHistoryBody),
                      suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                      onPress: () => context.push(
                        ExploreRouter.cuisineHistoryPath(item.slug),
                      ),
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.flag, size: 18),
                      title: Text(l10n.usahaReportTitle),
                      subtitle: Text(l10n.cuisineDetailReportBody),
                      suffix: const Icon(FLucideIcons.chevronRight, size: 16),
                      onPress: _report,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _usahaSubtitle(AppLocalizations l10n, CuisineUsahaRef usaha) {
  final availability = switch (usaha.availability) {
    'available' => l10n.reviewAvailabilityAvailable,
    'seasonal' => l10n.reviewAvailabilitySeasonal,
    'unavailable' => l10n.reviewAvailabilityUnavailable,
    _ => l10n.reviewAvailabilityUnknown,
  };
  final note = usaha.note?.trim();
  if (note == null || note.isEmpty) return availability;
  return '$availability · $note';
}

/// Pratinjau 3 foto (pola _PhotoGrid acara). Kuliner belum punya rute
/// galeri: "lihat lainnya" membuka preview di foto berikutnya.
class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.images});

  static const _previewCount = 3;

  final List<PlaceImage> images;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final shown = images.length <= _previewCount
        ? images
        : images.sublist(0, _previewCount);
    final hidden = images.length - shown.length;

    void openPreview(int index) => showImagePreview(
      context,
      urls: [for (final im in images) im.url],
      credits: [for (final im in images) im.attribution],
      photoKeys: [
        for (final im in images) photoCommentKey('cuisine', im.photoRef),
      ],
      initialIndex: index,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(12),
        Text(
          l10n.placePhotoSection,
          style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w700),
        ),
        const Gap(4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: shown.length,
          itemBuilder: (context, i) {
            final img = shown[i];
            return GestureDetector(
              onTap: () => openPreview(i),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImageWithFallback(
                  imageUrl: displayImageUrl(img.url, width: 360) ?? img.url,
                  fallbackUrl: img.url,
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        ),
        if (hidden > 0) ...[
          const Gap(8),
          GestureDetector(
            onTap: () => openPreview(_previewCount),
            child: Text(
              l10n.placeMorePhotos(formatRibuan(hidden)),
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// #281: carousel multi-foto (mirror wisata `_Carousel`).
class _Hero extends StatefulWidget {
  const _Hero({required this.images});

  final List<PlaceImage> images;

  @override
  State<_Hero> createState() => _HeroState();
}

class _HeroState extends State<_Hero> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final images = widget.images;
    if (images.isEmpty) {
      return InsetRoundedMedia(
        child: AspectRatio(
          aspectRatio: _heroAspect,
          child: ColoredBox(
            color: theme.colors.muted,
            child: Icon(
              FLucideIcons.image,
              size: 48,
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
      );
    }

    final attribution = images[_index].attribution;
    final hero = InsetRoundedMedia(
      child: AspectRatio(
        aspectRatio: _heroAspect,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final img = images[i];
                return GestureDetector(
                  onTap: () => showImagePreview(
                    context,
                    urls: [for (final im in images) im.url],
                    credits: [for (final im in images) im.attribution],
                    photoKeys: [
                      for (final im in images)
                        photoCommentKey('cuisine', im.photoRef),
                    ],
                    initialIndex: i,
                  ),
                  child: CachedNetworkImageWithFallback(
                    imageUrl: displayImageUrl(img.url, width: 1200) ?? img.url,
                    fallbackUrl: img.url,
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
            if (images.length > 1)
              Positioned(
                right: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${formatRibuan(_index + 1)}/${formatRibuan(images.length)}',
                    style: theme.typography.body.xs.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (attribution == null) return hero;
    return Column(
      children: [
        hero,
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: _CreditLine(
            label: AppLocalizations.of(context).sharePhoto,
            name: attribution.name,
            nameUrl: attribution.url,
            license: attribution.license,
            licenseUrl: attribution.licenseUrl,
          ),
        ),
      ],
    );
  }
}

void _open(String? url) {
  final uri = url == null ? null : Uri.tryParse(url);
  if (uri == null || !uri.isScheme('https')) return;
  // Timeout: handler external di sebagian ROM bisa menggantung.
  launchExternalUrl(uri)
      .timeout(const Duration(seconds: 8), onTimeout: () => false);
}

/// Kredit satu baris: "Label: nama · lisensi". Nama & lisensi bisa di-tap.
class _CreditLine extends StatelessWidget {
  const _CreditLine({
    required this.label,
    required this.name,
    this.nameUrl,
    this.license,
    this.licenseUrl,
  });

  final String label;
  final String name;
  final String? nameUrl;
  final String? license;
  final String? licenseUrl;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final muted = theme.typography.body.xs.copyWith(
      color: theme.colors.mutedForeground,
    );
    final license = this.license;

    return Row(
      children: [
        Text('$label: ', style: muted),
        Flexible(
          child: GestureDetector(
            onTap: () => _open(nameUrl),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted.copyWith(
                color: theme.colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (license != null) ...[
          Text(' · ', style: muted),
          GestureDetector(
            onTap: () => _open(licenseUrl),
            child: Text(
              license,
              style: muted.copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ],
      ],
    );
  }
}
