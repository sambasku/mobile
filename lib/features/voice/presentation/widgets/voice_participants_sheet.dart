import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/report/content_report_api.dart';
import '../../../../shared/report/content_report_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../review/domain/review_access.dart';
import '../providers/voice_room_provider.dart';
import 'voice_participant_avatar.dart';

Future<void> showVoiceParticipantsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _VoiceParticipantsSheet(),
  );
}

class _VoiceParticipantsSheet extends ConsumerWidget {
  const _VoiceParticipantsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final room = ref.watch(voiceRoomProvider);
    final theme = FTheme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final auth = ref.watch(authStatusProvider).value;
    final canModerate = isVerifierRole(auth?.role);

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l10n.voiceParticipantsTitle(room.participantCount),
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (room.participants.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
              child: Text(
                l10n.voiceParticipantsEmpty,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.42,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                itemCount: room.participants.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  final p = room.participants[index];
                  final showActions =
                      !p.isLocal &&
                      p.identity.isNotEmpty &&
                      (canModerate || (auth?.isAuth ?? false));
                  return _ParticipantRow(
                    participant: p,
                    highlightJoin: room.joinHighlightIds.contains(p.identity),
                    l10n: l10n,
                    onTap: showActions
                        ? () => _openParticipantActions(
                            context,
                            ref,
                            participant: p,
                            canModerate: canModerate,
                          )
                        : null,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> _openParticipantActions(
  BuildContext context,
  WidgetRef ref, {
  required VoiceRoomParticipant participant,
  required bool canModerate,
}) async {
  final l10n = AppLocalizations.of(context);
  final action = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final sheetL10n = AppLocalizations.of(sheetContext);
      return SafeArea(
        top: false,
        child: Padding(
          padding: MediaQuery.of(sheetContext).viewInsets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                label: Text(sheetL10n.voiceParticipantActionsTitle),
                children: [
                  FTile(title: Text(participant.name)),
                  if (canModerate) ...[
                    FTile(
                      prefix: const Icon(FLucideIcons.micOff, size: 18),
                      title: Text(sheetL10n.voiceModMuteAction),
                      onPress: () => Navigator.pop(sheetContext, 'mute'),
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.userRoundX, size: 18),
                      title: Text(sheetL10n.voiceModKickAction),
                      onPress: () => Navigator.pop(sheetContext, 'kick'),
                    ),
                  ],
                  FTile(
                    prefix: const Icon(FLucideIcons.flag, size: 18),
                    title: Text(sheetL10n.contentReportAction),
                    onPress: () => Navigator.pop(sheetContext, 'report'),
                  ),
                  FTile(
                    title: Text(sheetL10n.commonCancel),
                    onPress: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (!context.mounted || action == null) return;

  if (action == 'report') {
    await reportContentFromUi(
      context,
      ref,
      targetType: ContentReportTargetType.voiceParticipant,
      targetId: participant.identity,
    );
    return;
  }

  if (action == 'mute') {
    await _runModerate(
      context,
      ref,
      identity: participant.identity,
      kick: false,
      successLabel: l10n.voiceModMuteSent,
    );
    return;
  }

  if (action == 'kick') {
    final confirmed = await _confirmKick(context, name: participant.name);
    if (!confirmed || !context.mounted) return;
    await _runModerate(
      context,
      ref,
      identity: participant.identity,
      kick: true,
      successLabel: l10n.voiceModKickSent,
    );
  }
}

Future<bool> _confirmKick(BuildContext context, {required String name}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = sheetContext.theme;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.voiceModKickConfirmTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                Text(
                  l10n.voiceModKickConfirmBody(name),
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(16),
                FButton(
                  variant: FButtonVariant.destructive,
                  onPress: () => Navigator.of(sheetContext).pop(true),
                  child: Text(l10n.voiceModKickConfirm),
                ),
                const Gap(8),
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: () => Navigator.of(sheetContext).pop(false),
                  child: Text(l10n.commonCancel),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return ok ?? false;
}

Future<void> _runModerate(
  BuildContext context,
  WidgetRef ref, {
  required String identity,
  required bool kick,
  required String successLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  showFToast(context: context, title: Text(l10n.voiceModBusy));
  final repo = ref.read(voiceRepositoryProvider);
  final result = kick
      ? await repo.moderateKick(identity)
      : await repo.moderateMute(identity);
  if (!context.mounted) return;
  result.match(
    (failure) {
      showFToast(
        context: context,
        title: Text(failure.message),
        variant: FToastVariant.destructive,
      );
    },
    (_) {
      showFToast(
        context: context,
        title: Text(successLabel),
        variant: FToastVariant.primary,
      );
    },
  );
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({
    required this.participant,
    required this.highlightJoin,
    required this.l10n,
    this.onTap,
  });

  final VoiceRoomParticipant participant;
  final bool highlightJoin;
  final AppLocalizations l10n;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = FTheme.of(context);
    final p = participant;
    final ringMode = p.speaking
        ? VoiceParticipantRingMode.speaking
        : highlightJoin
        ? VoiceParticipantRingMode.joinFlash
        : VoiceParticipantRingMode.none;

    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: Row(
        children: [
          VoiceParticipantAvatar(
            name: p.name,
            imageUrl: p.avatarUrl,
            username: p.username,
            size: VoiceParticipantAvatarMetrics.sheetAvatarSize,
            muted: p.muted,
            ringMode: ringMode,
          ),
          const Gap(8),
          Expanded(
            child: Text(
              p.isLocal ? l10n.voiceParticipantYou(p.name) : p.name,
              style: theme.typography.body.sm.copyWith(
                fontWeight: p.speaking ? FontWeight.w600 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onTap != null) ...[
            const Gap(4),
            Icon(
              FLucideIcons.ellipsisVertical,
              size: 14,
              color: theme.colors.mutedForeground,
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: row,
      ),
    );
  }
}
