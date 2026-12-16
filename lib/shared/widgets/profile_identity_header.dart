import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../core/models/speaker_status.dart';
import '../../core/theme/f_colors_x.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/presence/presentation/online_presence_provider.dart';
import '../../core/utils/display_image_url.dart';
import '../utils/profile_border_asset.dart';
import 'avatar_border_overlay.dart';
import 'profile_stat_inline.dart';
import 'public_account_name.dart';
import 'speaker_status_chip.dart';
import 'user_avatar.dart';
import '../../../l10n/app_localizations.dart';

/// Varian header identitas profil.
///
/// - [hero]: avatar besar + konten center (tab Profil). Bingkai achievement
///   butuh avatar besar supaya cincinnya terbaca.
/// - [compact]: avatar sedang rata kiri + konten rata kiri (profil publik).
enum ProfileHeaderVariant { hero, compact }

/// Header identitas bersama untuk tab Profil dan Profil Publik.
///
/// [onlinePresenceKey]: baris status "Sedang online" di profil publik.
///
/// Satu sumber kebenaran untuk cover, avatar + bingkai, nama, handle, bio,
/// stat ringkas (2 angka), dan meta "Bergabung". Dipakai dua halaman supaya
/// perbaikan visual tidak perlu dikerjakan dua kali.
///
/// Param sengaja primitif (tanpa entitas domain) agar halaman tamu, profil
/// sendiri, dan profil orang lain bisa memakai widget yang sama.
class ProfileIdentityHeader extends StatelessWidget {
  static const onlinePresenceKey = Key('profileIdentityOnlinePresence');
  static const onlinePresenceDotSize = 10.0;
  static const onlinePresenceBelowCoverGap = 10.0;

  /// Pusat dot di bawah tepi cover ([onlinePresenceBelowCoverGap] px).
  static double onlinePresenceCenterYBelowCover({
    required double coverHeight,
    required double avatarExtent,
  }) =>
      coverHeight + onlinePresenceBelowCoverGap;

  const ProfileIdentityHeader({
    super.key,
    required this.variant,
    required this.displayName,
    this.nameTrailing,
    this.username,
    this.avatarUrl,
    this.avatarAsset,
    this.borderUrl,
    this.borderAssetKind = ProfileBorderAssetKind.image,
    this.bio,
    this.speakerStatus,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.leveling,
    this.stats,
    this.joinedLabel,
    this.actions = const [],
    this.coverUrl,
    this.coverAsset,
    this.onAvatarTap,
    this.onNameTap,
    this.avatarOverlay,
    this.footer,
    this.horizontalPadding = 16,
    this.userId,
    this.onlinePresenceRing = false,
  });

  final ProfileHeaderVariant variant;
  final String displayName;

  /// Aksi ringkas (mis. ikon edit) tepat di sebelah kanan [displayName].
  final Widget? nameTrailing;

  /// Handle tanpa `@`. Null/kosong = baris handle tidak dirender.
  final String? username;

  /// Id akun untuk presence (profil publik).
  final String? userId;

  /// Dot hijau berdenyut di kanan, di bawah cover (sejajar bagian avatar bawah),
  /// bila user lain online (#442).
  final bool onlinePresenceRing;
  final String? avatarUrl;

  /// Aset lokal avatar (proto): dipakai bila [avatarUrl] kosong.
  final String? avatarAsset;

  /// URL aset bingkai profil aktif (achievement `profile_border`).
  final String? borderUrl;
  final ProfileBorderAssetKind borderAssetKind;
  final String? bio;

  /// Chip penutur/pembelajar (#258). Null = disembunyikan.
  final SpeakerStatus? speakerStatus;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;

  /// Chip level + progress (+ streak di baris chip). Opsional.
  final Widget? leveling;

  /// Null = blok stat disembunyikan (tamu / profil belum termuat).
  final Widget? stats;
  final String? joinedLabel;

  /// Tombol di bawah identitas (mis. `Edit` di profil sendiri).
  final List<Widget> actions;

  /// Cover profil (URL jaringan). Null/kosong = pakai [defaultCoverAsset]
  /// sesuai [variant]; gagal load = gradien tema.
  final String? coverUrl;

  /// Aset lokal cover (proto / offline): dipakai bila [coverUrl] kosong.
  /// Null = [defaultCoverAsset] varian.
  final String? coverAsset;
  final VoidCallback? onAvatarTap;

  /// Ketuk nama tampilan (mis. buka profil publik dari tab Profil).
  final VoidCallback? onNameTap;

  /// Chip/badge di kanan atas frame avatar + border (mis. preview Jinye).
  final Widget? avatarOverlay;

  /// Cover lokal default: tab Profil (hero) vs profil publik (compact).
  static String defaultCoverAsset(ProfileHeaderVariant variant) =>
      variant == ProfileHeaderVariant.hero
      ? 'assets/images/profile_cover_tab.webp'
      : 'assets/images/profile_cover_public.webp';

