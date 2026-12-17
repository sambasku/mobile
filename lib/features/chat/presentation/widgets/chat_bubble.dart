import 'dart:async';

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/public_account_name.dart';
import '../../../../shared/widgets/thread_audio_player.dart';
import '../../../../shared/widgets/thread_message.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../jinye/domain/jinye_models.dart';
import '../../../jinye/domain/jinye_reaction_kinds.dart';
import '../../../jinye/presentation/widgets/jinye_op_reactions.dart'
    show jinyeReactionOptimistic;
import '../../../user_profile/user_profile_router.dart';
import '../../data/chat_providers.dart';
import '../../domain/chat_models.dart';
import '../providers/chat_messages_provider.dart';
import 'chat_message_reactions.dart';
import 'chat_sticker_view.dart';
import 'chat_swipe_reply.dart';

/// Diameter avatar kiri bubble lawan (run pertama / spacer cluster).
const double _kChatBubbleAvatarSize = 22;

class ChatBubble extends ConsumerWidget {
  const ChatBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.onReply,
    this.onDelete,
    this.onReport,
    this.onBlockAuthor,
    this.onJumpToReply,
    this.highlighted = false,
    this.replyingTo = false,
    this.showName = true,
    this.showTime = true,
    this.clustered = false,
    this.editing = false,
    this.onEdit,
    this.onViewHistory,
  });

  final ChatMessage message;
  final bool mine;
  final VoidCallback onReply;
  final VoidCallback? onDelete;
  final VoidCallback? onReport;
  final VoidCallback? onBlockAuthor;
  final VoidCallback? onJumpToReply;

  /// Bingkai singkat setelah loncat dari quote reply.
  final bool highlighted;

  /// Pesan ini sedang jadi target balas (swipe / long-press reply).
  final bool replyingTo;

  /// Nama pengirim: hanya di pesan pertama grup beruntun.
  final bool showName;

  /// Jam: hanya di pesan terakhir grup (orang sama + menit sama).
  final bool showTime;

  /// Pesan tengah grup: padding vertikal lebih rapat.
  final bool clustered;

  /// Pesan ini sedang disunting di composer (bingkai sama dengan balas).
  final bool editing;

  /// Aksi "Sunting" (hanya pesan teks milik sendiri).
  final VoidCallback? onEdit;

  /// Aksi "Riwayat suntingan" (hanya pesan yang pernah disunting).
  final VoidCallback? onViewHistory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final created = DateTime.tryParse(message.createdAt);
    final timeLabel = created == null ? '' : formatClockLocal(created);
    final name = displayPublicAccountLabel(
      displayName: message.displayName,
      username: message.username,
    );
    final handle = message.username?.trim();
    final showHandle =
        isLinkablePublicUsername(handle) &&
        name.toLowerCase() != handle!.toLowerCase();

    final align = mine ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = mine
        ? theme.colors.primary.withValues(alpha: 0.12)
        : theme.colors.secondary.withValues(alpha: 0.65);
    final showEdited = message.isEdited && !message.isDeleted;
    final showMeta =
        message.pending || (showTime && timeLabel.isNotEmpty) || showEdited;
    final frameBubble = highlighted || replyingTo || editing;
    // Player & stiker tanpa reply tampil bare tanpa kotak bubble luar.
    final bareVoice =
        !message.isDeleted &&
        message.kind == ChatMessageKind.voiceNote &&
        (message.audioUrl?.trim().isNotEmpty ?? false);
    final bareSticker =
        !message.isDeleted &&
        message.kind == ChatMessageKind.sticker &&
        message.replyToId == null;
    // Stiker balasan: Align full-width supaya gambar di awal bubble, bukan
    // terdorong ke ujung oleh CrossAxisAlignment.end + widthFactor: 1.
    final stickerReply =
        !message.isDeleted &&
        message.kind == ChatMessageKind.sticker &&
        message.replyToId != null;
    final bareContainer = bareVoice || bareSticker;
    final bubbleBody = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message.replyToId != null) ...[
          // widthFactor null = lebar penuh bubble supaya alignment jalan.
          // Factor 1 = selebar anak → alignment diabaikan, Column.end dorong
          // ke kanan (ujung dalam bubble lawan).
          Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            widthFactor: null,
            child: _ReplyQuote(
              username: message.replyUsername,
              snippet: message.replySnippet,
              onTap: onJumpToReply,
            ),
          ),
          const Gap(4),
        ],
        Align(
          alignment: Alignment.centerLeft,
          widthFactor: stickerReply ? null : 1,
          child: _BubbleBody(message: message),
        ),
        if (showMeta) ...[
          const Gap(2),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 160),
            child: message.pending
                ? Row(
                    key: const ValueKey('pending'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.chatSending,
                        style: theme.typography.body.xs3.copyWith(
                          color: theme.colors.mutedForeground,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const Gap(4),
                      const FCircularProgress(size: .xs),
                    ],
                  )
                : Row(
                    key: ValueKey('sent-$showEdited-$timeLabel'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showEdited) ...[
                        Text(
                          l10n.chatEdited,
                          style: theme.typography.body.xs3.copyWith(
                            color: theme.colors.mutedForeground,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        if (showTime && timeLabel.isNotEmpty) const Gap(4),
                      ],
                      if (showTime && timeLabel.isNotEmpty)
                        Text(
                          timeLabel,
                          style: theme.typography.body.xs3.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ],
    );

    final swipeReply =
        !message.pending &&
        !message.isDeleted &&
        message.kind != ChatMessageKind.system;

    final bubbleColumn = Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!mine && showName && name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PublicAccountName(
                  label: name,
                  isVerifier: message.isVerifier,
                  isSponsor: message.isSponsor,
                  sponsorTier: message.sponsorTier,
                  displayedRoleBadge: message.displayedRoleBadge,
                  badgeSize: 11,
                  style: theme.typography.body.xs3.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.mutedForeground,
                  ),
                  onTap: isLinkablePublicUsername(message.username)
                      ? () => UserProfileRouter.open(context, message.username!)
                      : null,
                ),
                if (showHandle)
                  Text(
                    '@$handle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs3.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
        _BubbleShell(
          frameBubble: frameBubble,
          replyingTo: replyingTo,
          bareContainer: bareContainer,
          bubbleColor: bubbleColor,
          primaryColor: theme.colors.primary,
          child: bubbleBody,
        ),
        // Chip strip butuh ProviderScope (auth). Jangan mount saat kosong —
        // long-press sheet tetap pakai showChatBubbleActionsSheet.
        if (_hasVisibleReactionChips(message)) ...[
          const Gap(4),
          ChatMessageReactions(message: message, alignEnd: mine),
        ],
      ],
    );

    final paddedBody = Padding(
      padding: EdgeInsets.fromLTRB(
        2,
        // clustered = run beruntun: rapat tapi masih ada napas
        clustered ? 2 : 5,
        2,
        clustered ? 2 : 4,
      ),
      child: mine
          ? bubbleColumn
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showName)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: _ChatBubbleAvatar(
                      name: name,
                      avatarUrl: message.avatarUrl,
                      username: message.username,
                      displayName: message.displayName,
                      userId: message.userId,
                    ),
                  )
                else
                  const SizedBox(
                    width: _kChatBubbleAvatarSize,
                    height: _kChatBubbleAvatarSize,
                  ),
                const Gap(6),
                Flexible(child: bubbleColumn),
              ],
            ),
    );

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: ChatSwipeReply(
          enabled: swipeReply,
          onReply: onReply,
          child: GestureDetector(
            onLongPress: () => unawaited(_showActions(context, ref)),
            child: paddedBody,
          ),
        ),
      ),
    );
  }

  /// Ada chip yang harus digambar (bukan strip kosong / SizedBox.shrink).
  static bool _hasVisibleReactionChips(ChatMessage message) {
    if (!message.isReactable) return false;
    final summary = message.reactionSummary;
    if (summary == null) return false;
    return summary.total > 0 || summary.myKind != null;
  }

  String? _textToCopy(AppLocalizations l10n) {
    if (message.pending || message.isDeleted) return null;
    return switch (message.kind) {
      ChatMessageKind.text || ChatMessageKind.system => () {
        final t = (message.body ?? '').trim();
        return t.isEmpty ? null : t;
      }(),
      ChatMessageKind.sticker => l10n.chatReplySnippetSticker,
      ChatMessageKind.voiceNote => l10n.chatReplySnippetVoice,
    };
  }

  Future<void> _applyReaction(
    BuildContext context,
    WidgetRef ref,
    String emoji,
  ) async {
    if (!message.isReactable) return;
    final l10n = AppLocalizations.of(context);
    final isAuth = ref.read(authStatusProvider).value?.isAuth ?? false;
    if (!isAuth) {
      showFToast(context: context, title: Text(l10n.chatReactionLoginFirst));
      context.push('/login');
      return;
    }
    final kind = JinyeReactionKinds.kindForEmoji(emoji);
    if (kind == null) return;
    final current =
        message.reactionSummary ??
        const JinyeReactionSummary(countsByKind: {}, total: 0);
    final unreact = current.myKind == kind;
    final notifier = ref.read(chatMessagesProvider.notifier);
    notifier.patchReactionSummary(
      message.id,
      jinyeReactionOptimistic(current, nextKind: unreact ? null : kind),
    );
    final repo = ref.read(chatRepositoryProvider);
    final result = unreact
        ? await repo.clearReaction(messageId: message.id)
        : await repo.setReaction(messageId: message.id, kind: kind);
    if (!context.mounted) return;
    result.match(
      (failure) {
        notifier.patchReactionSummary(message.id, current);
        showFToast(
          context: context,
          title: Text(failure.message),
          variant: FToastVariant.destructive,
        );
      },
      (next) {
        if (!unreact) {
          unawaited(
            AnalyticsService.instance.logChatReact(
              messageId: message.id,
              kind: kind,
            ),
          );
        } else {
          unawaited(AnalyticsService.instance.logChatUnreact());
        }
        notifier.patchReactionSummary(message.id, next);
      },
    );
  }

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    if (message.pending || message.isDeleted) return;
    AppHaptics.medium();
    final l10n = AppLocalizations.of(context);
    final copyText = _textToCopy(l10n);
    final action = await showChatBubbleActionsSheet(
      context: context,
      l10n: l10n,
      showReactions: message.isReactable,
      onEmoji: (emoji) => _applyReaction(context, ref, emoji),
      copyText: copyText,
      onEdit: onEdit,
      onViewHistory: onViewHistory,
      onDelete: onDelete,
      onReport: onReport,
      onBlockAuthor: onBlockAuthor,
    );
    if (!context.mounted) return;
    if (action == 'reply') onReply();
    if (action == 'edit') onEdit?.call();
    if (action == 'history') onViewHistory?.call();
    if (action == 'copy' && copyText != null) {
      await Clipboard.setData(ClipboardData(text: copyText));
      AppHaptics.selection();
      if (!context.mounted) return;
      showFToast(context: context, title: Text(l10n.chatMessageCopied));
    }
    if (action == 'delete') onDelete?.call();
    if (action == 'report') onReport?.call();
    if (action == 'block') onBlockAuthor?.call();
  }
}

