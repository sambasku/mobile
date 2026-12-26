import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../shared/widgets/interaction_motion.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/baleho/baleho_router.dart';
import '../../features/baleho/presentation/utils/open_baleho_history.dart';
import '../../features/contribution/presentation/utils/open_verifier_contribute.dart';
import '../../features/notification/presentation/providers/notification_providers.dart';
import '../../l10n/app_localizations.dart';
import '../theme/theme_mode_controller.dart';
import '../widgets/brand_logo.dart';
import '../widgets/header_action_icon.dart';
import '../widgets/notification_header_action.dart';
import '../widgets/search_header_action.dart';

/// Sidebar shell landscape (#373): logo + titik tiga (menu aksi header) +
/// item navigasi, supaya area utama bebas header. Menu memuat SEMUA action
/// header: global (notifikasi, tema) dan khusus tab aktif.
class ShellSidebar extends ConsumerWidget {
  const ShellSidebar({
    super.key,
    required this.currentIndex,
    required this.tabs,
    required this.onSelect,
  });

  final int currentIndex;
  final List<({Widget icon, String label})> tabs;
  final ValueChanged<int> onSelect;

  /// Posisi tab di shell (urutan `tabs` di `_HomeShell`).
  static const balehoTab = 2;
  static const contributeTab = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FSidebar.raw(
      // Default FSidebar memberi padding atas 8; dibuang supaya logo rapat ke
      // atas (FHeader sendiri sudah SafeArea untuk status bar / notch).
      style: .delta(headerPadding: .value(EdgeInsets.zero)),
      // removePadding right: sidebar menempel di kiri, inset kanan layar
      // (notch / nav bar) bukan urusannya dan menggeser titik tiga ke dalam.
      header: MediaQuery.removePadding(
        context: context,
        removeRight: true,
        child: FHeader(
          style: .delta(
            padding: .value(const EdgeInsets.fromLTRB(16, 0, 4, 2)),
            actionStyle: .delta(padding: .value(const EdgeInsets.all(6))),
            // Spacing default 0; pastikan tidak ada jarak di kiri tombol.
            actionSpacing: 0,
          ),
          // Sidebar 256: wordmark kecil tanpa badge Beta, menyusut bila sesak.
          title: const FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: BrandWordmark(height: 18, showBetaBadge: false),
          ),
          suffixes: [_ActionsMenu(currentIndex: currentIndex)],
        ),
      ),
      // Scroll hanya aktif bila item tidak muat (HP landscape pendek), tanpa
      // efek bounce. Safe area kiri + bawah (notch / gesture bar).
      child: SafeArea(
        top: false,
        right: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: FSidebarGroup(
            // Tanpa padding bawah group (default 16) supaya muat di tinggi pendek.
            style: .delta(childrenPadding: .value(EdgeInsets.zero)),
            children: [
              for (final (i, tab) in tabs.indexed)
                FSidebarItem(
                  icon: SelectionPop(
                    selected: currentIndex == i,
                    child: tab.icon,
                  ),
                  label: Text(tab.label),
                  selected: currentIndex == i,
                  onPress: () => onSelect(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titik tiga vertikal di kanan header sidebar. Tap = popover berisi tile
/// (ikon + label) untuk tiap action; label membuat action yang tadinya hanya
/// ikon jadi jelas, dan titik merah muncul bila ada notifikasi belum dibaca.
class _ActionsMenu extends ConsumerWidget {
  const _ActionsMenu({required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    final role = ref.watch(authStatusProvider.select((s) => s.value?.role));
    final isVerifier = role == 'admin' || role == 'root' || role == 'reviewer';
    final isAuth =
        ref.watch(authStatusProvider.select((s) => s.value?.isAuth)) ?? false;
    final unread =
        ref.watch(unreadNotificationCountControllerProvider).value ?? 0;
    final hasUnread = isAuth && unread > 0;
    final isDark = colors.brightness == Brightness.dark;

    // Tutup menu dulu, baru jalankan aksi (hindari push saat overlay tampil).
    VoidCallback run(FPopoverController c, VoidCallback action) => () {
      unawaited(c.hide());
      action();
    };

    return FPopoverMenu.tiles(
      menuAnchor: Alignment.topRight,
      childAnchor: Alignment.bottomRight,
      menuBuilder: (context, controller, _) => [
        FTileGroup(
          children: [
            if (currentIndex == ShellSidebar.contributeTab && isVerifier)
              FTile(
                prefix: const Icon(FLucideIcons.bookPlus),
                title: Text(l10n.activityVoteDeckSuggestWord),
                onPress: run(
                  controller,
                  () => pushVerifierContribute(
                    context,
                    analyticsFrom: 'kontribusi_vote_deck',
                    contributeFrom: 'kontribusi',
                  ),
                ),
              ),
            if (currentIndex == ShellSidebar.balehoTab &&
                BalehoRouter.bookingAvailable)
              FTile(
                prefix: const Icon(FLucideIcons.clipboardList),
                title: Text(l10n.balehoHistoryTitle),
                onPress: run(controller, () => openBalehoHistory(context, ref)),
              ),
            FTile(
              prefix: Icon(isDark ? FLucideIcons.sun : FLucideIcons.moon),
              title: Text(
                isDark
                    ? l10n.shellActionThemeToLight
                    : l10n.shellActionThemeToDark,
              ),
              onPress: run(
                controller,
                () => ref
                    .read(themeModeControllerProvider.notifier)
                    .toggle(colors.brightness),
              ),
            ),
            FTile(
              prefix: const Icon(FLucideIcons.search),
              title: Text(l10n.shellActionSearch),
              onPress: run(controller, () => openSearchHub(context)),
            ),
            FTile(
              // Badge di atas ikon lonceng (bukan suffix di samping label).
              prefix: SizedBox(
                width: 24,
                height: 24,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    const Icon(FLucideIcons.bell),
                    if (hasUnread)
                      Positioned(
                        top: -6,
                        right: -8,
                        child: UnreadBadge(count: unread),
                      ),
                  ],
                ),
              ),
              title: Text(l10n.profileNotifications),
              onPress: run(
                controller,
                () => openNotificationsOrLogin(context, isAuth: isAuth),
              ),
            ),
          ],
        ),
      ],
      builder: (context, controller, _) => FHeaderAction(
        icon: SizedBox(
          width: kHeaderActionIconSize,
          height: kHeaderActionIconSize,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              const Icon(
                FLucideIcons.ellipsisVertical,
                size: kHeaderActionIconSize,
              ),
              if (hasUnread)
                Positioned(
                  top: -2,
                  right: -2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.destructive,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox(width: 8, height: 8),
                  ),
                ),
            ],
          ),
        ),
        semanticsLabel: l10n.shellMoreActions,
        onPress: controller.toggle,
      ),
    );
  }
}
