import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

enum ThreadAudioPlaybackState { idle, loading, playing, paused, error }

class ThreadAudioView {
  const ThreadAudioView({
    this.activeAudioId,
    this.playbackState = ThreadAudioPlaybackState.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final String? activeAudioId;
  final ThreadAudioPlaybackState playbackState;
  final Duration position;
  final Duration duration;

  ThreadAudioPlaybackState stateFor(String audioId) {
    if (activeAudioId != audioId) return ThreadAudioPlaybackState.idle;
    return playbackState;
  }

  double get progress {
    final total = duration.inMilliseconds;
    if (total <= 0) return 0;
    return (position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  bool get canSeek =>
      playbackState == ThreadAudioPlaybackState.playing ||
      playbackState == ThreadAudioPlaybackState.paused;

  ThreadAudioView copyWith({
    String? activeAudioId,
    ThreadAudioPlaybackState? playbackState,
    Duration? position,
    Duration? duration,
    bool clearActive = false,
  }) {
    return ThreadAudioView(
      activeAudioId: clearActive ? null : (activeAudioId ?? this.activeAudioId),
      playbackState: playbackState ?? this.playbackState,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }
}

/// Satu [AudioPlayer] global untuk audio thread (pantun / diskusi / komentar).
/// Exclusive: play item baru menghentikan yang sedang jalan.
final threadAudioPlayerProvider =
    NotifierProvider<ThreadAudioPlayerController, ThreadAudioView>(
      ThreadAudioPlayerController.new,
    );

class ThreadAudioPlayerController extends Notifier<ThreadAudioView> {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _sub;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  var _endingPlayback = false;
  var _opId = 0;
  DateTime? _lastPosEmit;
  Duration? _pendingPos;
  Timer? _posThrottle;
  Timer? _positionPoll;

  static const _posThrottleInterval = Duration(milliseconds: 120);

  static Duration _mergeDuration(Duration? a, Duration? b) {
    final am = a?.inMilliseconds ?? 0;
    final bm = b?.inMilliseconds ?? 0;
    final ms = am > bm ? am : bm;
    return ms > 0 ? Duration(milliseconds: ms) : Duration.zero;
  }

  @override
  ThreadAudioView build() {
    ref.keepAlive();
    ref.onDispose(_disposePlayer);
    return const ThreadAudioView();
  }

  void _ensurePlayer() {
    if (_player != null) return;
    final player = AudioPlayer();
    unawaited(player.setLoopMode(LoopMode.off));
    _player = player;
    _sub = player.playerStateStream.listen(_onPlayerState);
    _posSub = player.positionStream.listen(_onPosition);
    _durSub = player.durationStream.listen(_onDuration);
  }

  bool _isCurrentOp(int op) => ref.mounted && op == _opId;

  void _pollPlaybackPosition() {
    if (!ref.mounted ||
        _endingPlayback ||
        state.activeAudioId == null ||
        state.playbackState != ThreadAudioPlaybackState.playing) {
      return;
    }
    final p = _player;
    if (p == null) return;
    final pos = p.position;
    final dur = _mergeDuration(p.duration, state.duration);
    if (dur > state.duration) {
      state = state.copyWith(duration: dur);
    }
    final delta = (pos - state.position).inMilliseconds.abs();
    if (delta < 200) return;
    if (pos < state.position - const Duration(milliseconds: 200)) return;
    state = state.copyWith(position: pos, duration: dur);
  }

  void _setPositionPolling(bool enabled) {
    if (enabled) {
      if (_positionPoll != null) return;
      _positionPoll = Timer.periodic(const Duration(milliseconds: 350), (_) {
        _pollPlaybackPosition();
      });
    } else {
      _positionPoll?.cancel();
      _positionPoll = null;
    }
  }

  void _onPosition(Duration pos) {
    if (!ref.mounted || _endingPlayback || state.activeAudioId == null) return;
    final now = DateTime.now();
    final last = _lastPosEmit;
    if (last != null && now.difference(last) < _posThrottleInterval) {
      _pendingPos = pos;
      _posThrottle ??= Timer(_posThrottleInterval, _flushPendingPos);
      return;
    }
    _emitPosition(pos);
  }

  void _flushPendingPos() {
    _posThrottle = null;
    final pending = _pendingPos;
    _pendingPos = null;
    if (!ref.mounted ||
        pending == null ||
        _endingPlayback ||
        state.activeAudioId == null) {
      return;
    }
    _emitPosition(pending);
  }

  void _emitPosition(Duration pos) {
    if (!ref.mounted) return;
    _lastPosEmit = DateTime.now();
    _pendingPos = null;
    final dur = _mergeDuration(_player?.duration, state.duration);
    if (state.playbackState == ThreadAudioPlaybackState.playing) {
      if (pos < state.position - const Duration(milliseconds: 200)) return;
      final delta = (pos - state.position).inMilliseconds.abs();
      if (delta < 180 && dur == state.duration) return;
    }
    if (pos == state.position && dur == state.duration) return;
    state = state.copyWith(position: pos, duration: dur);
  }

  void _onDuration(Duration? d) {
    if (!ref.mounted || d == null || d <= Duration.zero) return;
    final merged = _mergeDuration(d, state.duration);
    if (merged == state.duration) return;
    state = state.copyWith(duration: merged);
  }

  void _onPlayerState(PlayerState ps) {
    if (!ref.mounted || state.activeAudioId == null) return;
    final id = state.activeAudioId!;

    if (ps.processingState == ProcessingState.completed) {
      final dur = _mergeDuration(_player?.duration, state.duration);
      final pos = _player?.position ?? state.position;
      if (dur > Duration.zero &&
          pos + const Duration(milliseconds: 400) < dur) {
        return;
      }
      _endingPlayback = true;
      _setPositionPolling(false);
      state = ThreadAudioView(
        activeAudioId: id,
        playbackState: ThreadAudioPlaybackState.idle,
        position: dur,
        duration: dur,
      );
      unawaited(_resetAfterCompleted());
      return;
    }

    if (_endingPlayback) {
      if (!ps.playing && ps.processingState == ProcessingState.ready) {
        _endingPlayback = false;
      }
      return;
    }

    if (ps.processingState == ProcessingState.loading ||
        ps.processingState == ProcessingState.buffering) {
      final playing = ps.playing;
      state = state.copyWith(
        activeAudioId: id,
        playbackState: playing
            ? ThreadAudioPlaybackState.playing
            : ThreadAudioPlaybackState.loading,
        duration: _mergeDuration(_player?.duration, state.duration),
      );
      _setPositionPolling(playing);
      return;
    }

    if (ps.processingState == ProcessingState.ready) {
      final playing = ps.playing;
      state = state.copyWith(
        activeAudioId: id,
        playbackState: playing
            ? ThreadAudioPlaybackState.playing
            : ThreadAudioPlaybackState.paused,
        duration: _mergeDuration(_player?.duration, state.duration),
      );
      _setPositionPolling(playing);
    }
  }

  Future<void> _resetAfterCompleted() async {
    final p = _player;
    if (p == null) return;
    try {
      await p.pause();
      await p.seek(Duration.zero);
    } catch (_) {}
    _endingPlayback = false;
    if (!ref.mounted) return;
    final id = state.activeAudioId;
    if (id == null) return;
    state = ThreadAudioView(
      activeAudioId: id,
      playbackState: ThreadAudioPlaybackState.idle,
      position: Duration.zero,
      duration: state.duration,
    );
    _setPositionPolling(false);
  }

  /// Toggle play/pause. Audio lain yang sedang main dihentikan dulu.
  Future<void> toggle(
    String audioId,
    String url, {
    Duration? seedDuration,
  }) async {
    if (!ref.mounted) return;
    _endingPlayback = false;
    final op = ++_opId;
    final current = state;

    if (current.activeAudioId == audioId &&
        current.playbackState == ThreadAudioPlaybackState.playing) {
      await _player?.pause();
      if (!_isCurrentOp(op)) return;
      state = current.copyWith(playbackState: ThreadAudioPlaybackState.paused);
      _setPositionPolling(false);
      return;
    }

    if (current.activeAudioId == audioId &&
        (current.playbackState == ThreadAudioPlaybackState.paused ||
            current.playbackState == ThreadAudioPlaybackState.idle ||
            current.playbackState == ThreadAudioPlaybackState.error)) {
      _ensurePlayer();
      if (current.playbackState == ThreadAudioPlaybackState.error ||
          current.playbackState == ThreadAudioPlaybackState.idle) {
        state = ThreadAudioView(
          activeAudioId: audioId,
          playbackState: ThreadAudioPlaybackState.loading,
          duration: seedDuration ?? current.duration,
        );
        try {
          await _player!.stop();
          await _player!.setLoopMode(LoopMode.off);
          await _player!.setUrl(url);
          if (!_isCurrentOp(op)) return;
          await _player!.play();
          if (!_isCurrentOp(op)) return;
          state = ThreadAudioView(
            activeAudioId: audioId,
            playbackState: ThreadAudioPlaybackState.playing,
            duration: _mergeDuration(_player!.duration, seedDuration),
          );
          _setPositionPolling(true);
        } catch (_) {
          if (!_isCurrentOp(op)) return;
          state = ThreadAudioView(
            activeAudioId: audioId,
            playbackState: ThreadAudioPlaybackState.error,
            duration: seedDuration ?? Duration.zero,
          );
          _setPositionPolling(false);
        }
        return;
      }
      await _player?.play();
      if (!_isCurrentOp(op)) return;
      state = current.copyWith(
        playbackState: ThreadAudioPlaybackState.playing,
        duration: _mergeDuration(_player?.duration, seedDuration ?? current.duration),
      );
      _setPositionPolling(true);
      return;
    }

    // Ganti track: stop dulu, lalu mainkan target.
    state = ThreadAudioView(
      activeAudioId: audioId,
      playbackState: ThreadAudioPlaybackState.loading,
      duration: seedDuration ?? Duration.zero,
    );

    try {
      _ensurePlayer();
      await _player!.stop();
      if (!_isCurrentOp(op)) return;
      await _player!.setLoopMode(LoopMode.off);
      await _player!.setUrl(url);
      if (!_isCurrentOp(op)) return;
      await _player!.play();
      if (!_isCurrentOp(op)) return;
      state = ThreadAudioView(
        activeAudioId: audioId,
        playbackState: ThreadAudioPlaybackState.playing,
        duration: _mergeDuration(_player!.duration, seedDuration),
      );
      _setPositionPolling(true);
    } catch (_) {
      if (!_isCurrentOp(op)) return;
      state = ThreadAudioView(
        activeAudioId: audioId,
        playbackState: ThreadAudioPlaybackState.error,
        duration: seedDuration ?? Duration.zero,
      );
      _setPositionPolling(false);
    }
  }

  /// Setelah optimistic chat VN diganti id server, pertahankan playback aktif.
  void remapActiveAudioId(String fromId, String toId) {
    if (state.activeAudioId != fromId) return;
    state = state.copyWith(activeAudioId: toId);
  }

  Future<void> seekRatio(double ratio) async {
    final total = _mergeDuration(_player?.duration, state.duration);
    if (total <= Duration.zero) return;
    final target = total * ratio.clamp(0.0, 1.0);
    try {
      await _player?.seek(target);
      if (!ref.mounted) return;
      state = state.copyWith(position: target);
    } catch (_) {}
  }

  Future<void> pause() async {
    _opId++;
    try {
      await _player?.pause();
    } catch (_) {}
    if (!ref.mounted) return;
    if (state.activeAudioId == null) return;
    if (state.playbackState == ThreadAudioPlaybackState.playing) {
      state = state.copyWith(playbackState: ThreadAudioPlaybackState.paused);
    }
    _setPositionPolling(false);
  }

  Future<void> stop() async {
    _opId++;
    _endingPlayback = false;
    try {
      await _player?.stop();
    } catch (_) {}
    if (!ref.mounted) return;
    state = const ThreadAudioView();
    _setPositionPolling(false);
  }

  Future<void> _disposePlayer() async {
    _posThrottle?.cancel();
    _setPositionPolling(false);
    try {
      await _sub?.cancel();
    } catch (_) {}
    try {
      await _posSub?.cancel();
    } catch (_) {}
    try {
      await _durSub?.cancel();
    } catch (_) {}
    try {
      await _player?.dispose();
    } catch (_) {}
    _player = null;
  }
}

enum ThreadAudioLeaveAction { stop, pause }

/// Hentikan / jeda audio thread saat widget keluar dari pohon (navigasi).
class StopThreadAudioOnLeave extends ConsumerStatefulWidget {
  const StopThreadAudioOnLeave({
    super.key,
    required this.child,
    this.action = ThreadAudioLeaveAction.stop,
  });

  final Widget child;
  final ThreadAudioLeaveAction action;

  @override
  ConsumerState<StopThreadAudioOnLeave> createState() =>
      _StopThreadAudioOnLeaveState();
}

class _StopThreadAudioOnLeaveState
    extends ConsumerState<StopThreadAudioOnLeave> {
  @override
  void deactivate() {
    try {
      final notifier = ref.read(threadAudioPlayerProvider.notifier);
      if (widget.action == ThreadAudioLeaveAction.pause) {
        unawaited(notifier.pause());
      } else {
        unawaited(notifier.stop());
      }
    } catch (_) {}
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
