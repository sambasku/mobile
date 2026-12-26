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
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/public_account_name.dart'
    show displayPublicAccountLabel;
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';
import '../../domain/jinye_reaction_kinds.dart';
import 'jinye_chat_reactions_theme.dart';

/// Ringkasan untuk overlay long-press. [omitKinds] dipakai bar chip (default
/// sembunyikan love karena sudah ada tombol ❤️).
List<ReactionSummary> jinyeReactionSummariesForUi(
  JinyeReactionSummary summary, {
  Set<String> omitKinds = const {},
}) {
  final out = <ReactionSummary>[];
  for (final kind in JinyeReactionKinds.ordered) {
    if (omitKinds.contains(kind)) continue;
    final count = summary.countsByKind[kind] ?? 0;
    if (count <= 0) continue;
    out.add(
      ReactionSummary(
        emoji: JinyeReactionKinds.emojiFor(kind),
        count: count,
        reactedByMe: summary.myKind == kind,
      ),
    );
  }
  return out;
}

JinyeReactionSummary jinyeReactionOptimistic(
  JinyeReactionSummary current, {
  required String? nextKind,
}) {
  final counts = Map<String, int>.from(current.countsByKind);
  final old = current.myKind;
  if (old != null) {
    final c = (counts[old] ?? 1) - 1;
    if (c <= 0) {
      counts.remove(old);
    } else {
      counts[old] = c;
    }
  }
  if (nextKind != null) {
    counts[nextKind] = (counts[nextKind] ?? 0) + 1;
  }
  final total = counts.values.fold<int>(0, (a, b) => a + b);
  return JinyeReactionSummary(
    countsByKind: counts,
    total: total,
    myKind: nextKind,
  );
}

/// Di mana widget reaksi dipasang.
enum JinyeOpReactionsPlacement {
  /// Detail: long-press isi + bar bawah.
  detail,
  /// Circle viewer: long-press area foto/teks saja.
  circleStage,
  /// Circle viewer: love compact di footer (on dark); chip non-love di detail saja.
  circleBar,
}

/// Long-press reaksi OP + ringkasan tap buka sheet reactor.
class JinyeOpReactionsWrap extends HookConsumerWidget {
  const JinyeOpReactionsWrap({
    super.key,
    required this.jinyeId,
    required this.isAuth,
    this.child = const SizedBox.shrink(),
    this.initialSummary,
    this.placement = JinyeOpReactionsPlacement.detail,
    this.enabled = true,
  });

  final String jinyeId;
  final bool isAuth;
  final Widget child;
  final JinyeReactionSummary? initialSummary;
  final JinyeOpReactionsPlacement placement;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return child;

    final l10n = AppLocalizations.of(context);
    final onDark = placement == JinyeOpReactionsPlacement.circleBar ||
        placement == JinyeOpReactionsPlacement.circleStage;
    final async = ref.watch(jinyeReactionSummaryProvider(jinyeId));
    final optimistic = useState<JinyeReactionSummary?>(null);

    final resolved = optimistic.value ??
        async.maybeWhen(
          data: (s) => s,
          orElse: () => initialSummary,
        );

    const loveKind = 'love';
    final uiReactions = resolved == null
        ? const <ReactionSummary>[]
        : jinyeReactionSummariesForUi(resolved);
    final chipReactions = resolved == null
        ? const <ReactionSummary>[]
        : jinyeReactionSummariesForUi(resolved, omitKinds: {loveKind});
    final loveCount = resolved?.countsByKind[loveKind] ?? 0;

