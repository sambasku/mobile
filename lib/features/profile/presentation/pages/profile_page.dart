import 'dart:async';

import 'package:material_ui/material_ui.dart' show RefreshIndicator;
import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../auth/presentation/models/auth_status_state.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../linked_accounts/presentation/providers/linked_accounts_providers.dart';
import '../../../notification/notification_router.dart';
import '../../../admin_analytics/admin_analytics_router.dart';
import '../../../admin_analytics/domain/admin_access.dart';
import '../../../review/domain/review_access.dart';
import '../../../review/presentation/providers/review_suggestions_providers.dart';
import '../../../notification/presentation/providers/notification_providers.dart';
import '../../../settings/settings_router.dart';
import '../../../jinye/data/jinye_providers.dart';
import '../../../jinye/jinye_router.dart';
import '../../../bekesah/bekesah_router.dart';
import '../../../user_profile/presentation/providers/user_profile_providers.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../achievement/presentation/providers/achievement_providers.dart';
import '../../../bejelujor/data/bejelujor_providers.dart';
import '../../../bejelujor/presentation/widgets/bejelujor_logout_pending_sheet.dart';
import '../../../../core/network/failover/api_host_resolver.dart';
import '../../../../core/widgets/app_version_label.dart';
import '../../../../core/widgets/notification_header_action.dart';
import '../../../../core/widgets/shell_orientation.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/profile/profile_covers_provider.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/utils/profile_border_asset.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../../shared/widgets/profile_leveling_chip.dart';
import '../widgets/allow_notification_shortcut.dart';
import '../widgets/api_host_tile.dart';

/// Tab PROFILE - header identitas (avatar besar + cover) di atas menu
/// sectioned (FTileGroup). Header identitas dipakai bersama dengan
/// halaman profil publik ([ProfileIdentityHeader]).
class ProfilePage extends HookConsumerWidget {
  const ProfilePage({super.key});

  /// Jarak antar grup: rapat, selaras strip aksi di header (spacing 8).
  static const _sectionGap = Gap(6);