/// Sudut + border satu layer; hindari [ClipRRect] yang memotong stroke border.
class _BubbleShell extends StatelessWidget {
  const _BubbleShell({
    required this.frameBubble,
    required this.replyingTo,
    required this.bareContainer,
    required this.bubbleColor,
    required this.primaryColor,
    required this.child,
  });

  final bool frameBubble;
  final bool replyingTo;
  final bool bareContainer;
  final Color bubbleColor;
  final Color primaryColor;
  final Widget child;

  static const _radius = BorderRadius.all(Radius.circular(8));

  @override
  Widget build(BuildContext context) {
    final border = frameBubble
        ? Border.all(color: primaryColor, width: 1)
        : null;

    if (bareContainer && !frameBubble) {
      return child;
    }

    if (bareContainer) {
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: _radius,
          border: border,
          color: replyingTo ? primaryColor.withValues(alpha: 0.08) : null,
        ),
        child: child,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        color: bubbleColor,
        border: border,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 3, 7, 3),
        child: child,
      ),
    );
  }
}

class _ReplyQuote extends StatelessWidget {
  const _ReplyQuote({this.username, this.snippet, this.onTap});

  final String? username;
  final String? snippet;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final handle = (username ?? '-').trim();
    final text = (snippet ?? '').trim().isEmpty
        ? l10n.chatTombstone
        : snippet!.trim();
    return Semantics(
      button: onTap != null,
      hint: onTap == null ? null : l10n.chatReplyJumpSemantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colors.primary.withValues(alpha: 0.14),
              border: Border(
                left: BorderSide(color: theme.colors.primary, width: 3),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
              // Batas lebar agar wrap tidak melebarkan bubble ke max layar.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * 0.72,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '@$handle',
                      style: theme.typography.body.xs2.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      text,
                      style: theme.typography.body.xs2.copyWith(
                        color: theme.colors.foreground,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);

    if (message.isDeleted) {
      return Text(
        l10n.chatTombstone,
        style: theme.typography.body.xs2.copyWith(
          fontStyle: FontStyle.italic,
          color: theme.colors.mutedForeground,
        ),
      );
    }

    switch (message.kind) {
      case ChatMessageKind.sticker:
        return ChatStickerView(
          stickerId: message.stickerId ?? '',
          size: 110,
          tappable: !message.pending && !message.isDeleted,
        );
      case ChatMessageKind.voiceNote:
        final url = message.audioUrl?.trim() ?? '';
        if (url.isEmpty) {
          return Text(
            l10n.chatSending,
            style: theme.typography.body.xs2.copyWith(
              color: theme.colors.mutedForeground,
              fontStyle: FontStyle.italic,
            ),
          );
        }
        // Compact = visual sama AudioPlayerTile pelafalan lemma (bukan tint bubble).
        return ThreadAudioPlayer(
          url: url,
          audioId: 'chat-${message.id}',
          durationMs: message.durationMs,
          compact: true,
        );
      case ChatMessageKind.system:
        // System line punya widget sendiri; fallback kalau ketiban bubble.
        return Text(
          message.body ?? '',
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        );
      case ChatMessageKind.text:
        return MentionBodyText(
          body: message.body ?? '',
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.foreground,
            height: 1.25,
          ),
          onMentionTap: (username) => UserProfileRouter.open(context, username),
        );
    }
  }
}

class _ChatBubbleAvatar extends StatelessWidget {
  const _ChatBubbleAvatar({
    required this.name,
    this.avatarUrl,
    this.username,
    this.displayName,
    this.userId,
  });

  final String name;
  final String? avatarUrl;
  final String? username;
  final String? displayName;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final avatar = UserAvatar(
      name: name.isEmpty ? null : name,
      imageUrl: avatarUrl,
      size: _kChatBubbleAvatarSize,
      userId: userId,
      username: username,
    );
    if (!isLinkablePublicUsername(username)) return avatar;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          UserProfileRouter.open(context, username!, displayName: displayName),
      child: avatar,
    );
  }
}
