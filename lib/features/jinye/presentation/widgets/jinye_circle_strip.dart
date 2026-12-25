import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/f_colors_x.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../presence/presentation/online_presence_provider.dart';
import '../../data/jinye_providers.dart';
import '../../jinye_router.dart';
import '../pages/jinye_circle_viewer_page.dart';
import '../utils/jinye_circle_playlist.dart';
import 'jinye_circle_ring_frame.dart';

/// Lebar satu slot (avatar + gutter) - dipakai hitung dummy pengisi.
const double _kSlotWidth = 68;
const double _kAvatarSize = JinyeCircleRingMetrics.defaultAvatarSize;
const double _kFrameSize =
    _kAvatarSize + 2 * JinyeCircleRingMetrics.defaultInnerPad;
const double _kStripHeight = 84;
const int _kMinVisibleSlots = 5;

class JinyeCircleStrip extends ConsumerWidget {
  const JinyeCircleStrip({super.key});

  /// Titik presence di garis cincin story.
  static const onlinePresenceBadgeKey = Key('jinyeCircleOnlinePresenceBadge');

  @visibleForTesting
  static double frameDiameterForTest(double avatarSize) =>
      JinyeCircleRingMetrics.frameDiameter(avatarSize: avatarSize);

  @visibleForTesting
  static Offset onlineDotTopLeftForTest({
    required double frameDiameter,
    required double dotLayoutSize,
  }) =>
      JinyeCircleRingMetrics.strokeBadgeTopLeft(
        frameDiameter: frameDiameter,
        badgeLayoutSize: dotLayoutSize,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider).value;
    final circles = ref.watch(jinyeCirclesProvider);
    final localSeen = ref.watch(jinyeCircleLocalSeenIdsProvider);
    final theme = context.theme;