  /// Konten tambahan di bawah identitas (mis. ringkasan lencana).
  final Widget? footer;

  /// Gutter kiri/kanan konten identitas. 0 bila induk sudah memasang gutter
  /// (tab Profil: router memberi 12).
  final double horizontalPadding;

  bool get _isHero => variant == ProfileHeaderVariant.hero;

  /// Rasio cover tab Profil (mandiri): SAMA dengan profil publik supaya
  /// kedua halaman terlihat konsisten. Asset tab (1032×400) di-crop
  /// `BoxFit.cover`; cover unggahan user mengikuti rasio ini.
  static const double coverAspectHero = coverAspectCompact;

  /// Rasio lebar:tinggi asset default cover profil publik.
  /// Sinkron dengan `assets/images/profile_cover_public.webp` (1032×534).
  static const double coverAspectCompact = 1032 / 534;

  static double coverAspectOf(ProfileHeaderVariant variant) =>
      variant == ProfileHeaderVariant.hero
      ? coverAspectHero
      : coverAspectCompact;

  /// Tinggi cover penuh (= lebar / rasio asset). Full-bleed dari tepi atas;
  /// status bar menimpa bagian atas gambar. Dipakai `ProfileHeroShell` untuk
  /// menghitung kapan bar aksi jadi solid.
  ///
  /// Lebar di-cap [coverMaxWidth]: di landscape / tablet lebar layar bisa
  /// 1000+ sehingga cover setinggi layar dan menelan konten (#373). Gambar
  /// tetap full-bleed (BoxFit.cover), hanya tingginya yang dibatasi.
  // ponytail: cap lebar, bukan rasio layar; cukup selama cover tetap `cover`.
  static double coverHeightOf(ProfileHeaderVariant variant, double width) =>
      (width > coverMaxWidth ? coverMaxWidth : width) / coverAspectOf(variant);

  /// Lebar acuan maksimum untuk menghitung tinggi cover (setara HP besar).
  static const double coverMaxWidth = 480;

  /// Tinggi bar aksi melayang (di luar status bar).
  /// Sama FHeader root (app.dart minHeight 48) supaya aksi/lonceng sejajar
  /// vertikal dengan tab ber-FHeader.
  static const double actionBarHeight = 48;

  double get _avatarSize => _isHero ? 104 : 72;
  // AvatarBorderOverlay menggambar cincin di dalam kotak frame yang lebih
  // besar dari fotonya; tinggi art harus ikut frame supaya cincin tidak
  // terpotong tepi atas cover.
  double get _avatarExtent => AvatarBorderOverlay.extent(
    _avatarSize,
    borderUrl: borderUrl,
    borderAssetKind: borderAssetKind,
  );

  /// Lebar max overlay di kanan bahu avatar (selaras Jinye bubble 260).
  /// Parent Stack harus selebar ini - kalau tidak, tap di bagian yang
  /// overflow visual ditolak hit-test meski `clipBehavior: Clip.none`.
  static const double avatarOverlayMaxWidth = 260;

  /// Slack atas supaya overlay `top: -10` tetap masuk kotak hit-test.
  static const double _avatarOverlayTopSlack = 10;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    // Cover mengikuti rasio asset: lebar penuh × (lebar / aspect).
    final width = MediaQuery.sizeOf(context).width;
    final coverHeight = coverHeightOf(variant, width);
    // Streak ada di chip level - avatar/border tanpa badge pojok.
    final artHeight = coverHeight + _avatarExtent / 2;
    final handle = username?.trim();
    final bioText = bio?.trim();
    final verticalAlign = _isHero
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final textAlign = _isHero ? TextAlign.center : TextAlign.start;

