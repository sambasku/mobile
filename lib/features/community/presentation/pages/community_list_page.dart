import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../about/about_router.dart';
import '../../../explore/explore_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../jinye/presentation/widgets/jinye_circle_ring_frame.dart';
import '../../data/community_org_list.dart';
import '../../domain/community_org.dart';
import '../providers/community_providers.dart';

/// Direktori komunitas / organisasi / perkumpulan di Kabupaten Sambas.
///
/// Hero CoverHero (pola pantun) + search & chip pinned + top 2 featured.
class CommunityListPage extends ConsumerStatefulWidget {
  const CommunityListPage({super.key});

  @override
  ConsumerState<CommunityListPage> createState() => _CommunityListPageState();
}

class _CommunityListPageState extends ConsumerState<CommunityListPage> {
  var _category = CommunityCategory.semua;
  var _query = '';
  Timer? _debounce;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logCommunityListOpen());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = value.trim().toLowerCase());
    });
  }

  Future<void> _reload() async {
    final provider = communityOrgListProvider(_category.id, _query);
    ref.invalidate(provider);
    await ref.read(provider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listAsync = ref.watch(communityOrgListProvider(_category.id, _query));
    // Chip pinned berhenti di bawah bar melayang (pola profil publik).
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return FScaffold(
      childPad: false,
      child: ProfileHeroShell(
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go('/explore'),
        backLabel: l10n.commonBack,
        coverHeight: ProfileIdentityHeader.coverHeightOf(
          ProfileHeaderVariant.compact,
          MediaQuery.sizeOf(context).width,
        ),
        title: l10n.exploreCategoryKomunitas,
        // Aksi kanan-atas pola usaha_list_page: riwayat usulan + usul baru.
        actions: [
          ProfileHeroAction(
            icon: FLucideIcons.clipboardList,
            tooltip: l10n.communityProposalsTitle,
            onPress: () => context.push(ExploreRouter.communityProposals.path),
          ),
          ProfileHeroAction(
            icon: FLucideIcons.plus,
            tooltip: l10n.communityContributeTitle,
            onPress: () => context.push('/explore/komunitas/usul'),
          ),
        ],
        // Tombol aksi seragam dengan halaman ber-FHeader biasa (bukan 48dp).
        compactActions: true,
        scrollView: RefreshIndicator(
          onRefresh: _reload,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
            // Clearance pinned: hero overlap ke sini, cover full-bleed
            // tembus ke tepi atas layar (pola profil publik).
            SliverPersistentHeader(
              pinned: true,
              delegate: ProfileBarClearanceHeader(height: barOffset),
            ),
            SliverToBoxAdapter(
              child: OverlapAboveBox(
                overlap: barOffset,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Hero pola pantun (CoverHero kartu inset).
                    CoverHero(
                      asset: 'assets/images/community/hero.webp',
                      title: l10n.exploreCategoryKomunitas,
                      subtitle: l10n.communityListSubtitle,
                      semanticLabel: l10n.communityHeroSemantics,
                    ),
                    // Sorotan: slot, gutter, dan pengisi kosong sama strip Jinye.
                    _FeaturedRow(
                      l10n: l10n,
                      items: communityTopList,
                      onTap: (org) {
                        final kind = org.featuredKind ?? 'lain';
                        unawaited(
                          AnalyticsService.instance.logCommunityFeaturedOpen(
                            kind: kind,
                          ),
                        );
                        if (kind == 'donatur') {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  _FeaturedComingSoonPage(title: org.name),
                            ),
                          );
                          return;
                        }
                        final tab = kind == 'tim' ? 'team' : 'sponsors';
                        context.push(
                          '${AboutRouter.sponsorshipTeam.path}?tab=$tab',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            // Search + chip pinned: menempel di bawah bar melayang saat
            // scroll (stack, pola chip feed beranda). Tanpa clearance
            // internal - clearance sliver sendiri di atas.
            SliverPersistentHeader(
              pinned: true,
              delegate: _SearchChipsHeader(
                searchField: _buildSearchField(l10n),
                chips: _CategoryChips(
                  selected: _category,
                  onSelect: (c) => setState(() => _category = c),
                ),
              ),
            ),
            // Grid hasil filter.
            ...listAsync.when(
              loading: () => [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 48, 16, 16),
                    child: Center(child: FCircularProgress()),
                  ),
                ),
              ],
              error: (_, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _ErrorBody(onRetry: _reload),
                ),
              ],
              data: (page) {
                final items = page.items;
                if (items.isEmpty) {
                  final hasQuery = _query.isNotEmpty ||
                      _category != CommunityCategory.semua;
                  return [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyBody(hasQuery: hasQuery),
                    ),
                  ];
                }
                return [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 8,
                            childAspectRatio: 0.7,
                          ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => _OrgCard(org: items[i]),
                        childCount: items.length,
                      ),
                    ),
                  ),
                ];
              },
            ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    child: FTextField(
      control: FTextFieldControl.managed(
        onChange: (value) => _onSearchChanged(value.text),
      ),
      hint: l10n.communitySearchHint,
      clearable: (value) => value.text.isNotEmpty,
      prefixBuilder: (context, style, variants) => FTextField.prefixIconBuilder(
        context,
        style,
        variants,
        const Icon(FLucideIcons.search),
      ),
    ),
  );
}

