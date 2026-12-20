import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

import '../../core/theme/icon_button_shapes.dart';
import '../../core/widgets/notification_header_action.dart' show UnreadBadge;
import 'floating_overlay_icon_button.dart';
import 'profile_identity_header.dart' show ProfileIdentityHeader;

/// Satu aksi ikon di bar melayang [ProfileHeroShell].
class ProfileHeroAction {
  const ProfileHeroAction({
    required this.icon,
    required this.tooltip,
    required this.onPress,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPress;

  /// 0 = tanpa badge. >99 tampil "99+".
  final int badgeCount;
}

/// Peak alpha latar tombol/grup aksi di atas cover: tembus foto, ikon tetap
/// terbaca. Saat bar solid (t→1) fill jadi 0 lewat `(1 - t) * peak`.
const double _overlayFillPeak = 0.3;

/// Halaman dengan cover + bar aksi melayang di atasnya.
///
/// Default ([coverBleedsUnderStatusBar] = true): cover tembus status bar
/// (profil). Saat false (list [CoverHero] inset): bar di atas bg halaman;
/// status bar icon ikut tema. Tombol mengambang lalu melebur jadi bar solid
/// berjudul saat cover tergulir. Hanya bar yang bergantung posisi scroll -
/// isi ([scrollView]) dikirim utuh supaya tidak rebuild per frame.
class ProfileHeroShell extends StatefulWidget {
  const ProfileHeroShell({
    super.key,
    required this.scrollView,
    required this.title,
    this.titleWidget,
    this.barAccessory,
    this.actions = const [],
    this.headerTrailing,
    this.showBack = false,
    this.onBack,
    this.backLabel = '',
    this.coverHeight = 160,
    this.compactActions = false,
    this.coverBleedsUnderStatusBar = true,
  });

  /// Isi halaman (scroll view). Harus mulai dari offset 0 di tepi atas layar.
  final Widget scrollView;

  /// Judul bar saat solid (nama tampilan profil). Diabaikan bila
  /// [titleWidget] non-null.
  final String title;

  /// Judul kustom selalu tampil (mis. [BrandWordmark] di tab Profil).
  /// Rata kiri, tanpa fade scroll.
  final Widget? titleWidget;

  /// Widget di antara judul dan aksi kanan (mis. leveling compact).
  final Widget? barAccessory;

  final List<ProfileHeroAction> actions;

  /// Widget kanan pola [FHeader] suffixes (mis. [NotificationHeaderAction]).
  /// Dibungkus [FHeaderData]; inset horizontal sama padding tema FHeader.
  final Widget? headerTrailing;

  final bool showBack;
  final VoidCallback? onBack;

  /// Label aksesibilitas tombol kembali (ARB `commonBack`).
  final String backLabel;

  /// Tinggi cover penuh (lebar / rasio asset). Sama dengan
  /// [ProfileIdentityHeader.coverHeightOf] atau [CoverHero.heightOf].
  final double coverHeight;

  /// Kecilkan tombol aksi ke ukuran `FHeaderAction` supaya seragam dengan
  /// halaman ber-`FHeader` biasa. Default `false` (ukuran sentuh 48).
  final bool compactActions;

  /// true = cover full-bleed di bawah status bar (profil). false = cover
  /// inset di bawah clearance; ikon status bar ikut brightness tema.
  final bool coverBleedsUnderStatusBar;

  /// Tinggi bar di luar status bar.
  static const double barHeight = ProfileIdentityHeader.actionBarHeight;

  @override
  State<ProfileHeroShell> createState() => _ProfileHeroShellState();
}

class _ProfileHeroShellState extends State<ProfileHeroShell> {
  /// 0 = cover penuh (bar transparan), 1 = bar solid.
  final _t = ValueNotifier<double>(0);

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    // depth 0 = scroll utama halaman; chip horizontal di dalamnya diabaikan.
    if (notification.depth != 0) return false;
    _sync(notification.metrics);
    return false;
  }

  /// Ganti filter memangkas isi grid: offset di-clamp balik tanpa drag,
  /// jadi tak ada [ScrollNotification]. `ScrollMetricsNotification` tetap
  /// terkirim saat metrics berubah - tanpa ini bar bisa nyangkut solid
  /// (t = 1) padahal sudah kembali ke atas = area bar tampak gelap.
  bool _onMetricsChanged(ScrollMetricsNotification notification) {
    if (notification.depth != 0) return false;
    _sync(notification.metrics);
    return false;
  }

  void _sync(ScrollMetrics metrics) {
    final range = widget.coverHeight - ProfileHeroShell.barHeight;
    final t = range <= 0 ? 1.0 : (metrics.pixels / range).clamp(0.0, 1.0);
    if ((t - _t.value).abs() > 0.005) _t.value = t;
  }

  SystemUiOverlayStyle _overlayStyle(BuildContext context, double t) {
    if (!widget.coverBleedsUnderStatusBar) {
      // Bar di atas bg halaman: ikon status bar ikut tema.
      final darkBg = context.theme.colors.background.computeLuminance() < 0.5;
      return darkBg ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    }
    // Di atas cover full-bleed: paksa ikon terang.
    final light =
        t < 0.5 || context.theme.colors.background.computeLuminance() < 0.5;
    return light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: _t,
      builder: (context, t, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle(context, t),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NotificationListener<ScrollMetricsNotification>(
              onNotification: _onMetricsChanged,
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScroll,
                // Instance widget stabil: Stack rebuild per frame tidak
                // membangun ulang subtree isi halaman.
                child: widget.scrollView,
              ),
            ),
            Positioned(top: 0, left: 0, right: 0, child: _buildBar(context, t)),
          ],
        ),
      ),
    );
  }

  Widget _buildBar(BuildContext context, double t) {
    final theme = context.theme;
    final topInset = MediaQuery.paddingOf(context).top;
    // Kiri/kanan 12 = padding tema FHeader (app.dart), sama tab Home/Explore.
    // Vertikal: pad atas 4 / bawah 6 sama FHeader supaya pusat ikon sejajar.
    const horizontalPad = 12.0;
    return Container(
      height: topInset + ProfileHeroShell.barHeight,
      padding: EdgeInsets.only(
        top: topInset + 4,
        left: horizontalPad,
        right: horizontalPad,
        bottom: 6,
      ),
      alignment: Alignment.centerLeft,
      // Tanpa border bawah: saat chip filter pin di bawah bar (profil
      // publik), garis di sini menempel di atas chip dan terlihat seperti
      // hairline ganda. Latar opaque sudah cukup memisahkan bar dari isi.
      decoration: BoxDecoration(
        // Inset / FHeader-like: bar selalu solid. Full-bleed: fade saat scroll.
        color: theme.colors.background.withValues(
          alpha: widget.coverBleedsUnderStatusBar ? t : 1,
        ),
      ),
      child: Row(
        children: [
          if (widget.showBack)
            _button(
              context,
              t,
              icon: FLucideIcons.arrowLeft,
              tooltip: widget.backLabel,
              onPress: widget.onBack ?? () {},
            ),
          Expanded(child: _buildTitleSlot(context, theme, t)),
          if (widget.barAccessory != null && !_expandBarAccessory) ...[
            const SizedBox(width: 8),
            widget.barAccessory!,
          ],
          if (widget.headerTrailing != null) _headerTrailing(context),
          if (widget.actions.isNotEmpty)
            widget.compactActions
                ? _ActionGroup(fill: _overlayFill(t), actions: widget.actions)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final action in widget.actions)
                        _button(
                          context,
                          t,
                          icon: action.icon,
                          tooltip: action.tooltip,
                          onPress: action.onPress,
                          badgeCount: action.badgeCount,
                        ),
                    ],
                  ),
        ],
      ),
    );
  }

  /// Judul kosong + accessory = accessory isi Expanded (Lv lebih lebar).
  bool get _expandBarAccessory =>
      widget.barAccessory != null &&
      widget.titleWidget == null &&
      widget.title.trim().isEmpty;

  Widget _buildTitleSlot(BuildContext context, FThemeData theme, double t) {
    if (_expandBarAccessory) {
      return Align(
        alignment: Alignment.centerLeft,
        child: widget.barAccessory!,
      );
    }
    if (widget.titleWidget != null) {
      // Sama FHeader root: BETA di BrandWordmark mewarisi titleTextStyle
      // (display.xl2). Tanpa ini font BETA beda dari tab Home/Explore.
      final headerStyle = theme.headerStyles.resolve({
        FHeaderVariant.root,
        context.platformVariant,
      });
      return Align(
        alignment: Alignment.centerLeft,
        child: DefaultTextStyle.merge(
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
          softWrap: false,
          style: headerStyle.titleTextStyle,
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: false,
            applyHeightToLastDescent: false,
          ),
          child: widget.titleWidget!,
        ),
      );
    }
    // Selalu Opacity (bukan swap shrink): ganti widget di t==0
    // bikin bar/aksi loncat 1 frame. Semantik off saat cover penuh
    // (nama sudah di header identitas).
    return ExcludeSemantics(
      excluding: t < 0.05,
      child: Opacity(
        opacity: t,
        child: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: theme.typography.body.md.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// [FHeaderAction] butuh ancestor [FHeaderData] (sama ChatPingAction).
  Widget _headerTrailing(BuildContext context) {
    final style = context.theme.headerStyles.resolve({
      FHeaderVariant.root,
      context.platformVariant,
    });
    return FHeaderData(
      actionStyle: style.actionStyle,
      child: widget.headerTrailing!,
    );
  }

  /// Fill overlay tombol: 0 bila cover tidak tembus status bar (bar di atas
  /// bg halaman = gaya FHeader home). Peak hanya untuk cover full-bleed.
  double _overlayFill(double t) {
    if (!widget.coverBleedsUnderStatusBar) return 0;
    return (1 - t) * _overlayFillPeak;
  }

  Widget _button(
    BuildContext context,
    double t, {
    required IconData icon,
    String? tooltip,
    required VoidCallback onPress,
    int badgeCount = 0,
  }) {
    // Inset cover / FHeader-like: selalu compact (ikon 22, tap ~44) seperti
    // actionStyle home (app.dart padding 5).
    final likeHeader =
        widget.compactActions || !widget.coverBleedsUnderStatusBar;
    final iconSize = likeHeader ? 22.0 : 20.0;
    final fill = _overlayFill(t);
    final showBadge = badgeCount > 0;
    final iconChild = SizedBox(
      width: iconSize,
      height: iconSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Icon(icon, size: iconSize),
          if (showBadge)
            Positioned(
              top: -6,
              right: -8,
              child: UnreadBadge(count: badgeCount),
            ),
        ],
      ),
    );

    // IconButton + style shared dengan peta saat cover bleed. Saat inset,
    // fill 0 = tampak FHeaderAction (tanpa kartu melayang).
    return IconButton(
      tooltip: tooltip,
      onPressed: onPress,
      visualDensity: likeHeader
          ? VisualDensity.compact
          : VisualDensity.standard,
      padding: likeHeader ? const EdgeInsets.all(5) : const EdgeInsets.all(8),
      constraints: likeHeader
          ? const BoxConstraints(minWidth: 44, minHeight: 44)
          : null,
      style: floatingOverlayIconButtonStyle(context, fill: fill).copyWith(
        tapTargetSize: likeHeader
            ? MaterialTapTargetSize.shrinkWrap
            : MaterialTapTargetSize.padded,
        elevation: WidgetStatePropertyAll(fill > 0 ? 2 * fill : 0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      icon: iconChild,
    );
  }
}

/// Grup aksi kanan: satu latar melayang (fill + elevation) untuk semua
/// tombol - gap antar tombol jadi bagian container sama, bukan dua kotak
/// terpisah. Saat bar solid (t = 1) fill memudar, tampak seperti suffixes
/// `FHeader` biasa.
class _ActionGroup extends StatelessWidget {
  const _ActionGroup({required this.fill, required this.actions});

  /// 0 = gaya FHeader (tanpa kartu melayang). >0 = overlay di atas cover.
  final double fill;
  final List<ProfileHeroAction> actions;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final action in actions)
          IconButton(
            tooltip: action.tooltip,
            onPressed: action.onPress,
            visualDensity: VisualDensity.compact,
            // Padding 5 = FHeaderAction home (app.dart).
            padding: const EdgeInsets.all(5),
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            style: const ButtonStyle(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: action.badgeCount > 0
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(action.icon, size: 22),
                        Positioned(
                          top: -6,
                          right: -8,
                          child: UnreadBadge(count: action.badgeCount),
                        ),
                      ],
                    ),
                  )
                : Icon(action.icon, size: 22),
          ),
      ],
    );
    if (fill <= 0) return row;
    return Material(
      // Latar grup: square rounded + fill memudar saat bar solid.
      color: theme.colors.background.withValues(alpha: fill),
      elevation: 2 * fill,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(kIconButtonOverlayRadius),
      child: row,
    );
  }
}
