import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_chat_reactions/flutter_chat_reactions.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../jinye/domain/jinye_models.dart';
import '../../../jinye/domain/jinye_reaction_kinds.dart';
import '../../../jinye/presentation/widgets/jinye_chat_reactions_theme.dart';
import '../../../jinye/presentation/widgets/jinye_op_reactions.dart'
    show
        jinyeReactionEmojiBuilder,
        jinyeReactionOptimistic,
        jinyeReactionSummariesForUi;
import '../../data/chat_providers.dart';
import '../../domain/chat_models.dart';
import '../providers/chat_messages_provider.dart';

/// Chip + long-press bar reaksi pada bubble chat (#456).
class ChatMessageReactions extends HookConsumerWidget {
  const ChatMessageReactions({
    super.key,
    required this.message,
    this.alignEnd = false,
  });

  final ChatMessage message;
  final bool alignEnd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!message.isReactable) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final optimistic = useState<JinyeReactionSummary?>(null);
    final remote = useState<JinyeReactionSummary?>(message.reactionSummary);

    useEffect(() {
      remote.value = message.reactionSummary;
      return null;
    }, [message.reactionSummary, message.id]);

    final resolved = optimistic.value ??
        remote.value ??
        const JinyeReactionSummary(countsByKind: {}, total: 0);

    final uiReactions = jinyeReactionSummariesForUi(resolved);
    if (uiReactions.isEmpty && resolved.myKind == null) {
      return const SizedBox.shrink();
    }

    Future<void> applyEmoji(String emoji) async {
      if (!isAuth) {
        showFToast(
          context: context,
          title: Text(l10n.chatReactionLoginFirst),
        );
        context.push('/login');
        return;
      }
      final kind = JinyeReactionKinds.kindForEmoji(emoji);
      if (kind == null) return;

      final unreact = resolved.myKind == kind;
      optimistic.value = jinyeReactionOptimistic(
        resolved,
        nextKind: unreact ? null : kind,
      );
      if (!unreact) unawaited(HapticFeedback.lightImpact());

      final repo = ref.read(chatRepositoryProvider);
      final result = unreact
          ? await repo.clearReaction(messageId: message.id)
          : await repo.setReaction(messageId: message.id, kind: kind);

      if (!context.mounted) return;
      result.match(
        (failure) {
          optimistic.value = null;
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
          optimistic.value = next;
          remote.value = next;
          ref
              .read(chatMessagesProvider.notifier)
              .patchReactionSummary(message.id, next);
        },
      );
    }

    final fTheme = context.theme;
    final brightness = Theme.of(context).brightness;
    final chatTheme = chatReactionsThemeForFui(fTheme);

    return chatReactionsThemeHost(
      fTheme: fTheme,
      brightness: brightness,
      onDark: false,
      child: Material(
        type: MaterialType.transparency,
        child: Align(
          alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
          child: ReactionsSummaryView(
            reactions: uiReactions,
            layout: ReactionSummaryLayout.chips,
            style: chatTheme.chipStyle,
            emojiBuilder: jinyeReactionEmojiBuilder,
            onReactionTap: (emoji) => unawaited(applyEmoji(emoji)),
          ),
        ),
      ),
    );
  }
}

/// Bar emoji cepat (dipakai sheet aksi chat dan picker react komentar).
class _QuickEmojiBar extends StatelessWidget {
  const _QuickEmojiBar({required this.sheetContext, required this.onEmoji});

  final BuildContext sheetContext;
  final Future<void> Function(String emoji) onEmoji;

  @override
  Widget build(BuildContext context) {
    return chatReactionsThemeHost(
      fTheme: sheetContext.theme,
      brightness: Theme.of(sheetContext).brightness,
      onDark: false,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final emoji in JinyeReactionKinds.quickEmojis)
                InkWell(
                  onTap: () async {
                    Navigator.pop(sheetContext, 'reacted');
                    await onEmoji(emoji);
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: jinyeReactionEmojiBuilder(sheetContext, emoji, 28),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Long-press komentar: sheet berisi bar emoji saja (pola chat, #485).
Future<void> showReactionPickerSheet({
  required BuildContext context,
  required Future<void> Function(String emoji) onEmoji,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _QuickEmojiBar(sheetContext: sheetContext, onEmoji: onEmoji),
      ),
    ),
  );
}

/// Long-press: bar emoji di atas aksi bubble (reply/copy/…).
Future<String?> showChatBubbleActionsSheet({
  required BuildContext context,
  required AppLocalizations l10n,
  required bool showReactions,
  required Future<void> Function(String emoji) onEmoji,
  String? copyText,
  VoidCallback? onEdit,
  VoidCallback? onViewHistory,
  VoidCallback? onDelete,
  VoidCallback? onReport,
  VoidCallback? onBlockAuthor,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: MediaQuery.of(sheetContext).viewInsets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showReactions) ...[
                _QuickEmojiBar(sheetContext: sheetContext, onEmoji: onEmoji),
                const Gap(4),
              ],
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.chatLongPressReply),
                    onPress: () => Navigator.pop(sheetContext, 'reply'),
                  ),
                  if (copyText != null)
                    FTile(
                      title: Text(l10n.chatLongPressCopy),
                      onPress: () => Navigator.pop(sheetContext, 'copy'),
                    ),
                  if (onEdit != null)
                    FTile(
                      title: Text(l10n.chatLongPressEdit),
                      onPress: () => Navigator.pop(sheetContext, 'edit'),
                    ),
                  if (onViewHistory != null)
                    FTile(
                      title: Text(l10n.chatLongPressEditHistory),
                      onPress: () => Navigator.pop(sheetContext, 'history'),
                    ),
                  if (onDelete != null)
                    FTile(
                      title: Text(l10n.chatLongPressDelete),
                      onPress: () => Navigator.pop(sheetContext, 'delete'),
                    ),
                  if (onReport != null)
                    FTile(
                      title: Text(l10n.contentReportAction),
                      onPress: () => Navigator.pop(sheetContext, 'report'),
                    ),
                  if (onBlockAuthor != null)
                    FTile(
                      title: Text(l10n.userBlockAction),
                      onPress: () => Navigator.pop(sheetContext, 'block'),
                    ),
                  FTile(
                    title: Text(l10n.commonCancel),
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
}
