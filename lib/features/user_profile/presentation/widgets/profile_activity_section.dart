import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/network_providers.dart';
import '../../../activity/domain/entities/feed_activity_item.dart';
import '../../../activity/presentation/providers/activity_feed_providers.dart';
import '../../../activity/presentation/widgets/activity_feed_list_divider.dart';
import '../../../activity/presentation/widgets/activity_feed_tile.dart';
import '../../../../shared/profile/avatar_upload_service.dart';
import '../../domain/entities/public_profile.dart';
import '../../domain/failures/user_profile_failure.dart';
import '../../domain/public_activity_mapper.dart';
import '../providers/user_profile_providers.dart';
import '../../../../l10n/app_localizations.dart';
import 'avatar_visibility_sheet.dart';

/// Chip aktivitas profil publik (#562): Semua | Bekesah | Kamus | Eksplorasi.
///
/// `wireKind` = query `kind` API; null = mode merge (tanpa filter).
enum ProfileActivityFilter {
  all(null),
  sosial('sosial'),
  kamus('kamus'),
  explore('explore');

  const ProfileActivityFilter(this.wireKind);

  final String? wireKind;
}

/// Sub-chip saat [ProfileActivityFilter.explore] aktif.
enum ProfileExploreSubtype {
  all(null),
  place('place'),
  usaha('usaha'),
  cuisine('cuisine'),
  event('event'),
  karya('karya'),
  article('article'),
  tuturAdat('tutur_adat'),
  community('community'),
  pantun('pantun'),
  layanan('layanan'),
  bejelujor('bejelujor');

  const ProfileExploreSubtype(this.wireType);

  final String? wireType;

  static const gapBelowPrimary = 6.0;
}

/// Label chip filter utama.
String profileActivityFilterLabel(
  AppLocalizations l10n,
  ProfileActivityFilter filter,
) => switch (filter) {
  ProfileActivityFilter.all => l10n.profileActivityFilterAll,
  ProfileActivityFilter.sosial => l10n.profileActivityFilterSosial,
  ProfileActivityFilter.kamus => l10n.profileActivityFilterKamus,
  ProfileActivityFilter.explore => l10n.profileActivityFilterExplore,
};

String profileExploreSubtypeLabel(
  AppLocalizations l10n,
  ProfileExploreSubtype subtype,
) => switch (subtype) {
  ProfileExploreSubtype.all => l10n.profileExploreSubtypeAll,
  ProfileExploreSubtype.place => l10n.profileExploreSubtypePlace,
  ProfileExploreSubtype.usaha => l10n.profileExploreSubtypeUsaha,
  ProfileExploreSubtype.cuisine => l10n.profileExploreSubtypeCuisine,
  ProfileExploreSubtype.event => l10n.profileExploreSubtypeEvent,
  ProfileExploreSubtype.karya => l10n.profileExploreSubtypeKarya,
  ProfileExploreSubtype.article => l10n.profileExploreSubtypeArticle,
  ProfileExploreSubtype.tuturAdat => l10n.profileExploreSubtypeTuturAdat,
  ProfileExploreSubtype.community => l10n.profileExploreSubtypeCommunity,
  ProfileExploreSubtype.pantun => l10n.profileExploreSubtypePantun,
  ProfileExploreSubtype.layanan => l10n.profileExploreSubtypeLayanan,
  ProfileExploreSubtype.bejelujor => l10n.profileExploreSubtypeBejelujor,
};

/// Tinggi blok chip (baris 1 + opsional baris 2 eksplorasi).
double profileActivityChipBlockHeight({
  required bool showExploreSubtypes,
}) =>
    ProfileActivityChips.height +
    (showExploreSubtypes
        ? ProfileExploreSubtype.gapBelowPrimary + ProfileExploreSubChips.height
        : 0);

/// Baris chip kategori. Dipakai di delegate pinned dan di test.
class ProfileActivityChips extends StatelessWidget {
  const ProfileActivityChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ProfileActivityFilter selected;
  final ValueChanged<ProfileActivityFilter> onChanged;

