import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/f_colors_x.dart';
import '../../../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../../../features/presence/presentation/online_presence_provider.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../domain/entities/feed_activity_item.dart';

/// Avatar baris feed: foto profil (atau ikon user) plus badge jenis di kanan bawah.
///
/// Foto dan fallback ikon user diurus [UserAvatar]. Badge memakai ikon
/// aksi per [kind] dengan latar solid supaya tetap terbaca di atas foto.
/// Saat aktor online, latar badge hijau (#442); offline = warna kind.
class ActivityKindAvatar extends ConsumerWidget {
  const ActivityKindAvatar({
    super.key,
    required this.kind,
    this.imageUrl,
    this.name,
    this.username,
    this.size = 36,
  });

  final FeedActivityKind kind;
  final String? imageUrl;

  /// Handle aktor. Feed tidak mengirim user id.
  final String? username;

  /// Diteruskan ke [UserAvatar] sebagai label semantics.
  final String? name;

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final style = _styleFor(kind, theme);
    final badge = size * 0.4;
    final handle = username?.trim() ?? '';
    final auth = ref.watch(authStatusProvider).value;
    final online = handle.isNotEmpty
        ? ref.watch(onlinePresenceProvider).isOtherOnline(
              username: handle,
              selfUserId: auth?.userId,
              selfUsername: auth?.username,
            )
        : false;
    final badgeColor = online ? theme.colors.success : style.foreground;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          UserAvatar(
            name: name,
            imageUrl: imageUrl,
            size: size,
            username: username,
            onlineIndicator: UserAvatarOnlineIndicator.none,
          ),
          Positioned(
            right: -1,
            bottom: -1,
            // Icon digambar sebagai glyph. Skeletonizer menggantinya dengan
            // tulang dari baseline font, bukan dari kotak ikon, jadi di badge
            // ~16px tulang itu geser dari pusat lingkaran. Leaf memaksa satu
            // tulang lingkaran dan tidak menggambar glyph-nya.
            child: Skeleton.leaf(
              child: DecoratedBox(
                key: online ? ActivityKindAvatar.onlineBadgeKey : null,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colors.background,
                    width: 1.5,
                  ),
                ),
                child: SizedBox(
                  width: badge,
                  height: badge,
                  child: Icon(
                    style.icon,
                    size: badge * 0.55,
                    color: online
                        ? theme.colors.onSuccess
                        : theme.colors.background,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const onlineBadgeKey = Key('activityKindAvatarOnlineBadge');

  static _KindAvatarStyle _styleFor(FeedActivityKind kind, FThemeData theme) {
    final primary = theme.colors.primary;
    final secondary = theme.colors.secondaryForeground;
    final mutedFg = theme.colors.mutedForeground;

    switch (kind) {
      case FeedActivityKind.word:
        return _KindAvatarStyle(
          icon: FLucideIcons.bookOpen,
          foreground: primary,
        );
      case FeedActivityKind.comment:
        return _KindAvatarStyle(
          icon: FLucideIcons.messageCircle,
          foreground: secondary,
        );
      case FeedActivityKind.vote:
      case FeedActivityKind.voteUp:
        // #99: vote naik = panah naik hijau.
        return _KindAvatarStyle(
          icon: FLucideIcons.arrowUp,
          foreground: theme.colors.success,
        );
      case FeedActivityKind.voteDown:
        // Copy feed: "perlu dicek ulang" - circleHelp, bukan panah turun.
        return _KindAvatarStyle(
          icon: FLucideIcons.circleHelp,
          foreground: theme.colors.destructive,
        );
      case FeedActivityKind.chat:
        return _KindAvatarStyle(
          icon: FLucideIcons.messageCircle,
          foreground: primary,
        );
      case FeedActivityKind.leaderboardRank:
        return _KindAvatarStyle(icon: FLucideIcons.trophy, foreground: primary);
      case FeedActivityKind.tujuman:
        return _KindAvatarStyle(icon: FLucideIcons.grid3x3, foreground: primary);
      case FeedActivityKind.discussion:
        return _KindAvatarStyle(
          icon: FLucideIcons.messagesSquare,
          foreground: secondary,
        );
      case FeedActivityKind.wordImage:
        return _KindAvatarStyle(icon: FLucideIcons.image, foreground: primary);
      case FeedActivityKind.wordAudio:
        return _KindAvatarStyle(icon: FLucideIcons.mic, foreground: secondary);
      case FeedActivityKind.pronunciation:
        return _KindAvatarStyle(
          icon: FLucideIcons.audioLines,
          foreground: primary,
        );
      case FeedActivityKind.example:
        return _KindAvatarStyle(
          icon: FLucideIcons.textQuote,
          foreground: secondary,
        );
      case FeedActivityKind.searchMiss:
        return _KindAvatarStyle(
          icon: FLucideIcons.searchX,
          foreground: mutedFg,
        );
      case FeedActivityKind.welcome:
        return _KindAvatarStyle(
          icon: FLucideIcons.sparkles,
          foreground: primary,
        );
      case FeedActivityKind.avatarUpdate:
        return _KindAvatarStyle(
          icon: FLucideIcons.userRound,
          foreground: primary,
        );
      case FeedActivityKind.cardShare:
        return _KindAvatarStyle(
          icon: FLucideIcons.share2,
          foreground: secondary,
        );
      case FeedActivityKind.suggestion:
        return _KindAvatarStyle(
          icon: FLucideIcons.pencilLine,
          foreground: primary,
        );
      case FeedActivityKind.contribution:
        return _KindAvatarStyle(
          icon: FLucideIcons.filePlus2,
          foreground: primary,
        );
      case FeedActivityKind.verification:
        // Verifikasi = centang simple. Konteks datang dari label
        // "memverifikasi" di sebelahnya; badgeCheck dirasa terlalu ramai.
        return _KindAvatarStyle(
          icon: FLucideIcons.check,
          foreground: theme.colors.success,
        );
      case FeedActivityKind.placePhoto:
        return _KindAvatarStyle(
          icon: FLucideIcons.mapPin,
          foreground: secondary,
        );
      case FeedActivityKind.placeListing:
        return _KindAvatarStyle(
          icon: FLucideIcons.mapPinPlus,
          foreground: secondary,
        );
      case FeedActivityKind.event:
        return _KindAvatarStyle(
          icon: FLucideIcons.calendarPlus,
          foreground: secondary,
        );
      case FeedActivityKind.usaha:
        return _KindAvatarStyle(
          icon: FLucideIcons.store,
          foreground: secondary,
        );
      case FeedActivityKind.layanan:
        return _KindAvatarStyle(
          icon: FLucideIcons.phone,
          foreground: secondary,
        );
      case FeedActivityKind.culinary:
        return _KindAvatarStyle(
          icon: FLucideIcons.utensilsCrossed,
          foreground: secondary,
        );
      case FeedActivityKind.pantun:
        return _KindAvatarStyle(
          icon: FLucideIcons.feather,
          foreground: secondary,
        );
      case FeedActivityKind.jinye:
        return _KindAvatarStyle(
          icon: FLucideIcons.messageCircle,
          foreground: secondary,
        );
      case FeedActivityKind.bekesah:
        return _KindAvatarStyle(
          icon: FLucideIcons.bookOpen,
          foreground: secondary,
        );
      case FeedActivityKind.karya:
        return _KindAvatarStyle(
          icon: FLucideIcons.clapperboard,
          foreground: secondary,
        );
      case FeedActivityKind.article:
        return _KindAvatarStyle(
          icon: FLucideIcons.bookOpen,
          foreground: secondary,
        );
      case FeedActivityKind.tuturAdat:
        return _KindAvatarStyle(
          icon: FLucideIcons.scrollText,
          foreground: secondary,
        );
      case FeedActivityKind.announcement:
        // #102: pengumuman resmi dari admin - megaphone warna primary.
        return _KindAvatarStyle(
          icon: FLucideIcons.megaphone,
          foreground: primary,
        );
      case FeedActivityKind.bejelujor:
        return _KindAvatarStyle(
          icon: FLucideIcons.gitFork,
          foreground: secondary,
        );
    }
  }
}

class _KindAvatarStyle {
  const _KindAvatarStyle({required this.icon, required this.foreground});

  final IconData icon;
  final Color foreground;
}