import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/format_number.dart';
import '../../l10n/app_localizations.dart';
import '../providers/thread_audio_player_provider.dart';
import 'audio_player_surface.dart';
import 'smooth_audio_progress_bar.dart';

/// Player audio thread (pantun / balasan diskusi / komentar / chat / jinye).
///
/// Memakai tampilan seragam [AudioPlayerSurface] (identik detail lemma) dan
/// [threadAudioPlayerProvider] global: satu audio aktif, play item lain
/// menghentikan yang sedang jalan. [audioId] unik per item (default: url).
class ThreadAudioPlayer extends ConsumerWidget {
  const ThreadAudioPlayer({
    super.key,
    required this.url,
    this.audioId,
    this.durationMs,
    this.compact = true,
    this.color,
  });

  final String url;

  /// Kunci exclusive-play. Default [url].
  final String? audioId;
  final int? durationMs;

  /// Dipertahankan untuk kompatibilitas caller lama; seluruh player audio
  /// kini seragam mengikuti tampilan detail lemma ([AudioPlayerSurface]).
  final bool compact;

  /// Dipertahankan untuk kompatibilitas caller lama (diabaikan).
  final Color? color;

  String get _id => (audioId ?? url).trim();

  Duration? get _seed => durationMs != null && durationMs! > 0
      ? Duration(milliseconds: durationMs!)
      : null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = _id;
    final seed = _seed;

    final shell = ref.watch(
      threadAudioPlayerProvider.select((v) => _shellSnapshot(v, id)),
    );
    final playback = shell.playback;
    final playing = playback == ThreadAudioPlaybackState.playing;
    final loading = playback == ThreadAudioPlaybackState.loading;
    final error = playback == ThreadAudioPlaybackState.error;

    final effectiveDuration = effectiveThreadAudioDuration(
      isActive: shell.isActive,
      playerDuration: shell.playerDuration,
      seed: seed,
    );
    final showBar =
        shell.isActive &&
        effectiveDuration > Duration.zero &&
        playback != ThreadAudioPlaybackState.error &&
        playback != ThreadAudioPlaybackState.idle;

    final semanticsLabel = error
        ? l10n.threadAudioRetry
        : loading
        ? l10n.threadAudioLoading
        : playing
        ? l10n.threadAudioPause
        : l10n.threadAudioPlay;

    final statusText = error
        ? l10n.threadAudioRetry
        : loading
        ? l10n.threadAudioLoading
        : playing
        ? l10n.threadAudioPlaying
        : l10n.threadAudioIdle;

    return AudioPlayerSurface(
      semanticsLabel: semanticsLabel,
      label: statusText,
      isLoading: loading,
      isPlaying: playing,
      isError: error,
      showBar: showBar,
      canSeek: shell.canSeek,
      position: Duration.zero,
      duration: effectiveDuration,
      progressSemanticsLabel: l10n.dictAudioProgress,
      timeLabelWidget: _ThreadAudioTimeLabel(
        audioId: id,
        durationMs: durationMs,
        seed: seed,
      ),
      progressBarWidget: _ThreadAudioProgressBar(
        audioId: id,
        durationMs: durationMs,
        seed: seed,
        semanticsLabel: l10n.dictAudioProgress,
      ),
      onTap: () => unawaitedToggle(ref, seed),
      onSeek: shell.canSeek
          ? (ratio) {
              ref.read(threadAudioPlayerProvider.notifier).seekRatio(ratio);
            }
          : null,
    );
  }

  void unawaitedToggle(WidgetRef ref, Duration? seed) {
    // ignore: discarded_futures
    ref
        .read(threadAudioPlayerProvider.notifier)
        .toggle(_id, url, seedDuration: seed);
  }

  static String _fmt(Duration d) {
    final total = d.inSeconds.clamp(0, 9999);
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String formatTimeLabel({
    required bool isActive,
    required bool pausedOrPlaying,
    required Duration position,
    required Duration duration,
    required int? durationMs,
  }) {
    if (duration > Duration.zero) {
      if (isActive && (pausedOrPlaying || position > Duration.zero)) {
        return '${_fmt(position)} / ${_fmt(duration)}';
      }
      return _fmt(duration);
    }
    final ms = durationMs;
    if (ms == null || ms <= 0) return '';
    final sec = (ms / 1000).round().clamp(1, 9999);
    if (sec < 60) return '${formatRibuan(sec)}s';
    return _fmt(Duration(seconds: sec));
  }
}