  /// Tinggi baris chip (dipakai delegate pinned).
  static const double height = 32;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('profile_activity_chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
        itemCount: ProfileActivityFilter.values.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final filter = ProfileActivityFilter.values[i];
          final isSelected = filter == selected;
          // Pill rounded sama chip label Seksual ([FBadge]), bukan FButton.
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(filter),
            child: FBadge(
              variant: isSelected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(
                profileActivityFilterLabel(
                  AppLocalizations.of(context),
                  filter,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Baris sub-chip eksplorasi (profil #562).
class ProfileExploreSubChips extends StatelessWidget {
  const ProfileExploreSubChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final ProfileExploreSubtype selected;
  final ValueChanged<ProfileExploreSubtype> onChanged;

  static const double height = 32;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('profile_explore_sub_chips'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
        itemCount: ProfileExploreSubtype.values.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final subtype = ProfileExploreSubtype.values[i];
          final isSelected = subtype == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(subtype),
            child: FBadge(
              variant: isSelected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(
                profileExploreSubtypeLabel(
                  AppLocalizations.of(context),
                  subtype,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Spacer pinned setinggi bar melayang (status bar + aksi).
///
/// Chip aktivitas PIN di bawah spacer ini - jangan cadangkan `topOffset`
/// di dalam [ProfileActivityChipsHeader] (itu bikin gap besar antara chip
/// dan item pertama, atau antara lencana dan judul).
///
/// Spacer pin di bawah bar melayang. Transparan saat cover masih penuh;
/// [colors.background] saat [overlapsContent] supaya seragam dengan strip chip.
class ProfileBarClearanceHeader extends SliverPersistentHeaderDelegate {
  ProfileBarClearanceHeader({required this.height});

  final double height;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    if (!overlapsContent) {
      return SizedBox(height: height);
    }
    return ColoredBox(
      color: context.theme.colors.background,
      child: SizedBox(height: height),
    );
  }

  @override
  bool shouldRebuild(ProfileBarClearanceHeader oldDelegate) =>
      oldDelegate.height != height;
}

/// Gambar anak [overlap] px ke atas (masuk spacer clearance) sambil
/// memperpendek tinggi layout sebesar itu - hilangkan gap Lencana → judul.
class OverlapAboveBox extends SingleChildRenderObjectWidget {
  const OverlapAboveBox({super.key, required this.overlap, required Widget child})
    : super(child: child);

  final double overlap;

  @override
  RenderOverlapAboveBox createRenderObject(BuildContext context) =>
      RenderOverlapAboveBox(overlap: overlap);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderOverlapAboveBox renderObject,
  ) {
    renderObject.overlap = overlap;
  }
}

/// Layout = tinggi anak − [overlap]; paint/hit-test anak digeser ke atas.
class RenderOverlapAboveBox extends RenderProxyBox {
  RenderOverlapAboveBox({required this._overlap});

  double _overlap;
  double get overlap => _overlap;
  set overlap(double value) {
    if (_overlap == value) return;
    _overlap = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    final childSize = child.size;
    final lift = _overlap.clamp(0.0, childSize.height);
    size = constraints.constrain(
      Size(childSize.width, childSize.height - lift),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final lift = _overlap.clamp(0.0, child!.size.height);
    context.paintChild(child!, offset + Offset(0, -lift));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (child == null) return false;
    final lift = _overlap.clamp(0.0, child!.size.height);
    return result.addWithPaintOffset(
      offset: Offset(0, -lift),
      position: position,
      hitTest: (result, transformed) =>
          child!.hitTest(result, position: transformed),
    );
  }
}

/// Delegate pinned: chip kategori (+ judul yang collapse).
///
/// Pin di bawah [ProfileBarClearanceHeader]. Latar opaque wajib - tanpa itu
/// item feed tembus di belakang chip.
class ProfileActivityChipsHeader extends SliverPersistentHeaderDelegate {
  ProfileActivityChipsHeader({
    required this.child,
    this.title,
    // body.sm touch: fontSize 14 × height 1.25 ≈ 18 (selaras feed beranda).
    this.titleHeight = 18,
    this.titleGap = 8,
    this.topInset = 0,
    this.chipBlockHeight = ProfileActivityChips.height,
  });

  final Widget child;

  /// Tinggi area chip (bisa 2 baris saat sub-chip eksplorasi).
  final double chipBlockHeight;

  /// Judul section yang collapse saat pinned (mis. "Aktivitas terbaru").
  final Widget? title;

  /// Tinggi area title untuk perhitungan collapse.
  final double titleHeight;

  /// Jarak judul section ke baris chip.
  final double titleGap;

  /// Padding atas judul (profil: rapat ke chip penutur).
  final double topInset;

  static const double _bottomGap = 8;

  double get _titleBlock =>
      title == null ? 0.0 : topInset + titleHeight + titleGap;

  @override
  double get minExtent => chipBlockHeight + _bottomGap;

  @override
  double get maxExtent => _titleBlock + chipBlockHeight + _bottomGap;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = context.theme;
    // Tinggi child HARUS = layoutExtent (maxExtent - scrollOffset, clamp
    // ke minExtent). Kalau Column MainAxisSize.min lebih pendek dari
    // maxExtent (mis. _titleGap dihitung tapi tidak dirender), Flutter
    // assert: layoutExtent > paintExtent.
    final currentExtent =
        (maxExtent - shrinkOffset).clamp(minExtent, maxExtent);
    final titleVisibleHeight =
        (currentExtent - minExtent).clamp(0.0, _titleBlock);
    final titleOpacity = _titleBlock == 0
        ? 0.0
        : (titleVisibleHeight / _titleBlock).clamp(0.0, 1.0);

    // Tanpa boxShadow: blur 8 + alpha foreground di atas background bikin strip
    // abu tipis (terasa tidak sama feed). Pemisah cukup border bawah chip.
    return SizedBox(
      height: currentExtent,
      child: ColoredBox(
        color: theme.colors.background,
        child: Column(
            children: [
              if (title != null && titleVisibleHeight > 0)
                SizedBox(
                  height: titleVisibleHeight,
                  // Collapse: parent lebih pendek dari _titleBlock. Align biasa
                  // mengecilkan SizedBox anak → Column (titleHeight+_titleGap)
                  // overflow. OverflowBox jaga layout penuh; ClipRect potong
                  // visual dari atas (align bawah).
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.bottomLeft,
                      minHeight: _titleBlock,
                      maxHeight: _titleBlock,
                      child: SizedBox(
                        height: _titleBlock,
                        child: Opacity(
                          opacity: titleOpacity,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (topInset > 0)
                                SizedBox(height: topInset),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: SizedBox(
                                  height: titleHeight,
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: title,
                                  ),
                                ),
                              ),
                              SizedBox(height: titleGap),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: theme.colors.border, width: 0.5),
                  ),
                ),
                child: child,
              ),
              const SizedBox(height: _bottomGap),
            ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(ProfileActivityChipsHeader oldDelegate) =>
      oldDelegate.child != child ||
      oldDelegate.title != title ||
      oldDelegate.titleHeight != titleHeight ||
      oldDelegate.titleGap != titleGap ||
      oldDelegate.topInset != topInset ||
      oldDelegate.chipBlockHeight != chipBlockHeight;
}

/// Isi feed aktivitas sesuai filter terpilih.
///
/// - "Semua": [activityAsync] (mode merge, tanpa pagination).
/// - Kategori lain: [publicActivityByKindProvider]; skeleton saat pertama
///   dimuat (chips tetap aktif - pelajaran bug #193).
class ProfileActivityList extends ConsumerWidget {
  const ProfileActivityList({
    super.key,
    required this.username,
    required this.profile,
    required this.filter,
    required this.exploreSubtype,
    required this.activityAsync,
    required this.onRetry,
    required this.showCta,
    this.isOwnProfile = false,
  });

  final String username;
  final PublicProfile profile;
  final ProfileActivityFilter filter;
  final ProfileExploreSubtype exploreSubtype;
  final AsyncValue<List<PublicActivityItem>> activityAsync;
  final VoidCallback onRetry;
  final bool showCta;
  final bool isOwnProfile;

  Future<void> _toggleAvatarVisibility(
    BuildContext context,
    WidgetRef ref,
    PublicActivityItem item,
  ) async {
    final next = await showAvatarItemVisibilitySheet(
      context,
      isOwnerOnly: item.isOwnerOnly,
    );
    if (next == null || !context.mounted) return;
    final res = await AvatarUploadService(
      ref.read(dioProvider),
    ).updateActivityVisibility(item.id, next);
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    await res.match(
      (err) async {
        showFToast(context: context, title: Text(err));
      },
      (updated) async {
        ref.invalidate(publicActivityProvider(username));
        await ref
            .read(responseCacheStoreProvider)
            .deleteByPrefix('GET|/api/v1/activity');
        ref.invalidate(activityFeedProvider);
        if (!context.mounted) return;
        showFToast(
          context: context,
          title: Text(
            updated == 'owner_only'
                ? l10n.profileAvatarVisibilityUpdatedPrivate
                : l10n.profileAvatarVisibilityUpdatedPublic,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (filter == ProfileActivityFilter.all) {
      return activityAsync.when(
        loading: () => const ProfileActivityListSkeleton(),
        error: (err, _) => _ErrorBox(
          message: err is UserProfileFailure
              ? err.message
              : l10n.profileActivityLoadFailed,
          onRetry: onRetry,
        ),
        data: (items) => _ActivityList(
          items: items,
          profile: profile,
          showCta: showCta,
          isOwnProfile: isOwnProfile,
          onToggleAvatarVisibility: (item) =>
              _toggleAvatarVisibility(context, ref, item),
          emptyLabel: l10n.profileActivityEmpty,
        ),
      );
    }

    final kind = filter.wireKind!;
    final exploreType = filter == ProfileActivityFilter.explore
        ? exploreSubtype.wireType
        : null;
    return ref
        .watch(
          publicActivityByKindProvider(
            username,
            kind,
            exploreType: exploreType,
          ),
        )
        .when(
          loading: () => const ProfileActivityListSkeleton(),
          error: (err, _) => _ErrorBox(
            message: err is UserProfileFailure
                ? err.message
                : l10n.profileActivityLoadFailed,
            onRetry: () => ref.invalidate(
              publicActivityByKindProvider(
                username,
                kind,
                exploreType: exploreType,
              ),
            ),
          ),
          data: (state) => _ActivityList(
            items: state.items,
            profile: profile,
            showCta: showCta,
            isOwnProfile: isOwnProfile,
            onToggleAvatarVisibility: (item) =>
                _toggleAvatarVisibility(context, ref, item),
            emptyLabel: l10n.profileActivityEmptyFiltered(
              profileActivityFilterLabel(l10n, filter).toLowerCase(),
            ),
          ),
        );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.items,
    required this.profile,
    required this.showCta,
    required this.emptyLabel,
    this.isOwnProfile = false,
    this.onToggleAvatarVisibility,
  });

  final List<PublicActivityItem> items;
  final PublicProfile profile;
  final bool showCta;
  final String emptyLabel;
  final bool isOwnProfile;
  final ValueChanged<PublicActivityItem>? onToggleAvatarVisibility;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          emptyLabel,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          ActivityFeedTile(
            item: mapPublicActivityToFeed(items[i], profile),
            showCta: showCta,
          ),
          if (isOwnProfile && items[i].kind == 'avatar_update')
            Padding(
              padding: const EdgeInsets.fromLTRB(44, 0, 4, 8),
              child: Row(
                children: [
                  if (items[i].isOwnerOnly) ...[
                    FBadge(
                      variant: FBadgeVariant.secondary,
                      child: Text(l10n.profileAvatarVisibilityOwnerOnlyBadge),
                    ),
                    const Gap(8),
                  ],
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onToggleAvatarVisibility?.call(items[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            items[i].isOwnerOnly
                                ? FLucideIcons.eye
                                : FLucideIcons.eyeOff,
                            size: 14,
                            color: theme.colors.mutedForeground,
                          ),
                          const Gap(4),
                          Text(
                            items[i].isOwnerOnly
                                ? l10n.profileAvatarVisibilityShowAction
                                : l10n.profileAvatarVisibilityHideAction,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (i != items.length - 1)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: ActivityFeedListDivider(),
            ),
        ],
      ],
    );
  }
}

/// Skeleton daftar aktivitas profil - pola sama feed beranda (#193).
/// Dipakai saat filter berubah / fetch pertama; chips tetap aktif di luar.
class ProfileActivityListSkeleton extends StatelessWidget {
  const ProfileActivityListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.colors.background.computeLuminance() < 0.5;
    final muted = theme.colors.muted;
    final l10n = AppLocalizations.of(context);
    final placeholder = FeedActivityItem(
      id: 'skeleton',
      kind: FeedActivityKind.comment,
      createdAt: DateTime.now().toIso8601String(),
      body: l10n.dictActivitySkeletonLine,
      actor: FeedActivityActor(
        username: 'warga',
        displayName: l10n.dictCitizenFallback,
      ),
      subtitle: l10n.dictActivitySkeletonSubtitle,
    );

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: isDark
            ? muted.withValues(alpha: 0.35)
            : const Color(0xFFE7E7EA),
        highlightColor: isDark
            ? muted.withValues(alpha: 0.55)
            : const Color(0xFFF4F4F5),
        duration: const Duration(milliseconds: 1500),
      ),
      child: IgnorePointer(
        child: Column(
          children: [
            for (var i = 0; i < itemCount; i++) ...[
              ActivityFeedTile(item: placeholder, showCta: false),
              if (i != itemCount - 1)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: ActivityFeedListDivider(),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FAlert(variant: FAlertVariant.destructive, title: Text(message)),
        const Gap(8),
        FButton(
          variant: FButtonVariant.outline,
          onPress: onRetry,
          child: Text(AppLocalizations.of(context).commonRetry),
        ),
      ],
    );
  }
}
