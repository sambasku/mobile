import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/f_colors_x.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../presence/presentation/online_presence_provider.dart';
import '../../../../shared/widgets/user_avatar.dart';

/// Geometri cincin story Jinye — satu sumber kebenaran untuk layout + badge.
///
/// [BoxDecoration] border menggambar **ke dalam** kotak; diameter layout =
/// avatar + 2×gap. Jangan tambah 2×border ke ukuran [SizedBox].
abstract final class JinyeCircleRingMetrics {
  static const double defaultAvatarSize = 52;
  static const double defaultInnerPad = 2;
  static const double defaultBorderWidth = 2.5;

  static double frameDiameter({
    double avatarSize = defaultAvatarSize,
    double innerPad = defaultInnerPad,
  }) =>
      avatarSize + 2 * innerPad;

  /// Jari-jari garis tengah stroke cincin (lingkaran hijau/abu).
  static double ringStrokeCenterRadius({
    required double frameDiameter,
    double borderWidth = defaultBorderWidth,
  }) =>
      frameDiameter / 2 - borderWidth / 2;

  /// Pusat badge di sudut kanan-bawah pada garis tengah cincin (45°).
  static Offset strokeBadgeTopLeft({
    required double frameDiameter,
    required double badgeLayoutSize,
    double borderWidth = defaultBorderWidth,
  }) {
    final center = frameDiameter / 2;
    final r = ringStrokeCenterRadius(
      frameDiameter: frameDiameter,
      borderWidth: borderWidth,
    );
    final badgeCenter = center + r * math.sqrt1_2;
    return Offset(
      badgeCenter - badgeLayoutSize / 2,
      badgeCenter - badgeLayoutSize / 2,
    );
  }

  /// Pusat badge di tepi lingkaran **foto** (45°), untuk header story tanpa cincin.
  static Offset photoRimBadgeTopLeft({
    required double avatarSize,
    required double badgeLayoutSize,
  }) {
    final center = avatarSize / 2;
    final rim = avatarSize / 2;
    final badgeCenter = center + rim * math.sqrt1_2;
    return Offset(
      badgeCenter - badgeLayoutSize / 2,
      badgeCenter - badgeLayoutSize / 2,
    );
  }

  /// Lebar/tinggi kotak Stack avatar + titik di tepi foto (titik tidak terpotong).
  static double photoBadgeFrameSize({
    required double avatarSize,
    required double badgeLayoutSize,
  }) {
    final tl = photoRimBadgeTopLeft(
      avatarSize: avatarSize,
      badgeLayoutSize: badgeLayoutSize,
    );
    return math.max(avatarSize, tl.dx + badgeLayoutSize);
  }

  /// Titik presence sudut — selaras [JinyeCircleRingFrame.addBadgeSize] di strip,
  /// min 10px supaya header story / avatar kecil tetap kebaca.
  static double cornerPresenceBadgeSize(double avatarPhotoSize) {
    final scaled = JinyeCircleRingFrame.addBadgeSize *
        avatarPhotoSize /
        defaultAvatarSize;
    return scaled.clamp(10.0, JinyeCircleRingFrame.addBadgeSize);
  }
}

/// Avatar + cincin story + badge opsional (online / tambah).
class JinyeCircleRingFrame extends StatelessWidget {
  /// Frame 56×56 (avatar 52 + gap) — untuk assert layout di test.
  static const frameKey = Key('jinyeCircleRingFrame');

  const JinyeCircleRingFrame({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.ringColor,
    this.avatarSize = JinyeCircleRingMetrics.defaultAvatarSize,
    this.innerPad = JinyeCircleRingMetrics.defaultInnerPad,
    this.borderWidth = JinyeCircleRingMetrics.defaultBorderWidth,
    this.onlineDot,
    this.addBadgeSemantics,
    this.showAddBadge = false,
  });

  final String name;
  final String? imageUrl;
  final Color ringColor;
  final double avatarSize;
  final double innerPad;
  final double borderWidth;
  final Widget? onlineDot;
  final String? addBadgeSemantics;
  final bool showAddBadge;

  static const addBadgeSize = 15.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final frame = JinyeCircleRingMetrics.frameDiameter(
      avatarSize: avatarSize,
      innerPad: innerPad,
    );

    final addTopLeft = showAddBadge
        ? JinyeCircleRingMetrics.strokeBadgeTopLeft(
            frameDiameter: frame,
            badgeLayoutSize: addBadgeSize,
            borderWidth: borderWidth,
          )
        : null;

