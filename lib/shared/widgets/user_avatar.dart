import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../core/theme/f_colors_x.dart';
import '../../core/utils/display_image_url.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/presence/presentation/online_presence_provider.dart';
import '../../l10n/app_localizations.dart';

/// Cara menampilkan presence online di luar permukaan yang punya pola sendiri
/// (mis. profil dengan bingkai achievement, badge feed).
enum UserAvatarOnlineIndicator { dot, none }

/// Avatar lingkaran kanonik (foto jaringan atau ikon user).
///
/// Diameter diseragamkan lewat [SizedBox] + [ClipOval].
/// Foto: URL asli dulu, lalu URL display (wsrv) sebagai fallback.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.name,
    this.imageUrl,
    this.size = 36,
    this.assetUrl,
    this.userId,
    this.username,
    this.onlineIndicator = UserAvatarOnlineIndicator.dot,
    this.onlineDotHalo,
  });

  static const onlineDotKey = Key('userAvatarOnlineDot');

  /// Diameter titik presence dari diameter foto avatar.
  static double onlineDotSize(double avatarSize) =>
      (avatarSize * 0.28).clamp(7.0, 12.0);

  /// Offset sudut kanan bawah — selaras badge feed [ActivityKindAvatar].
  static const double onlineDotCornerOffset = -1;

  /// Dipakai untuk semantics / aksesibilitas; tidak ditampilkan sebagai inisial.
  final String? name;
  final String? imageUrl;

  /// Id akun. Kosong = tidak ada titik online.
  final String? userId;

  /// Handle tanpa `@`. Dipakai bila permukaan tidak punya [userId] (feed).
  final String? username;

  /// Aset lokal (proto / offline): dipakai bila [imageUrl] kosong.
  final String? assetUrl;
  final double size;

  /// [none] = tanpa titik (caller tangani cincin/badge sendiri).
  final UserAvatarOnlineIndicator onlineIndicator;

  /// Pemisa titik dari latar (mis. kartu feed / cincin Jinye). Null = background.
  final Color? onlineDotHalo;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final Widget placeholder = (assetUrl?.trim().isNotEmpty ?? false)
        ? Image.asset(
            assetUrl!.trim(),
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          )
        : ColoredBox(
            color: theme.colors.muted,
            child: Center(
              child: Icon(
                FLucideIcons.userRound,
                size: size * 0.42,
                color: theme.colors.mutedForeground,
              ),
            ),
          );

    final raw = imageUrl?.trim();
    final hasPhoto = raw != null && raw.isNotEmpty;
    final display = hasPhoto ? (displayImageUrl(raw, width: 256) ?? raw) : null;

    // Decode di ukuran layar, bukan resolusi asli: feed berisi banyak avatar
    // 40px, decode gambar 512px+ per baris = jank saat scroll.
    final cacheWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();

    final Widget child;
    if (hasPhoto) {
      child = Image.network(
        raw,
        width: size,
        height: size,
        cacheWidth: cacheWidth,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) {
          if (display != null && display.isNotEmpty && display != raw) {
            return Image.network(
              display,
              width: size,
              height: size,
              cacheWidth: cacheWidth,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => placeholder,
            );
          }
          return placeholder;
        },
      );
    } else {
      child = placeholder;
    }

    final photo = Semantics(
      label: name,
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(child: child),
      ),
    );
    final id = userId?.trim() ?? '';
    final handle = username?.trim() ?? '';
    if (id.isEmpty && handle.isEmpty) return photo;
    if (onlineIndicator == UserAvatarOnlineIndicator.none) return photo;
    try {
      ProviderScope.containerOf(context, listen: false);
    } on StateError {
      return photo;
    }
    return _OnlineAvatar(
      userId: id,
      username: handle,
      size: size,
      photo: photo,
      onlineDotHalo: onlineDotHalo,
    );
  }
}

class _OnlineAvatar extends ConsumerWidget {
  const _OnlineAvatar({
    required this.userId,
    required this.username,
    required this.size,
    required this.photo,
    this.onlineDotHalo,
  });

  final String userId;
  final String username;
  final double size;
  final Widget photo;
  final Color? onlineDotHalo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStatusProvider).value;
    final online = ref
        .watch(onlinePresenceProvider)
        .isOtherOnline(
          userId: userId,
          username: username,
          selfUserId: auth?.userId,
          selfUsername: auth?.username,
        );
    final theme = context.theme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        photo,
        if (online)
          Positioned(
            right: UserAvatar.onlineDotCornerOffset,
            bottom: UserAvatar.onlineDotCornerOffset,
            child: UserAvatarOnlineDot(
              size: size,
              haloColor: onlineDotHalo,
            ),
          ),
      ],
    );
  }
}

/// Titik hijau presence di sudut kanan bawah avatar (atau frame lebih besar).
class UserAvatarOnlineDot extends StatelessWidget {
  const UserAvatarOnlineDot({
    super.key,
    required this.size,
    this.layoutDiameter,
    this.haloColor,
  });

  /// Diameter foto - dipakai hitung ukuran titik.
  final double size;

  /// Override diameter kotak titik (mis. badge sudut cincin Jinye = 15).
  final double? layoutDiameter;

  /// Pemisa titik dari latar di belakangnya. Default = [FColors.background].
  final Color? haloColor;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final dot = layoutDiameter ?? UserAvatar.onlineDotSize(size);
    final halo = haloColor ?? theme.colors.background;
    return Semantics(
      label: AppLocalizations.of(context).presenceOnline,
      child: DecoratedBox(
        key: UserAvatar.onlineDotKey,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colors.success,
          border: Border.all(color: halo, width: 1.5),
        ),
        child: SizedBox(width: dot, height: dot),
      ),
    );
  }
}
