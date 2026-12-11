import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/voice_repository.dart';
import '../providers/voice_room_provider.dart';
import 'voice_participant_avatar.dart';

class VoiceParticipantTileData {
  const VoiceParticipantTileData({
    required this.identity,
    required this.name,
    this.username,
    this.imageUrl,
    this.muted = false,
    this.speaking = false,
    this.highlightJoin = false,
  });

  final String identity;
  final String name;
  final String? username;
  final String? imageUrl;
  final bool muted;
  final bool speaking;
  final bool highlightJoin;

  VoiceParticipantRingMode get ringMode {
    if (speaking) return VoiceParticipantRingMode.speaking;
    if (highlightJoin) return VoiceParticipantRingMode.joinFlash;
    return VoiceParticipantRingMode.none;
  }

  static List<VoiceParticipantTileData> fromRoomParticipants(
    List<VoiceRoomParticipant> participants, {
    required Set<String> joinHighlightIds,
  }) {
    return participants
        .map(
          (p) => VoiceParticipantTileData(
            identity: p.identity,
            name: p.name,
            username: p.username,
            imageUrl: p.avatarUrl,
            muted: p.muted,
            speaking: p.speaking,
            highlightJoin: joinHighlightIds.contains(p.identity),
          ),
        )
        .toList();
  }

  static List<VoiceParticipantTileData> fromSummary(
    List<VoiceRoomSummaryParticipant> participants, {
    required Set<String> joinHighlightIds,
  }) {
    return participants
        .map(
          (p) => VoiceParticipantTileData(
            identity: p.userId,
            name: p.displayName,
            username: p.username,
            imageUrl: p.avatarUrl,
            highlightJoin: joinHighlightIds.contains(p.userId),
          ),
        )
        .toList();
  }
}

class VoiceParticipantAvatarRow extends StatelessWidget {
  const VoiceParticipantAvatarRow({
    super.key,
    required this.tiles,
    required this.compact,
    this.expanded = false,
    this.onOverflowTap,
    this.avatarSize = VoiceParticipantAvatarMetrics.stripAvatarSize,
  });

  final List<VoiceParticipantTileData> tiles;
  final bool compact;
  final bool expanded;
  final VoidCallback? onOverflowTap;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = FTheme.of(context);
    if (tiles.isEmpty) return const SizedBox.shrink();

    final sorted = [...tiles]
      ..sort((a, b) {
        if (a.speaking != b.speaking) return a.speaking ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

  if (expanded) {
      return SizedBox(
        height: avatarSize + 4,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: sorted.length,
          separatorBuilder: (_, _) => const Gap(6),
          itemBuilder: (context, index) {
            final t = sorted[index];
            return VoiceParticipantAvatar(
              name: t.name,
              imageUrl: t.imageUrl,
              username: t.username,
              size: avatarSize,
              muted: t.muted,
              ringMode: t.ringMode,
            );
          },
        ),
      );
    }

    final max = VoiceParticipantAvatarMetrics.stripCompactMax;
    final visible = sorted.take(max).toList();
    final overflow = sorted.length - visible.length;
    final step = avatarSize - VoiceParticipantAvatarMetrics.stripOverlap;
    final stackWidth = visible.isEmpty
        ? 0.0
        : avatarSize + (visible.length - 1) * step;

    return SizedBox(
      height: avatarSize,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (visible.isNotEmpty)
            SizedBox(
              width: stackWidth,
              height: avatarSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < visible.length; i++)
                    Positioned(
                      left: i * step,
                      child: VoiceParticipantAvatar(
                        name: visible[i].name,
                        imageUrl: visible[i].imageUrl,
                        username: visible[i].username,
                        size: avatarSize,
                        muted: visible[i].muted,
                        ringMode: visible[i].ringMode,
                      ),
                    ),
                ],
              ),
            ),
          if (overflow > 0) ...[
            const Gap(4),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onOverflowTap,
              child: Semantics(
                button: true,
                label: l10n.voiceAvatarOverflow(overflow),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.muted.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: avatarSize,
                    height: avatarSize,
                    child: Center(
                      child: Text(
                        '+$overflow',
                        style: theme.typography.body.xs2.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}