    return SizedBox(
      key: frameKey,
      width: frame,
      height: frame,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: frame,
            height: frame,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: borderWidth),
              ),
              child: Padding(
                padding: EdgeInsets.all(innerPad),
                child: UserAvatar(
                  name: name,
                  imageUrl: imageUrl,
                  size: avatarSize,
                  onlineIndicator: UserAvatarOnlineIndicator.none,
                ),
              ),
            ),
          ),
          if (onlineDot != null) onlineDot!,
          if (showAddBadge && addTopLeft != null)
            Positioned(
              left: addTopLeft.dx,
              top: addTopLeft.dy,
              child: Semantics(
                label: addBadgeSemantics,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colors.success,
                    border: Border.all(
                      color: theme.colors.background,
                      width: 1.5,
                    ),
                  ),
                  child: SizedBox(
                    width: addBadgeSize,
                    height: addBadgeSize,
                    child: Icon(
                      FLucideIcons.plus,
                      size: 10,
                      color: theme.colors.onSuccess,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Titik hijau presence di garis cincin story.
class JinyeCircleOnlineDot extends StatelessWidget {
  const JinyeCircleOnlineDot({
    super.key,
    required this.frameDiameter,
    required this.avatarSize,
    required this.badgeKey,
    this.borderWidth = JinyeCircleRingMetrics.defaultBorderWidth,
  });

  final double frameDiameter;
  final double avatarSize;
  final Key badgeKey;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final badgeLayout = JinyeCircleRingFrame.addBadgeSize;
    final topLeft = JinyeCircleRingMetrics.strokeBadgeTopLeft(
      frameDiameter: frameDiameter,
      badgeLayoutSize: badgeLayout,
      borderWidth: borderWidth,
    );

    return Positioned(
      left: topLeft.dx,
      top: topLeft.dy,
      child: Semantics(
        label: AppLocalizations.of(context).presenceOnline,
        child: KeyedSubtree(
          key: badgeKey,
          child: UserAvatarOnlineDot(
            size: avatarSize,
            layoutDiameter: badgeLayout,
            haloColor: theme.colors.background,
          ),
        ),
      ),
    );
  }
}

/// Avatar header story viewer (26px) + titik presence, tanpa cincin strip.
class JinyeStoryHeaderAvatar extends ConsumerWidget {
  const JinyeStoryHeaderAvatar({
    super.key,
    required this.name,
    required this.imageUrl,
    this.userId,
    this.username,
    required this.showOnlinePresence,
    this.excludeDotSemantics = false,
  });

  static const avatarSize = 26.0;
  static const onlineDotHalo = Color(0xB3000000);
  static const presenceDotKey = Key('jinyeStoryHeaderOnlineDot');
  static const onlineStatusLabelKey = Key('jinyeStoryOnlineStatusLabel');

  final String name;
  final String? imageUrl;
  final String? userId;
  final String? username;
  final bool showOnlinePresence;

  /// Teks "Sedang online" dipindah ke kanan header — titik tanpa label ganda.
  final bool excludeDotSemantics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = UserAvatar(
      name: name,
      imageUrl: imageUrl,
      size: avatarSize,
      userId: userId,
      username: username,
      onlineIndicator: UserAvatarOnlineIndicator.none,
    );

    if (!showOnlinePresence) return photo;

    final id = userId?.trim() ?? '';
    final handle = username?.trim() ?? '';
    if (id.isEmpty && handle.isEmpty) return photo;

    final auth = ref.watch(authStatusProvider).value;
    final online = ref
        .watch(onlinePresenceProvider)
        .isOtherOnline(
          userId: id,
          username: handle,
          selfUserId: auth?.userId,
          selfUsername: auth?.username,
        );
    if (!online) return photo;

    final dotLayout =
        JinyeCircleRingMetrics.cornerPresenceBadgeSize(avatarSize);
    final topLeft = JinyeCircleRingMetrics.photoRimBadgeTopLeft(
      avatarSize: avatarSize,
      badgeLayoutSize: dotLayout,
    );
    final frame = JinyeCircleRingMetrics.photoBadgeFrameSize(
      avatarSize: avatarSize,
      badgeLayoutSize: dotLayout,
    );

    return SizedBox(
      width: frame,
      height: frame,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          photo,
          Positioned(
            left: topLeft.dx,
            top: topLeft.dy,
            child: KeyedSubtree(
              key: presenceDotKey,
              child: excludeDotSemantics
                  ? ExcludeSemantics(
                      child: UserAvatarOnlineDot(
                        size: avatarSize,
                        layoutDiameter: dotLayout,
                        haloColor: onlineDotHalo,
                      ),
                    )
                  : UserAvatarOnlineDot(
                      size: avatarSize,
                      layoutDiameter: dotLayout,
                      haloColor: onlineDotHalo,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label "Sedang online" di kanan header story — satu baris dengan avatar.
class JinyeStoryOnlineStatusLabel extends StatelessWidget {
  const JinyeStoryOnlineStatusLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.presenceOnline,
      child: Text(
        l10n.presenceOnline,
        key: JinyeStoryHeaderAvatar.onlineStatusLabelKey,
        style: theme.typography.body.xs2.copyWith(
          fontWeight: FontWeight.w600,
          height: 1,
          color: Colors.white.withValues(alpha: 0.92),
          shadows: const [
            Shadow(color: Color(0x99000000), blurRadius: 6),
          ],
        ),
      ),
    );
  }
}