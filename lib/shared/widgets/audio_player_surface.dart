import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import 'audio_waveform.dart';
import 'seeded_audio_peaks.dart';

/// Shell visual seragam untuk semua player audio (detail lemma, pantun,
/// komentar, chat, diskusi, jinye).
///
/// Layout: waveform bebas di atas (di luar kotak), kontrol play bersih di bawah.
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
    this.trailing,
    this.progressSemanticsLabel,
    this.onSeek,
    this.peaks,
    this.waveformSeed,
    this.animateBars = true,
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
  final Widget? trailing;
  final String? progressSemanticsLabel;
  final ValueChanged<double>? onSeek;

  /// Peak eksplisit. Null = generate dari [waveformSeed] / [semanticsLabel].
  final List<double>? peaks;

  /// Seed untuk [seededAudioPeaks] bila [peaks] null.
  final String? waveformSeed;

  /// Goyangan batang saat play. Matikan bila peak = RMS file asli.
  final bool animateBars;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final iconColor = isError ? theme.colors.error : theme.colors.primary;
    final icon = isError
        ? FLucideIcons.circleAlert
        : isPlaying
        ? FLucideIcons.pause
        : FLucideIcons.play;

    final resolvedPeaks =
        peaks ?? seededAudioPeaks(waveformSeed ?? semanticsLabel);
    final totalMs = duration.inMilliseconds;
    // Idle: progress null → siluet batang.
    // Playing/paused dengan posisi: warnai kiri sebagai scrubber.
    final double? progress =
        totalMs > 0 && (isPlaying || position > Duration.zero)
        ? (position.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showBar) ...[
          _WaveformSeekBar(
            peaks: resolvedPeaks,
            progress: progress,
            isPlaying: isPlaying && animateBars,
            enabled: canSeek && onSeek != null,
            semanticsLabel: progressSemanticsLabel,
            onSeek: onSeek,
          ),
          const Gap(8),
        ],
        Semantics(
          button: true,
          label: semanticsLabel,
          child: Material(
            color: theme.colors.secondary.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
                          child: isLoading
                              ? const FCircularProgress(
                                  key: ValueKey('loading'),
                                  size: .xs,
                                )
                              : Icon(
                                  icon,
                                  key: ValueKey(icon),
                                  size: 18,
                                  color: iconColor,
                                ),
                        ),
                      ),
                    ),
                    const Gap(6),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (trailing != null) ...[
                      const Gap(4),
                      trailing!,
                    ],
                    if (timeLabel != null && timeLabel!.isNotEmpty) ...[
                      const Gap(6),
                      Text(
                        timeLabel!,
                        maxLines: 1,
                        softWrap: false,
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WaveformSeekBar extends StatelessWidget {
  const _WaveformSeekBar({
    required this.peaks,
    required this.progress,
    required this.isPlaying,
    required this.enabled,
    required this.onSeek,
    this.semanticsLabel,
  });

  final List<double> peaks;
  final double? progress;
  final bool isPlaying;
  final bool enabled;
  final ValueChanged<double>? onSeek;
  final String? semanticsLabel;

  void _seekAt(Offset local, double width) {
    if (!enabled || onSeek == null || width <= 0) return;
    onSeek!(local.dx.clamp(0.0, width) / width);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      slider: enabled,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: enabled
                ? (details) => _seekAt(details.localPosition, width)
                : null,
            onHorizontalDragUpdate: enabled
                ? (details) => _seekAt(details.localPosition, width)
                : null,
            child: AudioWaveform(
              peaks: peaks,
              progress: progress,
              isPlaying: isPlaying,
              showTrack: false,
              height: 40,
            ),
          );
        },
      ),
    );
  }
}
