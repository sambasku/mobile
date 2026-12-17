import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_chat_reactions/flutter_chat_reactions.dart';
import 'package:forui/forui.dart';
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
import '../../features/chat/presentation/widgets/chat_message_reactions.dart'
    show showReactionPickerSheet;
import 'comment_reaction_api.dart';

/// React komentar pola chat (#485): tanpa tombol love permanen. Chip ringkasan
/// hanya tampil bila sudah ada react; picker emoji lewat long-press komentar.
class CommentReactionsHost extends HookConsumerWidget {
  const CommentReactionsHost({
    super.key,
    required this.targetType,
    required this.commentId,
    required this.builder,
    this.initialSummary,
    this.enabled = true,
  });

  /// [footer] null bila belum ada react; [onLongPress] membuka picker emoji.
  final Widget Function(
    BuildContext context,
    Widget? footer,
    VoidCallback? onLongPress,
  )
  builder;

  final String targetType;
  final String commentId;
  final JinyeReactionSummary? initialSummary;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return builder(context, null, null);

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
          final summary = await ref
              .read(commentReactionApiProvider)
              .getSummary(targetType: targetType, id: commentId);
          if (!cancelled) remote.value = summary;
        } catch (_) {
          // Biarkan empty summary.
        }
      }());
      return () => cancelled = true;
    }, [targetType, commentId, initialSummary == null]);

    final resolved =
        optimistic.value ??
        remote.value ??
        const JinyeReactionSummary(countsByKind: {}, total: 0);

    final chipReactions = jinyeReactionSummariesForUi(resolved);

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
            AnalyticsService.instance.logCommentUnreact(targetType: targetType),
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
    final chatTheme = chatReactionsThemeForFui(fTheme);

    final footer = chipReactions.isEmpty
        ? null
        : chatReactionsThemeHost(
            fTheme: fTheme,
            brightness: Theme.of(context).brightness,
            onDark: false,
            child: Material(
              type: MaterialType.transparency,
              child: ReactionsSummaryView(
                reactions: chipReactions,
                layout: ReactionSummaryLayout.chips,
                style: chatTheme.chipStyle,
                emojiBuilder: jinyeReactionEmojiBuilder,
                onReactionTap: (emoji) => unawaited(onEmoji(emoji)),
              ),
            ),
          );

    return builder(
      context,
      footer,
      () => unawaited(
        showReactionPickerSheet(context: context, onEmoji: onEmoji),
      ),
    );
  }
}