    // skipLoadingOnReload: refetch (auth key / invalidate) jangan flash skeleton
    // di atas data lama - itu yang terasa "load 2x" di beranda.
    return circles.when(
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
      loading: () => const _JinyeCircleStripSkeleton(),
      error: (_, _) => const SizedBox.shrink(),
      data: (page) {
        final isAuth = auth?.isAuth == true;
        // skipLoadingOnReload bisa menyisakan `me` lama setelah logout -
        // jangan tampilkan ring sendiri / CTA buat bila sudah guest.
        final own = isAuth ? page.me : null;
        final others = page.items;
        // Login: `me` selalu ada (jinyeId boleh null = CTA buat). Hanya
        // sembunyikan saat guest + tidak ada ring orang lain.
        if (own == null && others.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Text(
                  l10n.jinyeCircleHeading,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colors.foreground,
                    height: 1.2,
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final realCount = (own != null ? 1 : 0) + others.length;
                  // +1 supaya baris terisi sampai tepi layar (sering sisa
                  // celah ~1 slot setelah floor).
                  final fitCount =
                      ((constraints.maxWidth / _kSlotWidth).floor() + 1).clamp(
                        _kMinVisibleSlots,
                        12,
                      );
                  final dummyCount = (fitCount - realCount).clamp(0, 12);

                  return SizedBox(
                    height: _kStripHeight,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      children: [
                        if (own != null)
                          _CircleTile(
                            name:
                                own.displayName ??
                                own.username ??
                                l10n.jinyeDetailTitle,
                            avatarUrl: own.avatarUrl,
                            userId: own.userId,
                            username: own.username,
                            // API hardcode me.seen=true; pakai localSeen supaya
                            // ring hijau sampai dibuka, lalu muted seperti orang lain.
                            seen: jinyeCircleRingSeen(own.slides, localSeen),
                            segmentSeen: [
                              for (final slide in own.slides)
                                slide.seen || localSeen.contains(slide.jinyeId),
                            ],
                            isOwn: true,
                            hasJinye: own.jinyeId != null,
                            addBadgeSemantics:
                                l10n.jinyeCircleAddBadgeSemantics,
                            onTap: () {
                              if (!isAuth) {
                                context.push('/login');
                                return;
                              }
                              if (own.jinyeId == null) {
                                context.push(JinyeRouter.create.path);
                                return;
                              }
                              // Playlist penuh (own + orang lain) supaya swipe
                              // antar ring jalan; mulai dari ring sendiri.
                              final playlist = buildJinyeCirclePlaylist(
                                own: own,
                                others: others,
                                ownFallbackName: l10n.jinyeDetailTitle,
                                localSeen: localSeen,
                              );
                              _openViewer(
                                context,
                                auth?.userId,
                                playlist,
                                initialIndex: jinyeCircleOpenIndex(
                                  playlist,
                                  own.userId,
                                ),
                              );
                            },
                          ),
                        for (final item in others)
                          _CircleTile(
                            name:
                                item.displayName ??
                                item.username ??
                                l10n.jinyeDetailTitle,
                            avatarUrl: item.avatarUrl,
                            userId: item.userId,
                            username: item.username,
                            seen: item.seen ||
                                jinyeCircleRingSeen(item.slides, localSeen),
                            segmentSeen: [
                              for (final slide in item.slides)
                                slide.seen || localSeen.contains(slide.jinyeId),
                            ],
                            onTap: () {
                              if (!isAuth) {
                                context.push('/login');
                                return;
                              }
                              final playlist = buildJinyeCirclePlaylist(
                                own: own,
                                others: others,
                                ownFallbackName: l10n.jinyeDetailTitle,
                                localSeen: localSeen,
                              );
                              _openViewer(
                                context,
                                auth?.userId,
                                playlist,
                                initialIndex: jinyeCircleOpenIndex(
                                  playlist,
                                  item.userId,
                                ),
                              );
                            },
                          ),
                        for (var i = 0; i < dummyCount; i++)
                          const _DummyCircleTile(),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _openViewer(
    BuildContext context,
    String? authUserId,
    List<JinyeCircleViewerEntry> entries, {
    int initialIndex = 0,
  }) {
    if (entries.isEmpty) return;
    context.push(
      JinyeRouter.circlesViewer.path,
      extra: JinyeCircleViewerArgs(
        entries: entries,
        initialIndex: initialIndex,
        authUserId: authUserId,
      ),
    );
  }
}

class _CircleTile extends ConsumerWidget {
  const _CircleTile({
    required this.name,
    required this.avatarUrl,
    required this.seen,
    required this.onTap,
    this.segmentSeen = const [],
    this.userId,
    this.username,
    this.isOwn = false,
    this.hasJinye = true,
    this.addBadgeSemantics,
  });

  final String name;
  final String? avatarUrl;
  final String? userId;
  final String? username;
  final bool seen;
  final List<bool> segmentSeen;
  final bool isOwn;
  final bool hasJinye;
  final String? addBadgeSemantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final showAddBadge = isOwn && !hasJinye;
    // Unseen = warna logo (jinyeUnseen). Own tanpa Jinye = muted + badge +.
    // Own dengan Jinye = sama orang lain (warna logo → muted setelah dibuka).
    final Color ringColor;
    if (showAddBadge) {
      ringColor = theme.colors.mutedForeground.withValues(alpha: 0.45);
    } else if (seen) {
      ringColor = theme.colors.mutedForeground.withValues(alpha: 0.45);
    } else {
      ringColor = theme.colors.jinyeUnseen;
    }
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: _kSlotWidth - 8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _JinyeCircleRingTile(
                name: name,
                avatarUrl: avatarUrl,
                ringColor: ringColor,
                segmentSeen: segmentSeen,
                segmentUnseenColor: theme.colors.jinyeUnseen,
                segmentSeenColor:
                    theme.colors.mutedForeground.withValues(alpha: 0.45),
                showAddBadge: showAddBadge,
                addBadgeSemantics: addBadgeSemantics,
                isOwn: isOwn,
                userId: userId,
                username: username,
              ),
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                  height: 1.05,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JinyeCircleRingTile extends ConsumerWidget {
  const _JinyeCircleRingTile({
    required this.name,
    required this.avatarUrl,
    required this.ringColor,
    required this.showAddBadge,
    this.segmentSeen = const [],
    this.segmentUnseenColor,
    this.segmentSeenColor,
    required this.isOwn,
    this.addBadgeSemantics,
    this.userId,
    this.username,
  });

  final String name;
  final String? avatarUrl;
  final Color ringColor;
  final List<bool> segmentSeen;
  final Color? segmentUnseenColor;
  final Color? segmentSeenColor;
  final bool showAddBadge;
  final bool isOwn;
  final String? addBadgeSemantics;
  final String? userId;
  final String? username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final frame = JinyeCircleRingMetrics.frameDiameter(
      avatarSize: _kAvatarSize,
    );
    Widget? onlineDot;
    if (!isOwn) {
      final id = userId?.trim() ?? '';
      final handle = username?.trim() ?? '';
      if (id.isNotEmpty || handle.isNotEmpty) {
        final auth = ref.watch(authStatusProvider).value;
        final online = ref
            .watch(onlinePresenceProvider)
            .isOtherOnline(
              userId: id,
              username: handle,
              selfUserId: auth?.userId,
              selfUsername: auth?.username,
            );
        if (online) {
          onlineDot = JinyeCircleOnlineDot(
            frameDiameter: frame,
            avatarSize: _kAvatarSize,
            badgeKey: JinyeCircleStrip.onlinePresenceBadgeKey,
          );
        }
      }
    }

    return JinyeCircleRingFrame(
      name: name,
      imageUrl: avatarUrl,
      ringColor: ringColor,
      segmentSeen: segmentSeen,
      segmentUnseenColor: segmentUnseenColor,
      segmentSeenColor: segmentSeenColor,
      showAddBadge: showAddBadge,
      addBadgeSemantics: addBadgeSemantics,
      onlineDot: onlineDot,
    );
  }
}

/// Slot kosong non-interaktif - mengisi sisi strip yang sepi.
class _DummyCircleTile extends StatelessWidget {
  const _DummyCircleTile();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final border = theme.colors.mutedForeground.withValues(alpha: 0.22);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: _kSlotWidth - 8,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: border, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(
                  JinyeCircleRingMetrics.defaultInnerPad,
                ),
                child: SizedBox(
                  width: _kAvatarSize,
                  height: _kAvatarSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colors.muted.withValues(alpha: 0.55),
                    ),
                    child: Icon(
                      FLucideIcons.userRound,
                      size: _kAvatarSize * 0.38,
                      color: theme.colors.mutedForeground.withValues(
                        alpha: 0.35,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Spacer tinggi teks supaya sejajar ring asli.
            SizedBox(
              height: 12,
              child: Center(
                child: Container(
                  width: 28,
                  height: 3,
                  decoration: BoxDecoration(
                    color: theme.colors.muted.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JinyeCircleStripSkeleton extends StatelessWidget {
  const _JinyeCircleStripSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Skeletonizer(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Bone(width: 88, height: 14),
            ),
            SizedBox(
              height: _kStripHeight,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: _kMinVisibleSlots,
                itemBuilder: (_, _) => const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: _kSlotWidth - 8,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Bone.circle(size: _kFrameSize),
                        SizedBox(height: 4),
                        Bone(width: 36, height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