/// Delegate pinned: search field + chip kategori menempel di bawah bar
/// melayang saat scroll. Latar opaque (tema) supaya item grid tak tembus.
class _SearchChipsHeader extends SliverPersistentHeaderDelegate {
  const _SearchChipsHeader({required this.searchField, required this.chips});

  final Widget searchField;
  final Widget chips;

  static const double _height = 100; // search 60 + chips 32 + gap 8

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final theme = context.theme;
    return ColoredBox(
      color: theme.colors.background,
      child: Column(children: [searchField, chips, const Gap(8)]),
    );
  }

  @override
  bool shouldRebuild(_SearchChipsHeader oldDelegate) => true;
}

/// Lebar slot sama [JinyeCircleStrip]: 68 = lingkaran + gutter kanan 8.
const double _kFeaturedSlotWidth = 68;
const double _kFeaturedAvatarSize = JinyeCircleRingMetrics.defaultAvatarSize;
const double _kFeaturedStripHeight = 84;
const int _kFeaturedMinSlots = 5;

/// Sorotan di atas listing. Geometri disalin dari strip Jinye
/// (heading, slot 68, gutter 8, pengisi sampai tepi).
class _FeaturedRow extends StatelessWidget {
  const _FeaturedRow({
    required this.l10n,
    required this.items,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final List<CommunityOrg> items;
  final ValueChanged<CommunityOrg> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Text(
              l10n.communityFeaturedSection,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colors.foreground,
                height: 1.2,
              ),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final fitCount =
                  ((constraints.maxWidth / _kFeaturedSlotWidth).floor() + 1)
                      .clamp(_kFeaturedMinSlots, 12);
              final dummyCount = (fitCount - items.length).clamp(0, 12);
              return SizedBox(
                height: _kFeaturedStripHeight,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    for (final org in items)
                      _FeaturedCircle(org: org, onTap: () => onTap(org)),
                    for (var i = 0; i < dummyCount; i++)
                      const _FeaturedDummyCircle(),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

String _coverAssetFor(CommunityOrg org) => switch (org.featuredKind) {
  'tim' => 'assets/images/community/tim.webp',
  'sponsor' => 'assets/images/community/sponsor.webp',
  _ => 'assets/images/placeholder_512.png',
};

/// Satu sorotan. Lebar dan jarak antar lingkaran sama tile Jinye.
class _FeaturedCircle extends StatelessWidget {
  const _FeaturedCircle({required this.org, required this.onTap});

  final CommunityOrg org;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final frame = JinyeCircleRingMetrics.frameDiameter(
      avatarSize: _kFeaturedAvatarSize,
    );
    final ringColor = theme.colors.mutedForeground.withValues(alpha: 0.45);
    final showSoonDot = org.featuredKind == 'donatur';
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: _kFeaturedSlotWidth - 8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              JinyeCircleRingFrame(
                name: org.name,
                imageUrl: org.coverUrl,
                assetUrl: _coverAssetFor(org),
                ringColor: ringColor,
                onlineDot: showSoonDot
                    ? _ComingSoonDot(frameDiameter: frame)
                    : null,
              ),
              const SizedBox(height: 4),
              Text(
                org.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                  height: 1.05,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titik merah di garis cincin. Posisi sama titik presence Jinye.
class _ComingSoonDot extends StatelessWidget {
  const _ComingSoonDot({required this.frameDiameter});

  final double frameDiameter;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    const badge = JinyeCircleRingFrame.addBadgeSize;
    final topLeft = JinyeCircleRingMetrics.strokeBadgeTopLeft(
      frameDiameter: frameDiameter,
      badgeLayoutSize: badge,
    );
    return Positioned(
      left: topLeft.dx,
      top: topLeft.dy,
      child: Semantics(
        label: AppLocalizations.of(context).exploreComingSoon,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colors.destructive,
            border: Border.all(color: theme.colors.background, width: 1.5),
          ),
          child: const SizedBox(width: badge, height: badge),
        ),
      ),
    );
  }
}

/// Slot kosong non-interaktif. Mengisi sisi strip supaya rapat seperti Jinye.
class _FeaturedDummyCircle extends StatelessWidget {
  const _FeaturedDummyCircle();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final border = theme.colors.mutedForeground.withValues(alpha: 0.22);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: _kFeaturedSlotWidth - 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: border, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(1.5),
                child: SizedBox(
                  width: _kFeaturedAvatarSize,
                  height: _kFeaturedAvatarSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colors.muted.withValues(alpha: 0.55),
                    ),
                    child: Icon(
                      FLucideIcons.userRound,
                      size: _kFeaturedAvatarSize * 0.38,
                      color: theme.colors.mutedForeground.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 12,
              child: Center(
                child: Container(
                  width: 28,
                  height: 3,
                  decoration: BoxDecoration(
                    color: theme.colors.muted.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman segera hadir untuk sorotan yang belum punya tujuan.
class _FeaturedComingSoonPage extends StatelessWidget {
  const _FeaturedComingSoonPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Text(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/explore'),
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                FLucideIcons.heart,
                size: 48,
                color: theme.colors.primary,
              ),
              const Gap(16),
              FBadge(
                variant: FBadgeVariant.outline,
                child: Text(l10n.exploreComingSoon),
              ),
              const Gap(12),
              Text(
                title,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(8),
              Text(
                l10n.exploreCategoryUnavailableBody,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onSelect});

  final CommunityCategory selected;
  final ValueChanged<CommunityCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      CommunityCategory.semua: l10n.communityCategoryAll,
      CommunityCategory.seni: l10n.communityCategorySeni,
      CommunityCategory.bahasa: l10n.communityCategoryBahasa,
      CommunityCategory.pendidikan: l10n.communityCategoryPendidikan,
      CommunityCategory.ukm: l10n.communityCategoryUkm,
      CommunityCategory.lain: l10n.communityCategoryLain,
    };
    // Pola chip kategori feed beranda: FBadge pill + GestureDetector,
    // baris scroll horizontal 32px.
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final category = labels.keys.elementAt(i);
          final isSelected = category == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(category),
            child: FBadge(
              variant: isSelected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(labels[category]!),
            ),
          );
        },
      ),
    );
  }
}

/// Kartu komunitas di grid 3 kolom: foto 1:1 rounded (10px) + nama maks
/// 2 baris - seragam dengan UsahaCard dan PlaceCard.
class _OrgCard extends StatelessWidget {
  const _OrgCard({required this.org});

  final CommunityOrg org;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final titleStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w600,
      height: 1.25,
    );
    final titleHeight = (titleStyle.fontSize ?? 12) * 1.25 * 2;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => context.push('/explore/komunitas/${org.slug}'),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _OrgCover(org: org),
                  ),
                  Positioned(
                    left: 4,
                    bottom: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colors.background.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _categoryLabel(l10n, org.category),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (org.isVerified)
                    // Strip nempel pojok kanan-atas cover; rounded mengikuti
                    // sudut cover (kanan-atas 10) + kiri-bawah 6 supaya menyatu.
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colors.background.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.zero,
                            topRight: Radius.circular(10),
                            bottomLeft: Radius.circular(6),
                            bottomRight: Radius.zero,
                          ),
                        ),
                        child: Icon(
                          FLucideIcons.check,
                          size: 12,
                          color: theme.colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Gap(6),
            SizedBox(
              height: titleHeight,
              child: Text(
                org.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, String id) => switch (id) {
    'seni' => l10n.communityCategorySeni,
    'bahasa' => l10n.communityCategoryBahasa,
    'pendidikan' => l10n.communityCategoryPendidikan,
    'ukm' => l10n.communityCategoryUkm,
    _ => l10n.communityCategoryLain,
  };
}

/// Cover kotak 1:1 untuk komunitas: foto URL bila ada, fallback placeholder.
class _OrgCover extends StatelessWidget {
  const _OrgCover({required this.org});

  final CommunityOrg org;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    if (org.logoUrl != null && org.logoUrl!.isNotEmpty) {
      return Image.network(
        org.logoUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallback(theme),
      );
    }
    return _fallback(theme);
  }

  Widget _fallback(FThemeData theme) {
    // ponytail: proto - mock belum punya logo asli, pakai placeholder_512.
    // Saat data nyata: hapus fallback ini, logoUrl wajib terisi.
    return Image.asset('assets/images/placeholder_512.png', fit: BoxFit.cover);
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.users,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            hasQuery ? l10n.communityOrgEmptyQuery : l10n.communityOrgEmpty,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            hasQuery
                ? l10n.communityOrgEmptyQueryHint
                : l10n.communityOrgEmptyHint,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () =>
                context.push(ExploreRouter.communityContribute.path),
            child: Text(l10n.communityContributeTitle),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.circleAlert,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            l10n.communityLoadFailed,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            l10n.communityLoadFailedBody,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () => onRetry(),
            child: Text(l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}
