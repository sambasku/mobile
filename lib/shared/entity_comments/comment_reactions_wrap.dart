import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_chat_reactions/flutter_chat_reactions.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/analytics_service.dart';
import '../../l10n/app_localizations.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/jinye/domain/jinye_models.dart';
import '../../features/jinye/domain/jinye_reaction_kinds.dart';
import '../../features/jinye/presentation/widgets/jinye_chat_reactions_theme.dart';
import '../../features/jinye/presentation/widgets/jinye_op_reactions.dart'
    show
        jinyeReactionEmojiBuilder,
        jinyeReactionOptimistic,
        jinyeReactionSummariesForUi;
import 'comment_reaction_api.dart';

/// Bar reaksi komentar compact (ukuran pantun: hit 34, emoji 18).
class CommentReactionsWrap extends HookConsumerWidget {
  const CommentReactionsWrap({
    super.key,
    required this.targetType,
    required this.commentId,
    this.initialSummary,
    this.enabled = true,
  });

  final String targetType;
  final String commentId;
  final JinyeReactionSummary? initialSummary;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final optimistic = useState<JinyeReactionSummary?>(null);
    final remote = useState<JinyeReactionSummary?>(initialSummary);

    useEffect(() {
      remote.value = initialSummary;
      return null;
    }, [initialSummary, commentId]);

    useEffect(() {
      if (initialSummary != null) return null;
      var cancelled = false;
      unawaited(() async {
        try {
          final summary = await ref.read(commentReactionApiProvider).getSummary(
                targetType: targetType,
                id: commentId,
              );
          if (!cancelled) remote.value = summary;
        } catch (_) {
          // Biarkan empty summary.
        }
      }());
      return () => cancelled = true;
    }, [targetType, commentId, initialSummary == null]);

    final resolved = optimistic.value ??
        remote.value ??
        const JinyeReactionSummary(countsByKind: {}, total: 0);

    const loveKind = 'love';
    final uiReactions = jinyeReactionSummariesForUi(resolved);
    final chipReactions = jinyeReactionSummariesForUi(
      resolved,
      omitKinds: {loveKind},
    );
    final loveCount = resolved.countsByKind[loveKind] ?? 0;
    final loveEmoji =
        JinyeReactionKinds.emojiFor(JinyeReactionKinds.ordered.first);

    Future<void> onEmoji(String emoji) async {
      if (!isAuth) {
        showFToast(
          context: context,
          title: Text(l10n.commentReactionLoginFirst),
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

      try {
        final api = ref.read(commentReactionApiProvider);
        final next = unreact
            ? await api.clearReaction(targetType: targetType, id: commentId)
            : await api.setReaction(
                targetType: targetType,
                id: commentId,
                kind: kind,
              );
        if (!unreact) {
          unawaited(
            AnalyticsService.instance.logCommentReact(
              targetType: targetType,
              kind: kind,
            ),
          );
        } else {
          unawaited(
            AnalyticsService.instance.logCommentUnreact(
              targetType: targetType,
            ),
          );
        }
        optimistic.value = next;
        remote.value = next;
      } catch (_) {
        optimistic.value = null;
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(l10n.commentReactionFailed),
            variant: FToastVariant.destructive,
          );
        }
      }
    }

    final fTheme = context.theme;
    final brightness = Theme.of(context).brightness;
    final chatTheme = chatReactionsThemeForFui(fTheme);

    final reactionBar = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ReactableMessage(
          quickReactions: JinyeReactionKinds.quickEmojis,
          reactions: uiReactions,
          alignment: ReactionAlignment.start,
          emojiBuilder: jinyeReactionEmojiBuilder,
          semanticLabel: l10n.commentReactionLoveSemantics,
          onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
          child: _CommentLoveButton(
            selected: resolved.myKind == loveKind,
            semanticsLabel: l10n.commentReactionLoveSemantics,
            loveCount: loveCount,
            onTap: () => unawaited(onEmoji(loveEmoji)),
          ),
        ),
        if (chipReactions.isNotEmpty) ...[
          const Gap(8),
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ReactionsSummaryView(
                reactions: chipReactions,
                layout: ReactionSummaryLayout.chips,
                style: chatTheme.chipStyle,
                emojiBuilder: jinyeReactionEmojiBuilder,
              ),
            ),
          ),
        ],
      ],
    );

    return chatReactionsThemeHost(
      fTheme: fTheme,
      brightness: brightness,
      onDark: false,
      child: Material(
        type: MaterialType.transparency,
        child: ChatReactionsScope(
          quickReactions: JinyeReactionKinds.quickEmojis,
          emojiBuilder: jinyeReactionEmojiBuilder,
          child: reactionBar,
        ),
      ),
    );
  }
}

class _CommentLoveButton extends StatelessWidget {
  const _CommentLoveButton({
    required this.selected,
    required this.semanticsLabel,
    required this.loveCount,
    required this.onTap,
  });

  final bool selected;
  final String semanticsLabel;
  final int loveCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final bg = selected
        ? theme.colors.primary.withValues(alpha: 0.14)
        : Colors.transparent;
    final outline = BorderSide(
      color: selected
          ? theme.colors.primary
          : theme.colors.border.withValues(alpha: 0.6),
    );
    final countColor =
        selected ? theme.colors.primary : theme.colors.mutedForeground;
    final loveEmoji =
        JinyeReactionKinds.emojiFor(JinyeReactionKinds.ordered.first);

    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: bg,
            shape: CircleBorder(side: outline),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 24,
                height: 24,
                child: Center(
                  child: jinyeReactionEmojiBuilder(context, loveEmoji, 15),
                ),
              ),
            ),
          ),
          if (loveCount > 0) ...[
            const Gap(4),
            Text(
              '$loveCount',
              style: theme.typography.body.xs.copyWith(
                color: countColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
