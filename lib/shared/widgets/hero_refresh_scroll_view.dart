import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSliverRefreshControl;
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/user_profile/presentation/widgets/profile_activity_section.dart'
    show ProfileBarClearanceHeader;
import '../../l10n/app_localizations.dart';
import 'profile_hero_shell.dart';

/// Isi [ProfileHeroShell] yang bisa ditarik untuk memuat ulang.
///
/// Bar melayang menutupi tepi atas scroll view, jadi `RefreshIndicator` polos
/// berputar di belakang bar dan tidak terlihat. Widget ini memasang clearance
/// bar sendiri, lalu menampilkan indikator tepat di bawahnya: gaya iOS di
/// iPhone, lingkaran Material di platform lain.
class HeroRefreshScrollView extends StatelessWidget {
  const HeroRefreshScrollView({
    super.key,
    required this.onRefresh,
    required this.slivers,
    this.controller,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
  });

  /// `false` = gagal memuat ulang; pesan singkat ditampilkan di sini.
  final Future<bool> Function() onRefresh;

  /// Isi halaman tanpa clearance bar.
  final List<Widget> slivers;

  final ScrollController? controller;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  /// Jarak tarik jari (Android) sampai refresh terpicu. Bawaan Flutter
  /// 1/6 tinggi layar (~140 px), terasa terlalu panjang.
  static const double pullDistance = 72;

  /// Jarak overscroll (iOS) sampai refresh terpicu. Lebih kecil dari
  /// [pullDistance] karena iOS menahan tarikan kira-kira separuhnya.
  static const double _iosTriggerDistance = 56;
  static const double _iosIndicatorExtent = 48;

  @override
  Widget build(BuildContext context) {
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;
    final platform = Theme.of(context).platform;
    final isApple =
        platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;

    Future<void> refresh() async {
      final ok = await onRefresh();
      if (ok || !context.mounted) return;
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).commonRefreshFailed),
      );
    }

    final scrollView = CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: keyboardDismissBehavior,
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: ProfileBarClearanceHeader(height: barOffset),
        ),
        if (isApple)
          CupertinoSliverRefreshControl(
            refreshTriggerPullDistance: _iosTriggerDistance,
            refreshIndicatorExtent: _iosIndicatorExtent,
            onRefresh: refresh,
          ),
        ...slivers,
      ],
    );
    if (isApple) return scrollView;

    return RefreshIndicator(
      onRefresh: refresh,
      edgeOffset: barOffset,
      displacement: 16,
      child: _ShorterPull(child: scrollView),
    );
  }
}

/// Memperbesar delta tarikan yang dilihat `RefreshIndicator` supaya terpicu
/// setelah [HeroRefreshScrollView.pullDistance]. `RefreshIndicator` tidak
/// punya parameter jarak: ambangnya selalu pecahan tinggi viewport.
class _ShorterPull extends StatelessWidget {
  const _ShorterPull({required this.child});

  final Widget child;

  /// `_kDragContainerExtentPercentage / _kDragSizeFactorLimit` di
  /// `RefreshIndicator`.
  static const double _defaultFraction = 0.25 / 1.5;

  bool _onNotification(BuildContext context, ScrollNotification n) {
    if (n.depth != 0) return false;
    final scale = math.max(
      1.0,
      n.metrics.viewportDimension *
          _defaultFraction /
          HeroRefreshScrollView.pullDistance,
    );
    switch (n) {
      case OverscrollNotification(:final dragDetails?):
        OverscrollNotification(
          metrics: n.metrics,
          context: n.context!,
          dragDetails: dragDetails,
          overscroll: n.overscroll * scale,
          velocity: n.velocity,
        ).dispatch(context);
        return true;
      // Jari berbalik arah: skala sama supaya tarikan bisa dibatalkan.
      case ScrollUpdateNotification(:final dragDetails?, :final scrollDelta?):
        ScrollUpdateNotification(
          metrics: n.metrics,
          context: n.context!,
          dragDetails: dragDetails,
          scrollDelta: scrollDelta * scale,
        ).dispatch(context);
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
        onNotification: (n) => _onNotification(context, n),
        child: child,
      );
}

/// Hasil muat ulang untuk [HeroRefreshScrollView.onRefresh].
Future<bool> refreshSucceeded(Future<Object?> reload) async {
  try {
    await reload;
    return true;
  } catch (_) {
    return false;
  }
}
