import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_chat_reactions/flutter_chat_reactions.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/interaction_motion.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../jinye/domain/jinye_models.dart';
import '../../../jinye/domain/jinye_reaction_kinds.dart';
import '../../../jinye/presentation/widgets/jinye_chat_reactions_theme.dart';
import '../../../jinye/presentation/widgets/jinye_op_reactions.dart'
    show
        jinyeLoveIcon,
        jinyeReactionEmojiBuilder,
        jinyeReactionOptimistic,
        jinyeReactionSummariesForUi;
import '../../data/bekesah_providers.dart';

/// Bar reaksi Bekesah (post atau komentar). Pola Jinye/pantun: love + long-press.
///
/// API tidak punya daftar reactor, jadi chip hanya menampilkan jumlah.
class BekesahReactionsBar extends HookConsumerWidget {
  const BekesahReactionsBar({
    super.key,
    required this.bekesahId,
    this.commentId,
    this.child = const SizedBox.shrink(),
    this.showHint = true,
  });

  final String bekesahId;
  final String? commentId;
  final Widget child;
  final bool showHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;
    final remote = useState<JinyeReactionSummary?>(null);
    final optimistic = useState<JinyeReactionSummary?>(null);

    useEffect(() {
      var cancelled = false;
      unawaited(() async {
        final result = await ref
            .read(bekesahRepositoryProvider)
            .reactions(bekesahId: bekesahId, commentId: commentId);
        if (cancelled) return;
        result.match((_) {}, (summary) {
          remote.value = summary;
          optimistic.value = null;
        });
      }());
      return () => cancelled = true;
    }, [bekesahId, commentId]);

    final resolved =
        optimistic.value ??
        remote.value ??
        const JinyeReactionSummary(countsByKind: {}, total: 0);
    const loveKind = 'love';
    final uiReactions = jinyeReactionSummariesForUi(resolved);
    final chipReactions = jinyeReactionSummariesForUi(
      resolved,
      omitKinds: {loveKind},
    );
    final loveCount = resolved.countsByKind[loveKind] ?? 0;
    final loveEmoji = JinyeReactionKinds.emojiFor(
      JinyeReactionKinds.ordered.first,
    );

    Future<void> onEmoji(String emoji) async {
      if (!isAuth) {
        showFToast(context: context, title: Text(l10n.bekesahReactionLogin));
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

      final repo = ref.read(bekesahRepositoryProvider);
      final result = unreact
          ? await repo.clearReaction(bekesahId: bekesahId, commentId: commentId)
          : await repo.setReaction(
              bekesahId: bekesahId,
              commentId: commentId,
              kind: kind,
            );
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
        (summary) {
          remote.value = summary;
          optimistic.value = null;
          if (!unreact) {
            unawaited(
              AnalyticsService.instance.logBekesahReact(
                bekesahId: bekesahId,
                kind: kind,
                target: commentId == null ? 'post' : 'comment',
              ),
            );
          }
        },
      );
    }

    final fTheme = context.theme;
    final chatTheme = chatReactionsThemeForFui(fTheme);
    final reactionBar = Row(
      children: [
        ReactableMessage(
          quickReactions: JinyeReactionKinds.quickEmojis,
          reactions: uiReactions,
          alignment: ReactionAlignment.start,
          emojiBuilder: jinyeReactionEmojiBuilder,
          semanticLabel: l10n.bekesahReactionLove,
          onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
          child: _LoveButton(
            key: ValueKey((bekesahId, commentId)),
            selected: remote.value == null && optimistic.value == null
                ? null
                : resolved.myKind == loveKind,
            semanticsLabel: l10n.bekesahReactionLove,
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

    final longPressChild = ReactableMessage(
      quickReactions: JinyeReactionKinds.quickEmojis,
      reactions: uiReactions,
      alignment: ReactionAlignment.start,
      emojiBuilder: jinyeReactionEmojiBuilder,
      semanticLabel: l10n.bekesahReactionHint,
      onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
      child: child,
    );

    return chatReactionsThemeHost(
      fTheme: fTheme,
      brightness: Theme.of(context).brightness,
      onDark: false,
      child: Material(
        type: MaterialType.transparency,
        child: ChatReactionsScope(
          quickReactions: JinyeReactionKinds.quickEmojis,
          emojiBuilder: jinyeReactionEmojiBuilder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              longPressChild,
              const Gap(8),
              reactionBar,
              if (showHint && resolved.total == 0) ...[
                const Gap(4),
                Text(
                  l10n.bekesahReactionHint,
                  style: fTheme.typography.body.xs.copyWith(
                    color: fTheme.colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LoveButton extends StatelessWidget {
  const _LoveButton({
    super.key,
    required this.selected,
    required this.semanticsLabel,
    required this.loveCount,
    required this.onTap,
  });

  final bool? selected;
  final String semanticsLabel;
  final int loveCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: FTappable(
        onPress: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectionPop(
                selected: selected,
                child: jinyeLoveIcon(
                  context,
                  selected: selected == true,
                  size: 18,
                ),
              ),
              AnimatedCount(
                gap: 4,
                label: loveCount > 0 ? '$loveCount' : '',
                style: theme.typography.body.xs.copyWith(
                  color: selected == true
                      ? theme.colors.primary
                      : theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