  /// Style grup menu: padding tile = FButton md (h:36, pad v:8 h:12)
  /// supaya baris menu tidak lebih gembung dari tombol di header.
  static FTileGroupStyleDelta get _tileGroupStyle {
    const pad = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    return FTileGroupStyleDelta.delta(
      labelPadding: EdgeInsetsGeometryDelta.value(
        const EdgeInsets.only(bottom: 4),
      ),
      tileStyles: FVariantsDelta.delta([
        FVariantOperation.all(
          FTileStyleDelta.delta(
            contentStyle: FItemContentStyleDelta.delta(
              unsuffixedPadding: EdgeInsetsGeometryDelta.value(pad),
              suffixedPadding: EdgeInsetsGeometryDelta.value(pad),
              prefixIconSpacing: 8,
              titleSpacing: 2,
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatus = ref.watch(authStatusProvider);
    final links = ref.watch(linkedAccountsProvider);
    final isAuth = authStatus.value?.isAuth ?? false;
    final l10n = AppLocalizations.of(context);
    final scroll = useScrollController();
    // Future dibuat sekali: PackageInfo.fromPlatform panggil method channel.
    final versionFuture = useMemoized(PackageInfo.fromPlatform);
    final allowNotif = useAllowNotificationShortcut();

    // Sync handle sekali saat tab Profil aktif - jangan tiap rebuild auth.
    useEffect(() {
      if (!isAuth) return null;
      unawaited(
        ref.read(authStatusProvider.notifier).ensureUsernameForProfile(),
      );
      return null;
    }, [isAuth]);

    Future<void> refreshAll() async {
      if (!isAuth) return;
      final username = ref.read(authStatusProvider).value?.username?.trim();
      await ref.read(authStatusProvider.notifier).ensureUsernameForProfile();
      ref.invalidate(linkedAccountsProvider);
      ref.invalidate(myAchievementsProvider());
      ref.invalidate(myActiveBorderProvider);
      if (username != null && username.isNotEmpty) {
        final handle = username.toLowerCase();
        ref.invalidate(publicProfileProvider(handle));
        invalidateJinyeProfileSurfaces(ref, handle);
      }
      await ref.read(authStatusProvider.notifier).ensureUsernameForProfile();
    }

    // Daftar menu: satu sumber untuk portrait (di bawah identitas) dan
    // landscape (panel kiri, #373).
    // simple: landscape, tanpa label grup dan subtitle statis.
    Widget menuOf(AuthStatusState state, {bool simple = false}) => Column(
      children: [
        if (state.isAuth) ...[
          FTileGroup(
            style: _tileGroupStyle,
            label: simple ? null : Text(l10n.profileGroupActivity),
            children: [
              const _NotificationTile(),
              _navTile(
                context,
                icon: FLucideIcons.filePenLine,
                title: l10n.profileMyContributions,
                path: '/contributions',
              ),
              _navTile(
                context,
                icon: FLucideIcons.bookmark,
                title: l10n.profileBookmarks,
                path: '/bookmarks',
              ),
              _navTile(
                context,
                icon: FLucideIcons.arrowBigUp,
                title: l10n.profileVotes,
                path: '/votes',
              ),
              _navTile(
                context,
                icon: FLucideIcons.messageSquare,
                title: l10n.profileComments,
                path: '/comments',
              ),
              // Entry Bekesah: tile Profil (grup Aktivitas), path /bekesah.
              // Bukan chip beranda - home strip sudah 4 chip.
              _navTile(
                context,
                icon: FLucideIcons.messagesSquare,
                title: l10n.bekesahTitle,
                path: BekesahRouter.feed.path,
              ),
            ],
          ),
          _sectionGap,
          if (state.role == 'contributor' ||
              canAccessReviewHome(state.role) ||
              canAccessAdminAnalytics(state.role)) ...[
            FTileGroup(
              style: _tileGroupStyle,
              label: simple ? null : Text(l10n.profileGroupRole),
              children: [
                if (state.role == 'contributor')
                  _navTile(
                    context,
                    icon: FLucideIcons.badgeCheck,
                    title: l10n.profileBecomeVerifier,
                    path: '/verifier-application',
                  ),
                if (canAccessReviewHome(state.role)) const _ReviewQueueTile(),
                if (canAccessAdminAnalytics(state.role))
                  _navTile(
                    context,
                    icon: FLucideIcons.chartColumn,
                    title: l10n.profileAnalytics,
                    path: AdminAnalyticsRouter.home.path,
                  ),
              ],
            ),
            _sectionGap,
          ],
          FTileGroup(
            style: _tileGroupStyle,
            label: simple ? null : Text(l10n.profileGroupAccount),
            children: [
              _navTile(
                context,
                icon: FLucideIcons.link,
                title: l10n.profileLinkedAccounts,
                path: '/linked-accounts',
              ),
              _navTile(
                context,
                icon: FLucideIcons.keyRound,
                title:
                    links.isLoading ||
                        links.hasPassword ||
                        links.errorMessage != null
                    ? l10n.profileChangePassword
                    : l10n.profileCreatePassword,
                path:
                    links.isLoading ||
                        links.hasPassword ||
                        links.errorMessage != null
                    ? '/change-password'
                    : '/set-password',
              ),
            ],
          ),
          _sectionGap,
        ] else ...[
          FTileGroup(
            style: _tileGroupStyle,
            children: [
              _navTile(
                context,
                icon: FLucideIcons.logIn,
                title: l10n.profileLogin,
                path: '/login',
                go: true,
              ),
              _navTile(
                context,
                icon: FLucideIcons.userRoundPlus,
                title: l10n.profileRegister,
                path: '/register',
              ),
            ],
          ),
          _sectionGap,
        ],
        FTileGroup(
          style: _tileGroupStyle,
          children: [apiHostTile(context, ApiHostResolver.instance)],
        ),
        _sectionGap,
        FTileGroup(
          style: _tileGroupStyle,
          label: simple ? null : Text(l10n.profileGroupHelp),
          children: [
            if (allowNotif.visible)
              FTile(
                prefix: const Icon(FLucideIcons.bell, size: 18),
                title: Text(l10n.profileAllowNotif),
                subtitle: simple ? null : Text(l10n.profileAllowNotifSubtitle),
                enabled: !allowNotif.busy,
                suffix: allowNotif.busy
                    ? const FCircularProgress(size: .sm)
                    : _chevron,
                onPress: allowNotif.busy
                    ? null
                    : () => allowNotif.onPress(context),
              ),
            _navTile(
              context,
              icon: FLucideIcons.settings,
              title: l10n.profileSettingsTile,
              subtitle: simple ? null : l10n.profileSettingsSubtitle,
              path: SettingsRouter.root.path,
            ),
          ],
        ),
        if (state.isAuth) ...[
          _sectionGap,
          FTileGroup(
            style: _tileGroupStyle,
            label: simple ? null : Text(l10n.profileGroupLogout),
            children: [
              FTile(
                variant: .destructive,
                prefix: const Icon(FLucideIcons.userRoundX),
                title: Text(l10n.profileDeleteAccount),
                suffix: _chevron,
                onPress: () => context.push('/delete-account'),
              ),
              FTile(
                variant: .destructive,
                prefix: state.isLoggingOut
                    ? const FCircularProgress(size: .sm)
                    : const Icon(FLucideIcons.logOut),
                title: Text(
                  state.isLoggingOut
                      ? l10n.profileLoggingOut
                      : l10n.profileLogout,
                ),
                enabled: !state.isLoggingOut,
                onPress: state.isLoggingOut
                    ? null
                    : () async {
                        final repo = await ref.read(
                          bejelujorRepositoryProvider.future,
                        );
                        final pending = await repo.countPendingOps();
                        if (pending > 0) {
                          if (!context.mounted) return;
                          final proceed = await confirmBejelujorLogoutPending(
                            context,
                            pending: pending,
                          );
                          if (!proceed) return;
                        }
                        await ref.read(authStatusProvider.notifier).logout();
                        if (!context.mounted) return;
                        context.go('/login');
                      },
              ),
            ],
          ),
        ],
        const Gap(16),
        AppVersionLabel(future: versionFuture),
      ],
    );

    final landscape = isLandscapeOf(context);
    if (landscape) {
      // Landscape: menu di panel kiri (kanan sidebar shell), profil + cover
      // di panel paling kanan, mirip master-detail (#373).
      return authStatus.when(
        loading: () => const ProfileIdentityHeaderSkeleton(
          variant: ProfileHeaderVariant.hero,
          horizontalPadding: 12,
        ),
        error: (_, _) => const ProfileIdentityHeaderSkeleton(
          variant: ProfileHeaderVariant.hero,
          horizontalPadding: 12,
        ),
        data: (state) => Row(
          children: [
            Expanded(
              flex: 5,
              child: FullHeightSideLine(
                color: context.theme.colors.border,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Cover + header identitas menghitung tinggi dari lebar
                    // layar; di panel sempit pakai lebar panel.
                    final media = MediaQuery.of(context);
                    return MediaQuery(
                      data: media.copyWith(
                        size: Size(constraints.maxWidth, media.size.height),
                      ),
                      child: ProfileHeroShell(
                        title: _displayNameOf(state, l10n.profileDefaultName),
                        coverHeight: ProfileIdentityHeader.coverHeightOf(
                          ProfileHeaderVariant.hero,
                          constraints.maxWidth,
                        ),
                        scrollView: RefreshIndicator(
                          onRefresh: refreshAll,
                          displacement:
                              media.padding.top +
                              ProfileHeroShell.barHeight +
                              8,
                          child: SingleChildScrollView(
                            controller: scroll,
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: _IdentitySection(status: state),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Expanded(
              flex: 4,
              // SafeArea atas: tab Profil tidak diberi inset atas oleh shell
              // (cover full-bleed), jadi panel menu menanganinya sendiri.
              child: SafeArea(
                left: false,
                right: false,
                bottom: false,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                  child: menuOf(state, simple: true),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Cover full-bleed + bar aksi melayang: tombol tidak lagi di FHeader
    // terpisah supaya cover bisa tembus ke belakang status bar.
    return ProfileHeroShell(
      // Judul baru terbaca saat cover tergulir habis.
      title: _displayNameOf(authStatus.value, l10n.profileDefaultName),
      coverHeight: ProfileIdentityHeader.coverHeightOf(
        ProfileHeaderVariant.hero,
        MediaQuery.sizeOf(context).width,
      ),
      // Widget lonceng sama persis tab lain (FHeaderAction + inset 24).
      // Landscape: lonceng ada di header sidebar shell.
      headerTrailing: isLandscapeOf(context)
          ? null
          : const NotificationHeaderAction(),
      scrollView: authStatus.when(
        loading: () => const ProfileIdentityHeaderSkeleton(
          variant: ProfileHeaderVariant.hero,
          horizontalPadding: 12,
        ),
        error: (_, _) => const ProfileIdentityHeaderSkeleton(
          variant: ProfileHeaderVariant.hero,
          horizontalPadding: 12,
        ),
        data: (state) => RefreshIndicator(
          onRefresh: refreshAll,
          // Spinner mulai di bawah bar melayang, bukan di baliknya.
          displacement:
              MediaQuery.paddingOf(context).top +
              ProfileHeroShell.barHeight +
              8,
          // SingleChildScrollView, bukan ListView: halaman ini isinya
          // pendek dan statis. Di ListView lazy, header identitas
          // di-dispose saat keluar cacheExtent - provider autoDispose
          // (profil, lencana, bingkai) ikut mati dan fetch API terulang
          // tiap balik scroll. Kolom + scroll view = semua anak tetap
          // mounted, nol refetch.
          child: SingleChildScrollView(
            controller: scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _IdentitySection(status: state),
                Padding(
                  // Gutter 12 dulu dipasang router; sekarang di sini supaya
                  // cover bisa full-bleed.
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                  child: menuOf(state),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _displayNameOf(AuthStatusState? status, String fallback) {
    final display = status?.displayName?.trim();
    if (display != null && display.isNotEmpty) return display;
    final handle = status?.username?.trim();
    if (handle != null && handle.isNotEmpty) return handle;
    return fallback;
  }
}

/// Satu baris menu ber-chevron. Menggantikan 12 salinan FTile + ikon yang
/// sebelumnya ditulis manual di halaman ini.
FTile _navTile(
  BuildContext context, {
  required IconData icon,
  required String title,
  String? subtitle,
  required String path,
  bool go = false,
}) {
  return FTile(
    prefix: Icon(icon, size: 18),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle),
    suffix: _chevron,
    onPress: () => go ? context.go(path) : context.push(path),
  );
}

const Widget _chevron = Icon(FLucideIcons.chevronRight, size: 16);

/// Header identitas tab Profil: avatar besar + cover + stat ringkas.
class _IdentitySection extends ConsumerWidget {
  const _IdentitySection({required this.status});

  final AuthStatusState status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAuth = status.isAuth;
    final username = status.username?.trim();
    // Detail profil publik (bio, stat, bergabung). Tamu tidak watch.
    final usernameLower = username?.toLowerCase();
    final profileAsync =
        isAuth && usernameLower != null && usernameLower.isNotEmpty
        ? ref.watch(publicProfileProvider(usernameLower))
        : null;
    final profile = profileAsync?.asData?.value;

    final myBorder = ref.watch(myActiveBorderProvider).asData?.value;
    final border = isAuth ? myBorder?.assetUrl : null;
    final borderAssetKind = profileBorderAssetKindFromWire(
      isAuth ? myBorder?.assetKind : null,
    );
    final tabCoverUrl = ref.watch(profileCoversProvider).value?.tabUrl;
    // Tamu: label ajakan masuk tampil di header, bukan username kosong.
    final displayName = isAuth
        ? ProfilePage._displayNameOf(status, l10n.profileDefaultName)
        : l10n.profileGuestName;

    Future<void> openPublicProfile() async {
      // Baca state terbaru saat tap - jangan andalkan closure yang bisa stale.
      final latest = ref.read(authStatusProvider).value;
      final titleHint = latest?.displayName?.trim();
      var handle = latest?.username?.trim();
      if (handle == null || handle.isEmpty) {
        handle = await ref
            .read(authStatusProvider.notifier)
            .ensureUsernameForProfile();
      }
      if (!context.mounted) return;
      if (handle == null || handle.isEmpty) {
        showFToast(context: context, title: Text(l10n.profileNotReadyToast));
        return;
      }
      UserProfileRouter.open(
        context,
        handle,
        displayName: (titleHint != null && titleHint.isNotEmpty)
            ? titleHint
            : null,
      );
    }

    return Column(
      children: [
        ProfileIdentityHeader(
          variant: ProfileHeaderVariant.hero,
          coverUrl: tabCoverUrl,
          // Cover full-bleed (tanpa gutter); konten identitas di dalamnya
          // tetap punya gutter 12 supaya sejajar menu di bawahnya.
          horizontalPadding: 12,
          displayName: displayName,
          avatarUrl: status.avatarUrl,
          borderUrl: border,
          borderAssetKind: borderAssetKind,
          isVerifier:
              profile?.isVerifier ?? (isAuth && isVerifierRole(status.role)),
          isSponsor: profile?.isSponsor ?? false,
          sponsorTier: profile?.sponsorTier,
          displayedRoleBadge: profile?.displayedRoleBadge,
          leveling: profile?.leveling == null
              ? null
              : ProfileLevelingChip(
                  leveling: profile!.leveling!,
                  username: isAuth ? username : null,
                ),
          onAvatarTap: isAuth ? openPublicProfile : null,
          onNameTap: isAuth ? openPublicProfile : null,
          footer: isAuth
              ? _JinyeComposeQuoteCta(
                  onPress: () => context.push(JinyeRouter.create.path),
                )
              : null,
        ),
      ],
    );
  }
}

/// CTA buat Jinye di tab Profil: tampilan quote (garis kiri + italic).
class _JinyeComposeQuoteCta extends StatelessWidget {
  const _JinyeComposeQuoteCta({required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return FTappable(
      onPress: onPress,
      child: Semantics(
        button: true,
        label: l10n.jinyeCreateTitle,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.secondary,
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(color: theme.colors.primary, width: 3),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
            child: Row(
              children: [
                Icon(FLucideIcons.quote, size: 16, color: theme.colors.primary),
                const Gap(10),
                Expanded(
                  child: Text(
                    l10n.profileJinyeComposeQuote,
                    style: theme.typography.body.sm.copyWith(
                      fontStyle: FontStyle.italic,
                      color: theme.colors.mutedForeground,
                      height: 1.35,
                    ),
                  ),
                ),
                const Gap(8),
                Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget with FTileMixin {
  const _NotificationTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unread =
        ref.watch(unreadNotificationCountControllerProvider).value ?? 0;
    return FTile(
      prefix: const Icon(FLucideIcons.bell, size: 18),
      title: Text(l10n.profileNotifications),
      subtitle: unread > 0 ? Text('$unread ${l10n.profileUnreadSuffix}') : null,
      suffix: _chevron,
      onPress: () => context.push(NotificationRouter.list.path),
    );
  }
}

class _ReviewQueueTile extends ConsumerWidget with FTileMixin {
  const _ReviewQueueTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pending = ref.watch(reviewHubHasPendingProvider).value ?? false;
    return FTile(
      prefix: const Icon(FLucideIcons.shieldCheck, size: 18),
      title: Text(l10n.profileReviewArea),
      subtitle: pending ? Text(l10n.profileReviewPending) : null,
      suffix: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pending)
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xFFF59E0B),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(width: 8, height: 8),
              ),
            ),
          _chevron,
        ],
      ),
      onPress: () => context.push('/review'),
    );
  }
}