    /// Overlay root: tidak ikut Clip/PageView (burst penuh, tidak terpotong).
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
          final center = globalCenter ??
              Offset(screen.width / 2, screen.height * 0.42);
          // Kotak longgar agar scale+slide naik tidak ke-clip Overlay.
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
                  child: _JinyeReactionBurst(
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
          title: Text(l10n.jinyeReactionLoginFirst),
        );
        context.push('/login');
        return;
      }
      final kind = JinyeReactionKinds.kindForEmoji(emoji);
      if (kind == null) return;
      final current = resolved;
      if (current == null) return;

      final unreact = current.myKind == kind;
      optimistic.value = jinyeReactionOptimistic(
        current,
        nextKind: unreact ? null : kind,
      );
      if (!unreact) playBurst(emoji);

      try {
        final repo = ref.read(jinyeRepositoryProvider);
        final next = unreact
            ? await repo.clearReaction(jinyeId)
            : await repo.setReaction(id: jinyeId, kind: kind);
        if (!unreact) {
          unawaited(
            AnalyticsService.instance.logJinyeReact(
              jinyeId: jinyeId,
              kind: kind,
            ),
          );
        }
        optimistic.value = next;
        ref.invalidate(jinyeReactionSummaryProvider(jinyeId));
        ref.invalidate(jinyeDetailProvider(jinyeId));
      } catch (_) {
        optimistic.value = null;
        if (context.mounted) {
          showFToast(
            context: context,
            title: Text(l10n.jinyeReactionFailed),
            variant: FToastVariant.destructive,
          );
        }
        ref.invalidate(jinyeReactionSummaryProvider(jinyeId));
      }
    }

    void openReactors() {
      if (!isAuth) {
        showFToast(
          context: context,
          title: Text(l10n.jinyeReactionLoginFirst),
        );
        context.push('/login');
        return;
      }
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (_) => _JinyeReactorsSheet(jinyeId: jinyeId),
      );
    }

    final fTheme = context.theme;
    final brightness = Theme.of(context).brightness;
    final loveEmoji = JinyeReactionKinds.emojiFor(JinyeReactionKinds.ordered.first);
    final chatTheme = onDark
        ? chatReactionsThemeForOnDark()
        : chatReactionsThemeForFui(fTheme);

    Widget reactionBar() {
      final isCircleBar = placement == JinyeOpReactionsPlacement.circleBar;
      return Row(
        mainAxisSize: isCircleBar ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ReactableMessage(
            quickReactions: JinyeReactionKinds.quickEmojis,
            reactions: uiReactions,
            alignment: ReactionAlignment.start,
            emojiBuilder: jinyeReactionEmojiBuilder,
            semanticLabel: l10n.jinyeReactionLoveSemantics,
            onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
            child: _JinyeLoveReactionButton(
              selected: resolved?.myKind == loveKind,
              semanticsLabel: l10n.jinyeReactionLoveSemantics,
              loveCount: loveCount,
              onDark: onDark,
              compact: isCircleBar,
              onTap: () => unawaited(onEmoji(loveEmoji)),
              onLoveCountTap: loveCount > 0 ? () => openReactors() : null,
            ),
          ),
          if (!isCircleBar && chipReactions.isNotEmpty) ...[
            const Gap(8),
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ReactionsSummaryView(
                  reactions: chipReactions,
                  layout: ReactionSummaryLayout.chips,
                  style: chatTheme.chipStyle,
                  emojiBuilder: jinyeReactionEmojiBuilder,
                  onTap: openReactors,
                ),
              ),
            ),
          ],
        ],
      );
    }

    final longPressChild = ReactableMessage(
      quickReactions: JinyeReactionKinds.quickEmojis,
      reactions: uiReactions,
      alignment: ReactionAlignment.start,
      emojiBuilder: jinyeReactionEmojiBuilder,
      semanticLabel: l10n.jinyeReactionLongPressHint,
      onReactionSelected: (emoji) => unawaited(onEmoji(emoji)),
      child: child,
    );

    final scoped = Material(
      type: MaterialType.transparency,
      child: ChatReactionsScope(
        quickReactions: JinyeReactionKinds.quickEmojis,
        emojiBuilder: jinyeReactionEmojiBuilder,
        child: switch (placement) {
          JinyeOpReactionsPlacement.detail => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                longPressChild,
                const Gap(8),
                reactionBar(),
                if ((resolved?.total ?? 0) == 0) ...[
                  const Gap(4),
                  Text(
                    l10n.jinyeReactionRowHint,
                    style: fTheme.typography.body.xs.copyWith(
                      color: fTheme.colors.mutedForeground,
                    ),
                  ),
                ],
              ],
            ),
          JinyeOpReactionsPlacement.circleStage => longPressChild,
          JinyeOpReactionsPlacement.circleBar => reactionBar(),
        },
      ),
    );

    return chatReactionsThemeHost(
      fTheme: fTheme,
      brightness: brightness,
      onDark: onDark,
      child: scoped,
    );
  }
}

/// Twemoji PNG - sama di tombol love, panel react, dan burst (tidak bisa
/// di-tint hitam oleh DefaultTextStyle OEM Android).
Widget jinyeReactionEmojiBuilder(
  BuildContext context,
  String emoji,
  double size,
) {
  final asset = JinyeReactionKinds.assetForEmoji(emoji);
  if (asset != null) {
    return Image.asset(
      asset,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => defaultEmojiBuilder(context, emoji, size),
    );
  }
  return defaultEmojiBuilder(context, emoji, size);
}

/// Hati di tombol love: merah penuh hanya saat sudah di-tap; belum di-tap =
/// siluet netral (warna teks tema, opacity rendah) supaya tidak ambigu (#485).
Widget jinyeLoveIcon(
  BuildContext context, {
  required bool selected,
  required double size,
  bool onDark = false,
}) {
  final love = JinyeReactionKinds.emojiFor(JinyeReactionKinds.ordered.first);
  final icon = jinyeReactionEmojiBuilder(context, love, size);
  if (selected) return icon;
  final base = onDark ? Colors.white : context.theme.colors.foreground;
  return ColorFiltered(
    colorFilter: ColorFilter.mode(
      base.withValues(alpha: onDark ? 0.55 : 0.35),
      BlendMode.srcIn,
    ),
    child: icon,
  );
}

