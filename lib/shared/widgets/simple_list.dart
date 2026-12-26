import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'interaction_motion.dart';

/// List sederhana pola "Data & Statistik" (`region_statistics_section.dart`):
/// baris custom + `Divider(height: 1)` antar baris, tanpa kartu bordered.
///
/// **Jangan** pasang di dalam [CustomScrollView] / item [SliverList] (scroll
/// vertikal bersarang). Post-frame autoload membaca [ScrollPosition] saat parent
/// belum selesai layout → fatal `parentDataDirty` / null di scheduler (lihat
/// `search_miss_list_page.dart`: [SliverList] + [SimpleListRow]). Scroll luar:
/// [Expanded] dengan tinggi terbatas, atau sliver native.
///
/// Autoload tetap: dipanggil saat scroll mendekati ekor (sisa scroll < 200px)
/// + post-frame fill check untuk daftar yang lebih pendek dari viewport.
///
/// API kompatibel dengan TileGroupList lama: `items`, `hasMore`, `onLoadMore`,
/// `builder` (dulu `tileBuilder`). Row dibangun bebas (pola `_StatisticRow`:
/// InkWell rounded 12, padding vertikal 12, teks + chevron kanan).
///
/// Guard anti dobel-fetch saat listener lebih cepat dari async loadMore.
/// Kalau load selesai tanpa penambahan item (halaman kosong tapi
/// hasMore=true), stop autoload supaya tidak loop tanpa ujung; recovery
/// lewat pull-to-refresh. Retry inline belum ada - gagal autoload diam
/// sampai pull-to-refresh; tambah kalau laporan masuk.
class SimpleList<T> extends StatefulWidget {
  const SimpleList({
    required this.items,
    required this.hasMore,
    required this.onLoadMore,
    required this.builder,
    this.physics = const AlwaysScrollableScrollPhysics(),
    this.padding = EdgeInsets.zero,
    this.controller,
    super.key,
  });

  final List<T> items;
  final bool hasMore;
  final Future<void> Function() onLoadMore;
  final Widget Function(BuildContext context, T item) builder;
  final ScrollPhysics physics;

  /// Padding horizontal daftar. Default 0: halaman sudah `childPad: true`.
  final EdgeInsetsGeometry padding;

  /// Controller eksternal (halaman dengan listener scroll sendiri, mis.
  /// word_list_page). Kalau null, widget buat controller internal.
  final ScrollController? controller;

  @override
  State<SimpleList<T>> createState() => _SimpleListState<T>();
}

class _SimpleListState<T> extends State<SimpleList<T>> {
  ScrollController? _ownedScroll;

  ScrollController get _scroll =>
      widget.controller ?? (_ownedScroll ??= ScrollController());

  /// Guard anti dobel-fetch saat listener lebih cepat dari async loadMore.
  bool _loadingMore = false;

  /// Panjang item saat load terakhir mulai. Kalau load selesai tanpa
  /// penambahan item (halaman kosong tapi hasMore=true), stop autoload
  /// supaya tidak loop request tanpa ujung; recovery lewat pull-to-refresh.
  int _lastLoadStartLength = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoadMore);
    _scheduleFillCheck();
  }

  @override
  void didUpdateWidget(covariant SimpleList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.items.length != oldWidget.items.length ||
        widget.hasMore != oldWidget.hasMore) {
      _scheduleFillCheck();
    }
  }

  @override
  void dispose() {
    _ownedScroll?.dispose();
    super.dispose();
  }

  // Halaman pertama yang lebih pendek dari layar tidak memicu scroll, jadi
  // sisa halaman tidak pernah dimuat. Cek ulang setelah frame selesai.
  void _scheduleFillCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _maybeLoadMore();
    });
  }

  Future<void> _maybeLoadMore() async {
    if (_loadingMore || !widget.hasMore || !_scroll.hasClients) return;
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels >= 200) {
      return;
    }
    _loadingMore = true;
    _lastLoadStartLength = widget.items.length;
    try {
      await widget.onLoadMore();
    } finally {
      _loadingMore = false;
      if (mounted && widget.items.length != _lastLoadStartLength) {
        _scheduleFillCheck();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: _scroll,
      physics: widget.physics,
      padding: widget.padding,
      itemCount: widget.items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) =>
          widget.builder(context, widget.items[index]),
    );
  }
}

/// Baris list sederhana pola `_StatisticRow` (`region_statistics_section.dart`):
/// InkWell rounded 12, padding vertikal 12, judul `body.sm` w600, sub
/// `body.xs2` muted, chevron kanan.
///
/// `leading` opsional (ikon/logo/avatar); pakai kalau memang wajib, kalau
/// tidak cukup teks + chevron. `subtitle` boleh Widget supaya halaman bisa
/// memakai `Text.rich` (mis. status berwarna).
class SimpleListRow extends StatelessWidget {
  const SimpleListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.semanticsLabel,
    super.key,
  });

  final String title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Chevron kanan saat [onTap] ada. Matikan untuk baris dengan aksi sendiri
  /// (mis. kolom hapus Bejelujor).
  final bool showChevron;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final row = Material(
      type: MaterialType.transparency,
      child: PressableRow(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const Gap(12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const Gap(4),
                      DefaultTextStyle.merge(
                        style: theme.typography.body.xs2.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                        child: subtitle!,
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const Gap(8), trailing!],
              if (onTap != null && showChevron) ...[
                const Gap(8),
                Icon(
                  FLucideIcons.chevronRight,
                  size: 20,
                  color: theme.colors.mutedForeground,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (semanticsLabel == null) return row;
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: row,
    );
  }
}

/// Shimmer + `ListView.separated` + `Divider` - sama struktur [SimpleList] /
/// [SimpleListRow], bukan [FTileGroup].
class SimpleListLoadingSkeleton extends StatelessWidget {
  const SimpleListLoadingSkeleton({
    required this.itemCount,
    required this.itemBuilder,
    this.padding = const EdgeInsets.only(bottom: 24),
    super.key,
  });

  final int itemCount;
  final EdgeInsetsGeometry padding;
  final Widget Function(BuildContext context) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: ListView.separated(
            padding: padding,
            itemCount: itemCount,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, _) => itemBuilder(context),
          ),
        ),
      ),
    );
  }
}

/// Leading 40×40 untuk skeleton baris yang punya ikon kotak di data asli.
Widget simpleListSkeletonLeading(
  BuildContext context, {
  required IconData icon,
  Color? iconColor,
}) {
  final theme = context.theme;
  return SizedBox.square(
    dimension: 40,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.muted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 20,
        color: iconColor ?? theme.colors.primary,
      ),
    ),
  );
}
