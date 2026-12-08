import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/permission_helper.dart';
import '../../../dictionary/presentation/utils/ensure_microphone_ready.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../chat/data/chat_providers.dart';
import '../../../settings/settings_router.dart';
import '../providers/voice_opt_in_provider.dart';
import '../providers/voice_room_provider.dart';
import '../providers/voice_room_summary_provider.dart';
import '../providers/voice_room_ui_provider.dart';
import 'voice_participant_avatar_row.dart';
import 'voice_participants_sheet.dart';

/// Strip 1 baris di atas stream chat - minimal, bukan kartu tebal.
///
/// Gate: `voice_room_enabled` (API) ∧ opt-in SharedPreferences.
class VoiceRoomStrip extends ConsumerStatefulWidget {
  const VoiceRoomStrip({super.key});

  @override
  ConsumerState<VoiceRoomStrip> createState() => _VoiceRoomStripState();
}

class _VoiceRoomStripState extends ConsumerState<VoiceRoomStrip> {
  late final VoiceRoomSummaryController _summaryNotifier =
      ref.read(voiceRoomSummaryProvider.notifier);
  var _summaryWatching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _summaryNotifier.watch();
      _summaryWatching = true;
    });
  }

  @override
  void dispose() {
    if (_summaryWatching) {
      _summaryNotifier.unwatch();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caps = ref.watch(chatCapabilitiesProvider).asData?.value;
    if (caps == null || !caps.voiceRoomEnabled) {
      return const SizedBox.shrink();
    }

    final optIn = ref.watch(voiceRoomOptInProvider);
    final room = ref.watch(voiceRoomProvider);
    final summary = ref.watch(voiceRoomSummaryProvider);
    final expanded = ref.watch(voiceRoomUiExpandedProvider);
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;

    ref.listen(
      voiceRoomProvider.select((s) => (s.errorMessage, s.errorCode)),
      (_, record) {
        final (msg, code) = record;
        if (msg == null || !context.mounted) return;
        final clearError = ref.read(voiceRoomProvider.notifier).clearError;
        if (code == 'MIC_PERMANENTLY_DENIED') {
          showMicrophonePermissionDeniedDialog(context).whenComplete(() {
            if (context.mounted) clearError();
          });
          return;
        }
        showAppErrorSheet(context, message: msg).whenComplete(() {
          if (context.mounted) clearError();
        });
      },
    );

    final colors = FTheme.of(context).colors;

    return Padding(
      // Jarak ke peringatan privasi di bawah. Jarak ke list chat ada di parent.
      padding: const EdgeInsets.only(bottom: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.secondary.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colors.border.withValues(alpha: 0.7)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 6, 4),
          child: optIn
              ? _ActiveStrip(
                  l10n: l10n,
                  room: room,
                  summary: summary,
                  expanded: expanded,
                  isAuth: isAuth,
                  onLogin: () => context.push('/login'),
                  onJoin: () async {
                    final ready = await ensureMicrophoneReady(context);
                    if (!context.mounted || !ready) return;
                    await ref.read(voiceRoomProvider.notifier).join(l10n);
                  },
                  onLeave: () => ref.read(voiceRoomProvider.notifier).leave(),
                  onMute: () =>
                      ref.read(voiceRoomProvider.notifier).toggleMute(),
                  onShowParticipants: () =>
                      showVoiceParticipantsSheet(context),
                  onToggleExpand: () {
                    final next = !expanded;
                    ref.read(voiceRoomUiExpandedProvider.notifier).toggle();
                    if (next) {
                      unawaited(AnalyticsService.instance.logVoiceStripExpand());
                    } else {
                      unawaited(
                        AnalyticsService.instance.logVoiceStripCollapse(),
                      );
                    }
                  },
                  onExpandFromOverflow: () {
                    if (!expanded) {
                      ref.read(voiceRoomUiExpandedProvider.notifier).expand();
                      unawaited(AnalyticsService.instance.logVoiceStripExpand());
                    }
                  },
                )
              : _OptInHint(
                  l10n: l10n,
                  onOpenSettings: () =>
                      context.push(SettingsRouter.root.path),
                ),
        ),
      ),
    );
  }
}

class _OptInHint extends StatelessWidget {
  const _OptInHint({required this.l10n, required this.onOpenSettings});