    // Stack full-width: avatar di-center lewat alignment Stack, bubble Jinye
    // diposisikan absolut dari tengah layar. Jangan lebarkan SizedBox simetris
    // (> lebar layar) - parent men-clamp width tapi left tetap penuh → avatar
    // geser kanan di HP.
    final hasOverlay = avatarOverlay != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cover + avatar menumpuk: avatar separuh keluar dari cover.
        SizedBox(
          height: artHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: coverHeight,
                child: _ProfileCover(
                  url: coverUrl,
                  asset: coverAsset ?? defaultCoverAsset(variant),
                ),
              ),
              if (onlinePresenceRing)
                Positioned(
                  right: horizontalPadding,
                  top: ProfileIdentityHeader.onlinePresenceCenterYBelowCover(
                        coverHeight: coverHeight,
                        avatarExtent: _avatarExtent,
                      ) -
                      ProfileIdentityHeader.onlinePresenceDotSize / 2,
                  child: _ProfileOnlineHeartbeat(
                    userId: userId,
                    username: username,
                  ),
                ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  height: hasOverlay
                      ? _avatarExtent + _avatarOverlayTopSlack
                      : _avatarExtent,
                  // LayoutBuilder: posisi dari lebar layout nyata (bukan
                  // MediaQuery). Hero center; compact rata kiri + gutter.
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final layoutW = constraints.maxWidth;
                      final avatarLeft = _isHero
                          ? (layoutW - _avatarExtent) / 2
                          : horizontalPadding;
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: avatarLeft,
                            bottom: 0,
                            child: SizedBox(
                              width: _avatarExtent,
                              height: _avatarExtent,
                              child: Center(
                                child: Semantics(
                                  button: onAvatarTap != null,
                                  label: AppLocalizations.of(context)
                                      .profilePhotoSemantics(displayName),
                                  child: GestureDetector(
                                    onTap: onAvatarTap,
                                    child: AvatarBorderOverlay(
                                      size: _avatarSize,
                                      borderUrl: borderUrl,
                                      borderAssetKind: borderAssetKind,
                                      child: _ProfileHeaderAvatar(
                                        displayName: displayName,
                                        avatarUrl: avatarUrl,
                                        avatarSize: _avatarSize,
                                        username: username,
                                        userId: userId,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (hasOverlay)
                            Positioned(
                              // Bahu kanan avatar; Stack selebar parent →
                              // hit-test bubble overflow tetap kena.
                              top: 0,
                              left: avatarLeft + _avatarExtent * 0.55,
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: avatarOverlayMaxWidth,
                                ),
                                child: avatarOverlay!,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            0,
            horizontalPadding,
            12,
          ),
          child: Column(
            crossAxisAlignment: verticalAlign,
            children: [
              _buildDisplayName(theme),
              if (handle != null && handle.isNotEmpty) ...[
                const Gap(1),
                Text(
                  '@$handle',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: textAlign,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
              if (bioText != null && bioText.isNotEmpty) ...[
                const Gap(6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(
                    bioText,
                    textAlign: textAlign,
                    maxLines: _isHero ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.sm,
                  ),
                ),
              ],
              if (speakerStatus != null) ...[
                const Gap(8),
                SpeakerStatusChip(status: speakerStatus!),
              ],
              if (leveling != null) ...[const Gap(10), leveling!],
              if (stats != null) ...[const Gap(10), stats!],
              if (joinedLabel != null && joinedLabel!.trim().isNotEmpty) ...[
                const Gap(6),
                ProfileMetaRow(joinedLabel: joinedLabel!),
              ],
              if (actions.isNotEmpty) ...[
                const Gap(10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: _isHero
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  children: actions,
                ),
              ],
              if (footer != null) ...[const Gap(12), footer!],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDisplayName(FThemeData theme) {
    final name = PublicAccountName(
      label: displayName,
      isVerifier: isVerifier,
      isSponsor: isSponsor,
      sponsorTier: sponsorTier,
      displayedRoleBadge: displayedRoleBadge,
      badgeSize: 16,
      style: theme.typography.body.lg.copyWith(
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
    );

    // Trailing custom (mis. pensil edit) punya aksi sendiri.
    if (nameTrailing != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(child: _wrapNameTap(name)),
          const Gap(4),
          nameTrailing!,
        ],
      );
    }

    if (onNameTap == null) return name;

    // Chevron = affordance tap nama (tab Profil → profil publik).
    return _wrapNameTap(
      Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(child: name),
          const Gap(4),
          Icon(
            FLucideIcons.chevronRight,
            size: 16,
            color: theme.colors.mutedForeground,
          ),
        ],
      ),
    );
  }

  Widget _wrapNameTap(Widget child) {
    if (onNameTap == null) return child;
    return FTappable(onPress: onNameTap, child: child);
  }
}

class _ProfileHeaderAvatar extends StatelessWidget {
  const _ProfileHeaderAvatar({
    required this.displayName,
    required this.avatarUrl,
    required this.avatarSize,
    this.username,
    this.userId,
  });

  final String displayName;
  final String? avatarUrl;
  final double avatarSize;
  final String? username;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    return UserAvatar(
      name: displayName,
      imageUrl: avatarUrl,
      size: avatarSize,
      username: username,
      userId: userId,
      onlineIndicator: UserAvatarOnlineIndicator.none,
    );
  }
}

/// Dot hijau berdenyut halus — presence publik tanpa menutupi avatar/bingkai.
class _ProfileOnlineHeartbeat extends ConsumerStatefulWidget {
  const _ProfileOnlineHeartbeat({
    required this.userId,
    required this.username,
  });

  final String? userId;
  final String? username;

  @override
  ConsumerState<_ProfileOnlineHeartbeat> createState() =>
      _ProfileOnlineHeartbeatState();
}

class _ProfileOnlineHeartbeatState extends ConsumerState<_ProfileOnlineHeartbeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    // Jangan repeat di sini: widget sering mount saat user offline
    // (onlinePresenceRing:true) dan return shrink - ticker jalan terus
    // membuat pumpAndSettle di test hang.
    _beat = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    const ease = Curves.easeInOut;
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 1.18)
            .chain(CurveTween(curve: ease)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.18, end: 1)
            .chain(CurveTween(curve: ease)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 1.1)
            .chain(CurveTween(curve: ease)),
        weight: 18,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 1)
            .chain(CurveTween(curve: ease)),
        weight: 18,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 20),
    ]).animate(_beat);
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.userId?.trim() ?? '';
    final handle = widget.username?.trim() ?? '';
    if (id.isEmpty && handle.isEmpty) {
      if (_beat.isAnimating) _beat.stop();
      return const SizedBox.shrink();
    }

