import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_chat_reactions/flutter_chat_reactions.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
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
import '../../data/pantun_api.dart';
import '../../domain/pantun_models.dart';

/// Bar reaksi pantun/balasan (pola Jinye detail: love + long-press).
class PantunReactionsWrap extends HookConsumerWidget {
  const PantunReactionsWrap({
    super.key,
    required this.pantun,
    this.child = const SizedBox.shrink(),
    this.onSummaryChanged,
    this.enabled = true,
  });

  final Pantun pantun;
  final Widget child;
  final ValueChanged<JinyeReactionSummary>? onSummaryChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return child;

    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final optimistic = useState<JinyeReactionSummary?>(null);
    final resolved = optimistic.value ??
        pantun.reactionSummary ??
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

    void playBurst(String emoji) {
      unawaited(HapticFeedback.lightImpact());
      if (MediaQuery.disableAnimationsOf(context)) return;
      final overlay = Overlay.maybeOf(context, rootOverlay: true);
      if (overlay == null) return;
      Offset? globalCenter;
      final box = context.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        globalCenter = box.localToGlobal(box.size.center(Offset.zero));
      }
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (ctx) {
          final screen = MediaQuery.sizeOf(ctx);
          final center =
              globalCenter ?? Offset(screen.width / 2, screen.height * 0.42);
          const boxW = 120.0;
          const boxH = 160.0;
          return IgnorePointer(
            child: Stack(
              children: [
                Positioned(
                  left: (center.dx - boxW / 2).clamp(0.0, screen.width - boxW),
                  top: (center.dy - boxH * 0.55)
                      .clamp(0.0, screen.height - boxH),
                  width: boxW,
                  height: boxH,
                  child: _PantunReactionBurst(
                    emoji: emoji,
                    onDone: () {
                      if (entry.mounted) entry.remove();
                    },
                  ),
                ),
              ],
            ),
          );
        },
      );
      overlay.insert(entry);
    }

    Future<void> onEmoji(String emoji) async {
      if (!isAuth) {
        showFToast(
          context: context,
          title: Text(l10n.pantunReactionLoginFirst),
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
      if (!unreact) playBurst(emoji);

      try {
        final api = ref.read(pantunApiProvider);
        final next = unreact
            ? await api.clearReaction(
                id: pantun.id,
                parentPantunId: pantun.parentId,
              )
            : await api.setReaction(
                id: pantun.id,
                kind: kind,
                parentPantunId: pantun.parentId,
              );
        if (!unreact) {
          unawaited(
            AnalyticsService.instance.logPantunReact(
              pantunId: pantun.id,
              kind: kind,
            ),
          );
        }
        optimistic.value = next;
        onSummaryChanged?.call(next);
      } catch (_) {
        optimistic.value = null;
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(l10n.pantunReactionFailed),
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
          semanticLabel: l10n.pantunReactionLoveSemantics,
          onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
          child: _PantunLoveButton(
            selected: resolved.myKind == loveKind,
            semanticsLabel: l10n.pantunReactionLoveSemantics,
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
      semanticLabel: l10n.pantunReactionLongPressHint,
      onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
      child: child,
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (child is! SizedBox) ...[
          longPressChild,
          const Gap(8),
        ],
        reactionBar,
        if (resolved.total == 0) ...[
          const Gap(4),
          Text(
            l10n.pantunReactionRowHint,
            style: fTheme.typography.body.xs.copyWith(
              color: fTheme.colors.mutedForeground,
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
          child: body,
        ),
      ),
    );
  }
}

class _PantunLoveButton extends StatelessWidget {
  const _PantunLoveButton({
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
                  child: jinyeLoveIcon(context, selected: selected, size: 15),
                ),
              ),
            ),
          ),
          AnimatedCount(
            gap: 4,
            label: loveCount > 0 ? '$loveCount' : '',
            style: theme.typography.body.xs.copyWith(
              color: countColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PantunReactionBurst extends StatefulWidget {
  const _PantunReactionBurst({
    required this.emoji,
    required this.onDone,
  });

  final String emoji;
  final VoidCallback onDone;

  @override
  State<_PantunReactionBurst> createState() => _PantunReactionBurstState();
}

class _PantunReactionBurstState extends State<_PantunReactionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.35, end: 1.4)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 42,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.05), weight: 22),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 0.9), weight: 36),
    ]).animate(_controller);
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 18),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 48),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 34),
    ]).animate(_controller);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: const Offset(0, -0.65),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    unawaited(
      _controller.forward().whenComplete(() {
        if (mounted) widget.onDone();
      }),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(
          scale: _scale,
          child: Center(
            child: jinyeReactionEmojiBuilder(context, widget.emoji, 56),
          ),
        ),
      ),
    );
  }
}
