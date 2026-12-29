import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../bejanjang_lok/bejanjang_lok_launcher.dart';
import '../../../bejanjang_lok/bejanjang_lok_pack.dart';
import '../../../bejanjang_lok/bejanjang_lok_pack_sheet.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show ProfileBarClearanceHeader;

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

/// Bukan route Flutter: dibuka sebagai layar Godot lewat launcher.
const _bejanjangLokPath = 'godot:bejanjang-lok';

/// Hub permainan. Bejanjang Lok hanya staging: flavor prod disembunyikan dulu.
List<_Permainan> get _items => [
  const _Permainan(
    id: 'tujuman',
    icon: FLucideIcons.grid2x2,
    path: '/entertainment/tujuman',
    coverAsset: 'assets/images/explore_covers/permainan_tujuman.svg',
  ),
  const _Permainan(
    id: 'merangkai',
    icon: FLucideIcons.hexagon,
    path: '/entertainment/merangkai',
    coverAsset: 'assets/images/explore_covers/permainan_merangkai.svg',
  ),
  if (BejanjangLokLauncher.listedInHub)
    const _Permainan(
      id: 'bejanjangLok',
      icon: FLucideIcons.landmark,
      path: _bejanjangLokPath,
      coverAsset: 'assets/images/explore_covers/permainan_bejanjang_lok.svg',
    ),
];

const _permainanHeroAsset = 'assets/images/permainan/hero.webp';

/// Ukuran cover sama daftar artikel ensiklopedia.
const _kCoverSize = 64.0;

({String title, String subtitle}) _labelsFor(
  AppLocalizations l10n,
  String id,
) => switch (id) {
  'tujuman' => (title: l10n.tujumanTitle, subtitle: l10n.tujumanListSubtitle),
  'merangkai' => (
    title: l10n.merangkaiTitle,
    subtitle: l10n.merangkaiListSubtitle,
  ),
  'bejanjangLok' => (
    title: l10n.bejanjangLokTitle,
    subtitle: l10n.bejanjangLokListSubtitle,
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

class _PermainanListPageState extends State<PermainanListPage>
    with WidgetsBindingObserver {
  final _packStore = BejanjangLokPackStore();
  var _openingGame = false;
  var _awaitingGameReturn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future<void>.microtask(() {
      unawaited(AnalyticsService.instance.logPermainanListOpen());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !_awaitingGameReturn) return;
    _awaitingGameReturn = false;
    if (mounted) setState(() => _openingGame = false);
  }

  Future<void> _open(String path) async {
    if (path != _bejanjangLokPath) {
      unawaited(context.push(path));
      return;
    }
    if (!BejanjangLokLauncher.listedInHub || _openingGame) return;
    setState(() => _openingGame = true);
    unawaited(AnalyticsService.instance.logBejanjangLokOpen(city: _packStore.city));
    final pack = await _preparePack();
    if (!mounted || pack == null) return;
    final opened = await BejanjangLokLauncher.open(
      pack,
      city: _packStore.city,
    );
    if (!mounted) return;
    if (!opened) {
      setState(() => _openingGame = false);
      await showAppErrorSheet(
        context,
        message: AppLocalizations.of(context).bejanjangLokUpdateFailed,
      );
      return;
    }
    // Overlay tetap sampai game menutupi layar, biar tap tidak tembus
    // di jeda antara startActivity dan Godot siap.
    _awaitingGameReturn = true;
    unawaited(
      Future<void>.delayed(const Duration(seconds: 4), () {
        if (!mounted || !_awaitingGameReturn) return;
        _awaitingGameReturn = false;
        setState(() => _openingGame = false);
      }),
    );
  }

  /// Path paket peta di perangkat. Belum ada, atau ada versi baru: tawarkan
  /// unduhan dulu. Null = pengguna batal.
  Future<String?> _preparePack() async {
    final (:path, :update) = await _packStore.check(
      canUpdate: !BejanjangLokLauncher.engineRunning,
    );
    if (path != null && update == null) return path;
    if (!mounted) return null;
    setState(() => _openingGame = false);
    final pack = await showBejanjangLokPackSheet(
      context,
      store: _packStore,
      installed: path,
      update: update,
    );
    if (mounted && pack != null) setState(() => _openingGame = true);
    return pack;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;
    return Stack(
      children: [
        FScaffold(
          childPad: false,
          child: ProfileHeroShell(
            showBack: true,
            onBack: () =>
                context.canPop() ? context.pop() : context.go('/explore'),
            backLabel: l10n.commonBack,
            coverHeight: CoverHero.heightOf(MediaQuery.sizeOf(context).width),
            coverBleedsUnderStatusBar: false,
            title: l10n.permainanTitle,
            compactActions: true,
            scrollView: CustomScrollView(
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileBarClearanceHeader(height: barOffset),
                ),
                SliverToBoxAdapter(
                  child: CoverHero(
                    asset: _permainanHeroAsset,
                    title: l10n.permainanTitle,
                    subtitle: l10n.permainanHeroSubtitle,
                    semanticLabel: l10n.permainanHeroSemantics,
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
                          onTap: item.path == null || _openingGame
                              ? null
                              : () => _open(item.path!),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (_openingGame)
          Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: theme.colors.background.withValues(alpha: 0.78),
                child: SafeArea(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FCircularProgress(),
                        const Gap(8),
                        Text(
                          l10n.bejanjangLokOpening,
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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
                    ? _PermainanCover(asset: cover, fallbackIcon: item.icon)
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
