import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;

/// Satu permainan di hub. Tambah entri baru cukup di [_items].
/// Judul/subtitle diambil dari ARB lewat [id] saat render.
class _Permainan {
  const _Permainan({
    required this.id,
    required this.icon,
    this.path,
    this.coverAsset,
  });

  final String id;
  final IconData icon;

  /// Null = belum tersedia (baris tampil, tap diabaikan).
  final String? path;

  /// Cover WebP opsional (`assets/images/explore_covers/…`).
  final String? coverAsset;
}

const _items = <_Permainan>[
  _Permainan(
    id: 'tujuman',
    icon: FLucideIcons.grid2x2,
    path: '/entertainment/tujuman',
    coverAsset: 'assets/images/explore_covers/permainan_tujuman.svg',
  ),
];

const _permainanHeroAsset = 'assets/images/permainan/hero.webp';

/// Ukuran cover sama daftar artikel ensiklopedia.
const _kCoverSize = 64.0;

({String title, String subtitle}) _labelsFor(
  AppLocalizations l10n,
  String id,
) => switch (id) {
  'tujuman' => (
    title: l10n.tujumanTitle,
    subtitle: l10n.tujumanListSubtitle,
  ),
  _ => (title: id, subtitle: ''),
};

/// Hub Permainan: daftar vertikal (pola item ensiklopedia).
/// Permainan baru tinggal ditambah ke [_items] - halaman ini tidak berubah.
class PermainanListPage extends StatefulWidget {
  const PermainanListPage({super.key});

  @override
  State<PermainanListPage> createState() => _PermainanListPageState();
}

class _PermainanListPageState extends State<PermainanListPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      unawaited(AnalyticsService.instance.logPermainanListOpen());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        title: l10n.permainanTitle,
        compactActions: true,
        scrollView: CustomScrollView(
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: ProfileBarClearanceHeader(height: barOffset),
            ),
            SliverToBoxAdapter(
              child: OverlapAboveBox(
                overlap: barOffset,
                child: CoverHero(
                  asset: _permainanHeroAsset,
                  title: l10n.permainanTitle,
                  subtitle: l10n.permainanHeroSubtitle,
                  semanticLabel: l10n.permainanHeroSemantics,
                ),
              ),
            ),
            if (_items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _PermainanEmpty(l10n: l10n),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  8,
                  12,
                  MediaQuery.paddingOf(context).bottom,
                ),
                sliver: SliverList.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return _PermainanListTile(
                      item: item,
                      onTap: item.path == null
                          ? null
                          : () => context.push(item.path!),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PermainanEmpty extends StatelessWidget {
  const _PermainanEmpty({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FLucideIcons.gamepad2,
              size: 40,
              color: theme.colors.mutedForeground,
            ),
            const Gap(12),
            Text(
              l10n.permainanEmptyTitle,
              textAlign: TextAlign.center,
              style: theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(8),
            Text(
              l10n.permainanEmptySubtitle,
              textAlign: TextAlign.center,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris permainan: cover 64 + judul/subtitle + chevron (mirror ensiklopedia).
class _PermainanListTile extends StatelessWidget {
  const _PermainanListTile({required this.item, this.onTap});

  final _Permainan item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final labels = _labelsFor(l10n, item.id);
    final comingSoon = item.path == null;
    final cover = item.coverAsset;

    return FTappable(
      onPress: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _kCoverSize,
              height: _kCoverSize,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: cover != null
                    ? _PermainanCover(
                        asset: cover,
                        fallbackIcon: item.icon,
                      )
                    : ColoredBox(
                        color: theme.colors.muted,
                        child: Center(
                          child: Icon(
                            item.icon,
                            size: 28,
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    labels.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (comingSoon) ...[
                    const Gap(4),
                    Text(
                      l10n.pantunComingSoon,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ] else if (labels.subtitle.isNotEmpty) ...[
                    const Gap(4),
                    Text(
                      labels.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!comingSoon) ...[
              const Gap(8),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PermainanCover extends StatelessWidget {
  const _PermainanCover({required this.asset, required this.fallbackIcon});

  final String asset;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final fallback = ColoredBox(
      color: theme.colors.muted,
      child: Center(
        child: Icon(
          fallbackIcon,
          size: 28,
          color: theme.colors.mutedForeground,
        ),
      ),
    );
    if (asset.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        asset,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(
      asset,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