    final auth = ref.watch(authStatusProvider).value;
    final online = ref
        .watch(onlinePresenceProvider)
        .isOtherOnline(
          userId: id,
          username: handle,
          selfUserId: auth?.userId,
          selfUsername: auth?.username,
        );
    if (!online) {
      if (_beat.isAnimating) _beat.stop();
      return const SizedBox.shrink();
    }
    if (!_beat.isAnimating) _beat.repeat();

    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final dot = ProfileIdentityHeader.onlinePresenceDotSize;
    return Semantics(
      label: l10n.presenceOnline,
      child: ScaleTransition(
        scale: _scale,
        child: DecoratedBox(
          key: ProfileIdentityHeader.onlinePresenceKey,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colors.success,
            border: Border.all(color: theme.colors.card, width: 1.5),
          ),
          child: SizedBox(width: dot, height: dot),
        ),
      ),
    );
  }
}

/// Cover profil: foto bila [url] ada, selain itu gradien primer tema.
class _ProfileCover extends StatelessWidget {
  const _ProfileCover({this.url, this.asset});

  final String? url;

  /// Asset lokal dipakai bila [url] kosong / gagal. Null = langsung gradien.
  final String? asset;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colors.primary.withValues(alpha: 0.22),
            theme.colors.primary.withValues(alpha: 0.04),
          ],
        ),
      ),
    );

    Widget assetArt() {
      final path = asset?.trim();
      if (path == null || path.isEmpty) return fallback;
      return ClipRect(
        child: Image.asset(
          path,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => fallback,
        ),
      );
    }

    final raw = url?.trim();
    final Widget art;
    if (raw == null || raw.isEmpty) {
      art = assetArt();
    } else {
      final display = displayImageUrl(raw, width: 1080) ?? raw;
      art = ClipRect(
        child: Image.network(
          display,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          // Cover jaringan gagal = asset lokal, lalu gradien.
          errorBuilder: (_, _, _) => assetArt(),
        ),
      );
    }

    // Tengah: lebih ringan dari scrim lama (setengah cover gelap), lebih
    // lembut dari strip CoverHero 28–40px yang terasa potong tiba-tiba.
    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final bottomFadeHeight = h.isFinite && h > 0
            ? (h * 0.28).clamp(48.0, 88.0)
            : 64.0;
        return Stack(
          fit: StackFit.expand,
          children: [
            art,
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.22, 0.42],
                    colors: [
                      Color(0x4D000000),
                      Color(0x14000000),
                      Color(0x00000000),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottomFadeHeight,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.45, 1.0],
                      colors: [
                        theme.colors.background.withValues(alpha: 0),
                        theme.colors.background.withValues(alpha: 0.45),
                        theme.colors.background,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Placeholder skeleton header identitas (pola `mobile-base-stack.md` 5c).
///
/// Merender header asli berisi teks placeholder di dalam [Skeletonizer], jadi
/// struktur dan tinggi mengikuti varian - transisi skeleton -> data tidak
/// melompat - tanpa menduplikasi layout.
class ProfileIdentityHeaderSkeleton extends StatelessWidget {
  const ProfileIdentityHeaderSkeleton({
    super.key,
    this.variant = ProfileHeaderVariant.compact,
    this.horizontalPadding = 16,
    this.footer,
  });

  final ProfileHeaderVariant variant;
  final double horizontalPadding;

  /// Konten skeleton di bawah identitas (mis. grid lencana).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    // Tanpa `Theme.of`: pohon Forui tidak selalu punya ancestor Material.
    final isDark = theme.colors.background.computeLuminance() < 0.5;
    final muted = theme.colors.muted;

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
      child: ProfileIdentityHeader(
        variant: variant,
        displayName: 'Nama pengguna',
        username: 'username',
        horizontalPadding: horizontalPadding,
        stats: const ProfileStatRow(words: 0, corrections: 0),
        footer: footer,
      ),
    );
  }
}