  final AppLocalizations l10n;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    return Row(
      children: [
        Icon(
          FLucideIcons.audioLines,
          size: 14,
          color: theme.colors.mutedForeground,
        ),
        const Gap(6),
        Expanded(
          child: Text(
            l10n.voiceStripOptInHint,
            style: theme.typography.body.xs2.copyWith(
              color: theme.colors.mutedForeground,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onOpenSettings,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              l10n.voiceStripOpenSettings,
              style: theme.typography.body.xs2.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActiveStrip extends StatelessWidget {
  const _ActiveStrip({
    required this.l10n,
    required this.room,
    required this.summary,
    required this.expanded,
    required this.isAuth,
    required this.onLogin,
    required this.onJoin,
    required this.onLeave,
    required this.onMute,
    required this.onShowParticipants,
    required this.onToggleExpand,
    required this.onExpandFromOverflow,
  });

  final AppLocalizations l10n;
  final VoiceRoomState room;
  final VoiceRoomSummaryState summary;
  final bool expanded;
  final bool isAuth;
  final VoidCallback onLogin;
  final VoidCallback onJoin;
  final VoidCallback onLeave;
  final VoidCallback onMute;
  final VoidCallback onShowParticipants;
  final VoidCallback onToggleExpand;
  final VoidCallback onExpandFromOverflow;

  @override
  Widget build(BuildContext context) {
    final busy = room.phase == VoiceRoomPhase.connecting;
    final inSession = room.isInSession;
    final reconnecting = room.phase == VoiceRoomPhase.reconnecting;
    final theme = FTheme.of(context);
    final mutedFg = theme.colors.mutedForeground;
    final micSending = inSession && room.isMicSending;

    final tiles = inSession && !busy && !reconnecting
        ? VoiceParticipantTileData.fromRoomParticipants(
            room.participants,
            joinHighlightIds: room.joinHighlightIds,
          )
        : VoiceParticipantTileData.fromSummary(
            summary.participants,
            joinHighlightIds: summary.joinHighlightIds,
          );

    final showExpandToggle = !busy && !reconnecting && tiles.isNotEmpty;

    final fallbackTitle = reconnecting
        ? l10n.voiceReconnecting
        : inSession
            ? l10n.voiceStripInRoom(room.participantCount)
            : summary.participantCount > 0
                ? l10n.voiceStripWatching(summary.participantCount)
                : l10n.voiceStripTitle;

    Widget centerChild;
    if (busy || reconnecting) {
      centerChild = Text(
        fallbackTitle,
        style: theme.typography.body.xs.copyWith(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else if (tiles.isEmpty) {
      centerChild = Text(
        fallbackTitle,
        style: theme.typography.body.xs.copyWith(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else if (expanded) {
      centerChild = Text(
        inSession
            ? l10n.voiceStripInRoom(room.participantCount)
            : l10n.voiceStripWatching(summary.participantCount),
        style: theme.typography.body.xs.copyWith(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      centerChild = VoiceParticipantAvatarRow(
        tiles: tiles,
        compact: true,
        onOverflowTap: onExpandFromOverflow,
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 28,
          child: Row(
            children: [
              Icon(
                inSession ? FLucideIcons.radio : FLucideIcons.audioLines,
                size: 14,
                color: inSession ? theme.colors.primary : mutedFg,
              ),
              const Gap(6),
              Expanded(child: centerChild),
              if (showExpandToggle)
                _IconAction(
                  icon: expanded ? FLucideIcons.chevronUp : FLucideIcons.chevronDown,
                  semanticsLabel: expanded
                      ? l10n.voiceStripCollapse
                      : l10n.voiceStripExpand,
                  onTap: onToggleExpand,
                ),
              if (inSession) ...[
                _IconAction(
                  icon: FLucideIcons.users,
                  semanticsLabel: l10n.voiceShowParticipants,
                  onTap: onShowParticipants,
                ),
                _MicAction(
                  muted: room.muted,
                  sending: micSending,
                  muteLabel: l10n.voiceMute,
                  unmuteLabel: l10n.voiceUnmute,
                  sendingLabel: l10n.voiceStripMicSending,
                  onTap: busy || reconnecting ? null : onMute,
                ),
                _IconAction(
                  icon: FLucideIcons.phoneOff,
                  semanticsLabel: l10n.voiceLeave,
                  color: theme.colors.destructive,
                  onTap: busy ? null : onLeave,
                ),
              ] else
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: busy
                      ? null
                      : () {
                          if (!isAuth) {
                            onLogin();
                            return;
                          }
                          onJoin();
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: busy
                        ? const FCircularProgress(size: .xs)
                        : Text(
                            l10n.voiceJoin,
                            style: theme.typography.body.xs2.copyWith(
                              fontWeight: FontWeight.w600,
                              color: theme.colors.primary,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
        if (expanded && tiles.isNotEmpty) ...[
          const Gap(4),
          VoiceParticipantAvatarRow(
            tiles: tiles,
            compact: false,
            expanded: true,
          ),
        ],
      ],
    );
  }
}

/// Tombol mic ukuran tetap; ring kirim digambar di dalam kotak 28×28.
class _MicAction extends StatelessWidget {
  const _MicAction({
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
    final Color color;
    if (disabled) {
      color = theme.colors.mutedForeground.withValues(alpha: 0.4);
    } else if (muted) {
      color = theme.colors.mutedForeground;
    } else if (live) {
      color = theme.colors.primary;
    } else {
      color = theme.colors.foreground;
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
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.icon,
    required this.semanticsLabel,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback? onTap;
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
            color: onTap == null
                ? theme.colors.mutedForeground.withValues(alpha: 0.4)
                : (color ?? theme.colors.foreground),
          ),
        ),
      ),
    );
  }
}
