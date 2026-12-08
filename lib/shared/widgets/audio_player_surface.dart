import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'smooth_audio_progress_bar.dart';

/// Shell visual seragam untuk semua player audio (detail lemma, pantun,
/// komentar, chat, diskusi, jinye).
///
/// Satu container sekunder: baris kontrol play, lalu bar progress tipis di bawah.
class AudioPlayerSurface extends StatelessWidget {
  const AudioPlayerSurface({
    super.key,
    required this.semanticsLabel,
    required this.label,
    required this.isLoading,
    required this.isPlaying,
    required this.isError,
    required this.showBar,
    required this.canSeek,
    required this.position,
    required this.duration,
    required this.onTap,
    this.timeLabel,
    this.timeLabelWidget,
    this.trailing,
    this.progressSemanticsLabel,
    this.onSeek,
    this.progressBarWidget,
  });

  final String semanticsLabel;
  final String label;
  final bool isLoading;
  final bool isPlaying;
  final bool isError;
  final bool showBar;
  final bool canSeek;
  final Duration position;
  final Duration duration;
  final VoidCallback onTap;
  final String? timeLabel;
  final Widget? timeLabelWidget;
  final Widget? trailing;
  final String? progressSemanticsLabel;
  final ValueChanged<double>? onSeek;
  final Widget? progressBarWidget;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final iconColor = isError
        ? theme.colors.error
        : isLoading
        ? theme.colors.mutedForeground.withValues(alpha: 0.45)
        : theme.colors.primary;
    final icon = isError
        ? FLucideIcons.circleAlert
        : isLoading
        ? FLucideIcons.play
        : isPlaying
        ? FLucideIcons.pause
        : FLucideIcons.play;

    final seekEnabled = canSeek && onSeek != null;

    return Material(
      color: theme.colors.secondary.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              label: semanticsLabel,
              child: InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: onTap,
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: disableAnim
                              ? Duration.zero
                              : const Duration(milliseconds: 140),
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(
                                scale: animation,
                                child: FadeTransition(
                                  opacity: animation,
                                  child: child,
                                ),
                              ),
                          child: Icon(
                            icon,
                            key: ValueKey<Object>(icon),
                            size: 18,
                            color: iconColor,
                          ),
                        ),
                      ),
                    ),
                    const Gap(6),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: disableAnim
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: Text(
                          label,
                          key: ValueKey<String>(label),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isLoading
                                ? theme.colors.mutedForeground
                                : null,
                          ),
                        ),
                      ),
                    ),
                    if (trailing != null) ...[const Gap(4), trailing!],
                    if (timeLabelWidget != null) ...[
                      const Gap(6),
                      timeLabelWidget!,
                    ] else if (timeLabel != null && timeLabel!.isNotEmpty) ...[
                      const Gap(6),
                      AnimatedSwitcher(
                        duration: disableAnim
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: Text(
                          timeLabel!,
                          key: ValueKey<String>(timeLabel!),
                          maxLines: 1,
                          softWrap: false,
                          style: theme.typography.body.xs.copyWith(
                            color: theme.colors.mutedForeground,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AnimatedCrossFade(
              duration: disableAnim
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              sizeCurve: Curves.easeOutCubic,
              firstCurve: Curves.easeOut,
              secondCurve: Curves.easeIn,
              crossFadeState: showBar
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(6),
                  RepaintBoundary(
                    child:
                        progressBarWidget ??
                        TickerMode(
                          enabled: true,
                          child: SmoothAudioProgressBar(
                            position: position,
                            duration: duration,
                            isPlaying: isPlaying,
                            color: theme.colors.primary,
                            trackColor: theme.colors.mutedForeground.withValues(
                              alpha: 0.25,
                            ),
                            enabled: seekEnabled,
                            semanticsLabel: progressSemanticsLabel,
                            onSeek: onSeek,
                          ),
                        ),
                  ),
                ],
              ),
              secondChild: const SizedBox(width: double.infinity, height: 0),
            ),
          ],
        ),
      ),
    );
  }
}
