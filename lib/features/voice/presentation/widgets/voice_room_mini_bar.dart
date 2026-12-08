import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../providers/voice_room_provider.dart';
import '../providers/voice_room_ui_provider.dart';
import 'voice_chat_sheet.dart';
import 'voice_participant_avatar_row.dart';
import 'voice_participants_sheet.dart';

/// Mini bar global di atas bottom nav - gaya sama strip chat (1 baris padat).
class VoiceRoomMiniBar extends ConsumerWidget {
  const VoiceRoomMiniBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(voiceRoomProvider.select((s) => s.errorMessage), (_, msg) {
      if (msg == null || !context.mounted) return;
      final clearError = ref.read(voiceRoomProvider.notifier).clearError;
      showAppErrorSheet(context, message: msg).whenComplete(() {
        if (context.mounted) clearError();
      });
    });

    final room = ref.watch(voiceRoomProvider);
    if (!room.isInSession) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = FTheme.of(context);
    final colors = theme.colors;
    final reconnecting = room.phase == VoiceRoomPhase.reconnecting;
    final micSending = room.isMicSending;
    final tiles = VoiceParticipantTileData.fromRoomParticipants(
      room.participants,
      joinHighlightIds: room.joinHighlightIds,
    );

    final voice = ref.read(voiceRoomProvider.notifier);

    void openFullParticipants() {
      ref.read(voiceRoomUiExpandedProvider.notifier).collapse();
      showVoiceParticipantsSheet(context);
      unawaited(AnalyticsService.instance.logVoiceStripExpand());
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondary.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.border.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 6, 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 28,
              child: Row(
                children: [
                  Icon(
                    FLucideIcons.radio,
                    size: 14,
                    color: colors.primary,
                  ),
                  const Gap(6),
                  Expanded(
                    child: reconnecting
                        ? Text(
                            l10n.voiceReconnecting,
                            style: theme.typography.body.xs.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : tiles.isEmpty
                            ? Text(
                                l10n.voiceStripInRoom(room.participantCount),
                                style: theme.typography.body.xs.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              )
                            : VoiceParticipantAvatarRow(
                                tiles: tiles,
                                compact: true,
                                onOverflowTap: openFullParticipants,
                              ),
                  ),
                  _MiniIcon(
                    icon: FLucideIcons.messageCircle,
                    semanticsLabel: l10n.voiceMiniBarOpenChat,
                    onTap: () {
                      // ignore: discarded_futures
                      showVoiceChatSheet(context);
                    },
                  ),
                  _MiniIcon(
                    icon: FLucideIcons.users,
                    semanticsLabel: l10n.voiceShowParticipants,
                    onTap: openFullParticipants,
                  ),
                  _MiniMic(
                    muted: room.muted,
                    sending: micSending,
                    muteLabel: l10n.voiceMute,
                    unmuteLabel: l10n.voiceUnmute,
                    sendingLabel: l10n.voiceStripMicSending,
                    onTap: reconnecting ? null : voice.toggleMute,
                  ),
                  _MiniIcon(
                    icon: FLucideIcons.phoneOff,
                    semanticsLabel: l10n.voiceLeave,
                    color: colors.destructive,
                    onTap: () {
                      // ignore: discarded_futures
                      voice.leave();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIcon extends StatelessWidget {
  const _MiniIcon({
    required this.icon,
    required this.semanticsLabel,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 15,
            color: color ?? theme.colors.foreground,
          ),
        ),
      ),
    );
  }
}

class _MiniMic extends StatelessWidget {
  const _MiniMic({
    required this.muted,
    required this.sending,
    required this.muteLabel,
    required this.unmuteLabel,
    required this.sendingLabel,
    required this.onTap,
  });

  final bool muted;
  final bool sending;
  final String muteLabel;
  final String unmuteLabel;
  final String sendingLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final disabled = onTap == null;
    final live = sending && !muted;
    final Color iconColor;
    if (disabled) {
      iconColor = theme.colors.mutedForeground.withValues(alpha: 0.4);
    } else if (muted) {
      iconColor = theme.colors.mutedForeground;
    } else if (live) {
      iconColor = theme.colors.primary;
    } else {
      iconColor = theme.colors.foreground;
    }

    return Semantics(
      button: true,
      label: muted ? unmuteLabel : (live ? sendingLabel : muteLabel),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 28,
          height: 28,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: live
                  ? theme.colors.primary.withValues(alpha: 0.18)
                  : null,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: live
                    ? theme.colors.primary.withValues(alpha: 0.7)
                    : const Color(0x00000000),
                width: 1,
              ),
            ),
            child: Icon(
              muted ? FLucideIcons.micOff : FLucideIcons.mic,
              size: 15,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}