Duration effectiveThreadAudioDuration({
  required bool isActive,
  required Duration playerDuration,
  Duration? seed,
}) {
  final fromPlayer = isActive && playerDuration > Duration.zero
      ? playerDuration
      : Duration.zero;
  if (seed != null && seed > Duration.zero) {
    if (fromPlayer > Duration.zero) {
      return fromPlayer > seed ? fromPlayer : seed;
    }
    return seed;
  }
  return fromPlayer;
}

typedef _ThreadAudioShellSnapshot = ({
  ThreadAudioPlaybackState playback,
  bool isActive,
  bool canSeek,
  Duration playerDuration,
});

_ThreadAudioShellSnapshot _shellSnapshot(ThreadAudioView v, String audioId) {
  final isActive = v.activeAudioId == audioId;
  final playback = isActive ? v.playbackState : ThreadAudioPlaybackState.idle;
  return (
    playback: playback,
    isActive: isActive,
    canSeek: isActive && v.canSeek,
    playerDuration: isActive ? v.duration : Duration.zero,
  );
}

typedef _ThreadAudioTickSnapshot = ({
  bool isActive,
  Duration position,
  Duration playerDuration,
  ThreadAudioPlaybackState playback,
});

_ThreadAudioTickSnapshot _tickSnapshot(ThreadAudioView v, String audioId) {
  final isActive = v.activeAudioId == audioId;
  if (!isActive) {
    return (
      isActive: false,
      position: Duration.zero,
      playerDuration: Duration.zero,
      playback: ThreadAudioPlaybackState.idle,
    );
  }
  return (
    isActive: true,
    position: v.position,
    playerDuration: v.duration,
    playback: v.playbackState,
  );
}

class _ThreadAudioTimeLabel extends ConsumerWidget {
  const _ThreadAudioTimeLabel({
    required this.audioId,
    required this.durationMs,
    required this.seed,
  });

  final String audioId;
  final int? durationMs;
  final Duration? seed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tick = ref.watch(
      threadAudioPlayerProvider.select((v) => _tickSnapshot(v, audioId)),
    );
    final theme = context.theme;
    final disableAnim = MediaQuery.disableAnimationsOf(context);
    final duration = effectiveThreadAudioDuration(
      isActive: tick.isActive,
      playerDuration: tick.playerDuration,
      seed: seed,
    );
    final pausedOrPlaying =
        tick.playback == ThreadAudioPlaybackState.playing ||
        tick.playback == ThreadAudioPlaybackState.paused;
    final text = ThreadAudioPlayer.formatTimeLabel(
      isActive: tick.isActive,
      pausedOrPlaying: pausedOrPlaying,
      position: tick.position,
      duration: duration,
      durationMs: durationMs,
    );
    if (text.isEmpty) return const SizedBox.shrink();

    return AnimatedSwitcher(
      duration: disableAnim ? Duration.zero : const Duration(milliseconds: 160),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: Text(
        text,
        key: ValueKey<String>(text),
        maxLines: 1,
        softWrap: false,
        style: theme.typography.body.xs.copyWith(
          color: theme.colors.mutedForeground,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _ThreadAudioProgressBar extends ConsumerWidget {
  const _ThreadAudioProgressBar({
    required this.audioId,
    required this.durationMs,
    required this.seed,
    required this.semanticsLabel,
  });

  final String audioId;
  final int? durationMs;
  final Duration? seed;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tick = ref.watch(
      threadAudioPlayerProvider.select((v) => _tickSnapshot(v, audioId)),
    );
    final theme = context.theme;
    final duration = effectiveThreadAudioDuration(
      isActive: tick.isActive,
      playerDuration: tick.playerDuration,
      seed: seed,
    );
    final playing = tick.playback == ThreadAudioPlaybackState.playing;
    final canSeek =
        tick.isActive &&
        (tick.playback == ThreadAudioPlaybackState.playing ||
            tick.playback == ThreadAudioPlaybackState.paused);

    return TickerMode(
      enabled: true,
      child: SmoothAudioProgressBar(
        position: tick.isActive ? tick.position : Duration.zero,
        duration: duration,
        isPlaying: playing,
        color: theme.colors.primary,
        trackColor: theme.colors.mutedForeground.withValues(alpha: 0.25),
        enabled: canSeek,
        semanticsLabel: semanticsLabel,
        onSeek: canSeek
            ? (ratio) {
                ref.read(threadAudioPlayerProvider.notifier).seekRatio(ratio);
              }
            : null,
      ),
    );
  }
}