class _JinyePanelStyleEmoji extends StatelessWidget {
  const _JinyePanelStyleEmoji({
    required this.emoji,
    required this.size,
  });

  final String emoji;
  final double size;

  @override
  Widget build(BuildContext context) {
    return jinyeReactionEmojiBuilder(context, emoji, size);
  }
}

/// Emoji mengembang + naik sesaat setelah react (feedback visual).
class _JinyeReactionBurst extends StatefulWidget {
  const _JinyeReactionBurst({
    required this.emoji,
    required this.onDone,
  });

  final String emoji;
  final VoidCallback onDone;

  @override
  State<_JinyeReactionBurst> createState() => _JinyeReactionBurstState();
}

class _JinyeReactionBurstState extends State<_JinyeReactionBurst>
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
      TweenSequenceItem(
        tween: Tween(begin: 1.4, end: 1.05),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.05, end: 0.9),
        weight: 36,
      ),
    ]).animate(_controller);
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 18),
      TweenSequenceItem(tween: ConstantTween(1), weight: 48),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 34),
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
            child: _JinyePanelStyleEmoji(emoji: widget.emoji, size: 56),
          ),
        ),
      ),
    );
  }
}

class _JinyeLoveReactionButton extends StatelessWidget {
  const _JinyeLoveReactionButton({
    required this.selected,
    required this.semanticsLabel,
    required this.loveCount,
    required this.onTap,
    this.onLoveCountTap,
    this.onDark = false,
    this.compact = false,
  });

  final bool selected;
  final String semanticsLabel;
  final int loveCount;
  final VoidCallback onTap;
  final VoidCallback? onLoveCountTap;
  final bool onDark;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final bg = onDark
        ? (selected
            ? Colors.white.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.12))
        : (selected
            ? theme.colors.primary.withValues(alpha: 0.14)
            : Colors.transparent);
    final outline = BorderSide(
      color: onDark
          ? Colors.white.withValues(alpha: selected ? 0.55 : 0.28)
          : (selected
              ? theme.colors.primary
              : theme.colors.border.withValues(alpha: 0.6)),
    );
    final countColor = onDark
        ? Colors.white.withValues(alpha: selected ? 1 : 0.85)
        : (selected
            ? theme.colors.primary
            : theme.colors.mutedForeground);
    // Circle bar: sama diameter send footer (40). Detail: skala chip non-love.
    final emojiSize = compact ? 18.0 : 15.0;
    final hit = compact ? 40.0 : 24.0;

    // Love selalu lingkaran; angka di luar (detail + circle footer).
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
                width: hit,
                height: hit,
                child: Center(
                  // Tanpa AnimatedScale di detail - ukuran tetap = pantun (#457).
                  child: jinyeLoveIcon(
                    context,
                    selected: selected,
                    size: emojiSize,
                    onDark: onDark,
                  ),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: onLoveCountTap,
            behavior: HitTestBehavior.opaque,
            child: AnimatedCount(
              gap: 4,
              label: loveCount > 0 ? '$loveCount' : '',
              style: theme.typography.body.xs.copyWith(
                color: countColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JinyeReactorsSheet extends ConsumerWidget {
  const _JinyeReactorsSheet({required this.jinyeId});

  final String jinyeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final query = (jinyeId: jinyeId, kind: null as String?);
    final async = ref.watch(jinyeReactorsProvider(query));

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: async.when(
          data: (page) {
            if (page.items.isEmpty) {
              return FTileGroup(
                label: Text(l10n.jinyeReactionReactorsTitle),
                children: [
                  FTile(
                    title: Text(
                      l10n.jinyeReactionReactorsEmpty,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              );
            }
            return FTileGroup(
              label: Text(l10n.jinyeReactionReactorsTitle),
              children: [
                for (final item in page.items)
                  FTile(
                    prefix: UserAvatar(
                      name: item.displayName ?? item.username,
                      imageUrl: item.avatarUrl,
                      size: 32,
                      userId: item.userId,
                      username: item.username,
                    ),
                    title: Text(
                      displayPublicAccountLabel(
                        displayName: item.displayName,
                        username: item.username,
                      ),
                    ),
                    subtitle: Text(
                      '${JinyeReactionKinds.emojiFor(item.kind)} · ${formatRelativeCompact(item.reactedAt)}',
                    ),
                  ),
              ],
            );
          },
          loading: () => FTileGroup(
            label: Text(l10n.jinyeReactionReactorsTitle),
            children: [
              FTile(
                title: SizedBox(
                  height: 24,
                  child: Center(child: FCircularProgress(size: .sm)),
                ),
              ),
            ],
          ),
          error: (_, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(l10n.jinyeDetailLoadFailed),
          ),
        ),
      ),
    );
  }
}