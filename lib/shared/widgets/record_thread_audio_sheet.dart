import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/utils/format_number.dart';
import '../../features/dictionary/application/wav_trim.dart';
import '../../features/dictionary/presentation/utils/ensure_microphone_ready.dart';
import '../../../l10n/app_localizations.dart';
import '../utils/error_bottom_sheet.dart';
import '../utils/microphone_permission.dart';
import '../utils/permission_helper.dart';
import 'audio_trim_editor.dart';

enum _ThreadRecordPhase {
  idle,
  requestingPermission,
  recording,
  preview,
  submitting,
}

const _defaultMaxSeconds = 60;
const _defaultMinSeconds = 1;

/// Sheet rekam audio thread (balasan diskusi / komentar / lampiran create).
///
/// Jika [onSubmit] null, tombol akhir menjadi "Pakai rekaman" dan menutup
/// sheet dengan [RecordedThreadAudio] (untuk lampiran lokal sebelum upload).
///
/// [minSeconds]/[maxSeconds] untuk diskusi (1-60).
/// Pantun: pass [minMilliseconds] (mis. 7500) agar floor tidak dibulatkan detik.
Future<RecordedThreadAudio?> showRecordThreadAudioSheet(
  BuildContext context, {
  String title = 'Rekam suara',
  String subtitle =
      'Maksimal 60 detik. Caption teks bisa ditambahkan di kolom sebelum merekam.',
  String submitLabel = 'Kirim rekaman',
  int minSeconds = _defaultMinSeconds,
  int maxSeconds = _defaultMaxSeconds,
  int? minMilliseconds,
  Future<String?> Function({required File audioFile, required int durationMs})?
  onSubmit,
}) async {
  final ready = await ensureMicrophoneReady(context);
  if (!ready || !context.mounted) return null;

  return showModalBottomSheet<RecordedThreadAudio>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: true,
    enableDrag: true,
    builder: (ctx) => _RecordThreadAudioSheet(
      title: title,
      subtitle: subtitle,
      submitLabel: submitLabel,
      minSeconds: minSeconds,
      maxSeconds: maxSeconds,
      minMilliseconds: minMilliseconds ?? minSeconds * 1000,
      onSubmit: onSubmit,
    ),
  );
}

/// Hasil rekaman lokal (belum diunggah).
class RecordedThreadAudio {
  const RecordedThreadAudio({required this.file, required this.durationMs});

  final File file;
  final int durationMs;
}

class _RecordThreadAudioSheet extends StatefulWidget {
  const _RecordThreadAudioSheet({
    required this.title,
    required this.subtitle,
    required this.submitLabel,
    required this.minSeconds,
    required this.maxSeconds,
    required this.minMilliseconds,
    this.onSubmit,
  });

  final String title;
  final String subtitle;
  final String submitLabel;
  final int minSeconds;
  final int maxSeconds;
  final int minMilliseconds;
  final Future<String?> Function({
    required File audioFile,
    required int durationMs,
  })?
  onSubmit;

  @override
  State<_RecordThreadAudioSheet> createState() =>
      _RecordThreadAudioSheetState();
}

class _RecordThreadAudioSheetState extends State<_RecordThreadAudioSheet>
    with WidgetsBindingObserver {
  final _recorder = AudioRecorder();
  final _previewPlayer = AudioPlayer();
  StreamSubscription<PlayerState>? _previewSub;
  StreamSubscription<Amplitude>? _ampSub;
  Timer? _tick;
  _ThreadRecordPhase _phase = _ThreadRecordPhase.idle;
  String? _filePath;
  int _elapsedSec = 0;
  DateTime? _startedAt;
  bool _previewPlaying = false;
  bool _stoppingForLifecycle = false;
  String? _error;
  double _ampLevel = 0;
  List<double> _peaks = const [];
  var _peaksBusy = false;
  double _totalSec = 0;
  RangeValues _range = const RangeValues(0, 1);
  String? _previewTrimPath;
  var _trimBusy = false;

  /// Potongan terpilih minimal: floor sheet atau 0.3s (mana yang lebih besar).
  double get _minSelectionSec {
    final floor = widget.minMilliseconds / 1000.0;
    return floor > 0.3 ? floor : 0.3;
  }

  String get _minLabel {
    final ms = widget.minMilliseconds;
    if (ms % 1000 == 0) return '${ms ~/ 1000}';
    return (ms / 1000).toStringAsFixed(1).replaceAll('.', ',');
  }

  double _normAmp(double db) {
    const floor = -45.0;
    if (db.isNaN || db.isInfinite) return 0;
    return ((db - floor) / -floor).clamp(0.0, 1.0);
  }

  Future<void> _cancelAmplitude() async {
    try {
      await _ampSub?.cancel();
    } catch (_) {}
    _ampSub = null;
    _ampLevel = 0;
  }

  bool get _blockDismiss =>
      _phase == _ThreadRecordPhase.requestingPermission ||
      _phase == _ThreadRecordPhase.recording ||
      _phase == _ThreadRecordPhase.submitting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_previewPlayer.setLoopMode(LoopMode.off));
    _previewSub = _previewPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      final playing =
          state.playing && state.processingState != ProcessingState.completed;
      if (playing != _previewPlaying) {
        setState(() => _previewPlaying = playing);
      }
      if (state.processingState == ProcessingState.completed) {
        unawaited(_previewPlayer.seek(Duration.zero));
        unawaited(_previewPlayer.pause());
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (_phase == _ThreadRecordPhase.recording && !_stoppingForLifecycle) {
        _stoppingForLifecycle = true;
        unawaited(_stopRecording());
      }
      unawaited(_stopPreview());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    unawaited(_cancelAmplitude());
    unawaited(_recorder.dispose());
    unawaited(_disposePreview());
    super.dispose();
  }

  Future<void> _stopPreview() async {
    try {
      await _previewPlayer.stop();
    } catch (_) {}
    if (mounted && _previewPlaying) {
      setState(() => _previewPlaying = false);
    }
  }

  Future<void> _disposePreview() async {
    try {
      await _previewSub?.cancel();
    } catch (_) {}
    try {
      await _previewPlayer.dispose();
    } catch (_) {}
    unawaited(_deleteQuietly(_previewTrimPath));
    // Jangan hapus file rekaman mentah jika sudah dikembalikan ke caller.
  }

  Future<void> _invalidatePreviewTrim() async {
    await _stopPreview();
    final old = _previewTrimPath;
    _previewTrimPath = null;
    unawaited(_deleteQuietly(old));
  }

  Future<void> _deleteQuietly(String? path) async {
    if (path == null) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  Future<void> _startRecording() async {
    setState(() {
      _error = null;
      _phase = _ThreadRecordPhase.requestingPermission;
    });

    final micReady = await ensureRecorderCanCapture(_recorder);
    if (!mounted) return;
    if (micReady != RecorderMicReady.ready) {
      setState(() => _phase = _ThreadRecordPhase.idle);
      switch (micReady) {
        case RecorderMicReady.ready:
          break;
        case RecorderMicReady.permanentlyDenied:
          showMicrophonePermissionDeniedDialog(context);
        case RecorderMicReady.denied:
          showFToast(
            context: context,
            title: Text(AppLocalizations.of(context).recordMicPermissionTitle),
          );
        case RecorderMicReady.unavailable:
          setState(() {
            _error = AppLocalizations.of(context).dictRecMicUnavailable;
          });
      }
      return;
    }

    await _stopPreview();
    await _deleteQuietly(_filePath);
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/thread_audio_${DateTime.now().millisecondsSinceEpoch}.wav';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.wav),
      path: path,
    );
    if (!mounted) return;

    await _cancelAmplitude();
    _ampSub = _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 80))
        .listen((amp) {
          if (!mounted || _phase != _ThreadRecordPhase.recording) return;
          final next = _normAmp(amp.current);
          final smoothed = _ampLevel * 0.35 + next * 0.65;
          if ((smoothed - _ampLevel).abs() < 0.02) return;
          setState(() => _ampLevel = smoothed);
        });

    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _phase = _ThreadRecordPhase.recording;
      _filePath = path;
      _elapsedSec = 0;
      _startedAt = DateTime.now();
      _peaks = const [];
      _ampLevel = 0;
      _stoppingForLifecycle = false;
    });

    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (t) async {
      if (!mounted) {
        t.cancel();
        return;
      }
      final next = _elapsedSec + 1;
      setState(() => _elapsedSec = next);
      if (next >= widget.maxSeconds) {
        t.cancel();
        await _stopRecording();
      }
    });
  }

  Future<void> _stopRecording() async {
    _tick?.cancel();
    _tick = null;
    await _cancelAmplitude();
    String? path;
    try {
      path = await _recorder.stop();
    } catch (_) {}
    if (!mounted) return;

    final resolved = path ?? _filePath;
    final elapsedMs = _startedAt == null
        ? _elapsedSec * 1000
        : DateTime.now().difference(_startedAt!).inMilliseconds;
    final tooShort = elapsedMs < widget.minMilliseconds;
    if (resolved == null || tooShort) {
      await _deleteQuietly(resolved);
      setState(() {
        _phase = _ThreadRecordPhase.idle;
        _filePath = null;
        _elapsedSec = 0;
        _startedAt = null;
        _peaks = const [];
        _error = tooShort
            ? 'Rekaman terlalu singkat (minimal $_minLabel detik)'
            : 'Gagal menyimpan rekaman';
      });
      return;
    }

    final totalSec = (elapsedMs / 1000).clamp(0.05, widget.maxSeconds.toDouble());
    setState(() {
      _phase = _ThreadRecordPhase.preview;
      _filePath = resolved;
      _totalSec = totalSec;
      _range = RangeValues(0, totalSec);
      _peaksBusy = true;
      _peaks = const [];
      _previewTrimPath = null;
    });
    unawaited(_loadPeaks(resolved));
  }

  void _onRangeChanged(RangeValues v) {
    if (v.end - v.start < _minSelectionSec) return;
    unawaited(_invalidatePreviewTrim());
    setState(() => _range = v);
  }

  Future<void> _loadPeaks(String path) async {
    try {
      final peaks = await computeWavPeaks(File(path));
      if (!mounted) return;
      setState(() {
        _peaks = peaks;
        _peaksBusy = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _peaks = const [];
        _peaksBusy = false;
      });
    }
  }

  Future<void> _togglePreview() async {
    final path = _filePath;
    if (path == null || _trimBusy) return;
    if (_range.end - _range.start < _minSelectionSec) {
      final l10n = AppLocalizations.of(context);
      setState(
        () => _error = l10n.dictRecClipTooShort(
          _minSelectionSec.toStringAsFixed(1),
        ),
      );
      return;
    }

    if (_previewPlaying) {
      await _stopPreview();
      return;
    }

    setState(() {
      _trimBusy = true;
      _error = null;
    });
    try {
      var playPath = _previewTrimPath ?? '';
      if (playPath.isEmpty || !await File(playPath).exists()) {
        final trimmed = await trimWavFile(
          File(path),
          startSec: _range.start,
          endSec: _range.end,
        );
        if (!mounted) return;
        final oldPreview = _previewTrimPath;
        _previewTrimPath = trimmed.file.path;
        playPath = trimmed.file.path;
        if (oldPreview != null && oldPreview != playPath) {
          unawaited(_deleteQuietly(oldPreview));
        }
      }

      await _previewPlayer.stop();
      await _previewPlayer.setLoopMode(LoopMode.off);
      await _previewPlayer.setFilePath(playPath);
      await _previewPlayer.play();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _previewPlaying = false;
        _error = AppLocalizations.of(context).dictRecPreviewFailed;
      });
    } finally {
      if (mounted) setState(() => _trimBusy = false);
    }
  }

  Future<void> _reset() async {
    await _invalidatePreviewTrim();
    await _deleteQuietly(_filePath);
    if (!mounted) return;
    setState(() {
      _phase = _ThreadRecordPhase.idle;
      _filePath = null;
      _elapsedSec = 0;
      _startedAt = null;
      _totalSec = 0;
      _range = const RangeValues(0, 1);
      _peaks = const [];
      _peaksBusy = false;
      _trimBusy = false;
      _error = null;
    });
  }

  Future<void> _submit() async {
    final path = _filePath;
    if (path == null || _phase == _ThreadRecordPhase.submitting) return;
    if (_range.end - _range.start < _minSelectionSec) {
      final l10n = AppLocalizations.of(context);
      setState(
        () => _error = l10n.dictRecClipTooShort(
          _minSelectionSec.toStringAsFixed(1),
        ),
      );
      return;
    }

    setState(() {
      _phase = _ThreadRecordPhase.submitting;
      _error = null;
      _trimBusy = true;
    });
    await _stopPreview();

    late final File uploadFile;
    late final int durationMs;
    try {
      final trimmed = await trimWavFile(
        File(path),
        startSec: _range.start,
        endSec: _range.end,
      );
      uploadFile = trimmed.file;
      durationMs = trimmed.durationMs;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _ThreadRecordPhase.preview;
        _trimBusy = false;
        _error = AppLocalizations.of(context).dictRecTrimFailed;
      });
      return;
    }

    final upload = widget.onSubmit;
    if (upload == null) {
      // Caller ambil file trim; hapus rekaman mentah.
      unawaited(_deleteQuietly(path));
      if (!mounted) return;
      Navigator.of(context).pop(
        RecordedThreadAudio(file: uploadFile, durationMs: durationMs),
      );
      return;
    }

    final failure = await upload(
      audioFile: uploadFile,
      durationMs: durationMs,
    );
    unawaited(_deleteQuietly(uploadFile.path));
    if (!mounted) return;
    if (failure == null) {
      unawaited(_deleteQuietly(path));
      Navigator.of(context).pop();
      return;
    }
    // Satu saluran error saja (sheet), jangan dobel dengan FAlert sticky.
    setState(() {
      _phase = _ThreadRecordPhase.preview;
      _trimBusy = false;
      _error = null;
    });
    await showAppErrorSheet(context, message: failure);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    final localAttach = widget.onSubmit == null;

    return PopScope(
      canPop: !_blockDismiss,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.typography.body.lg.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _blockDismiss
                      ? null
                      : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
            Text(
              widget.subtitle,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(16),
            if (_error != null) ...[
              FAlert(variant: FAlertVariant.destructive, title: Text(_error!)),
              const Gap(12),
            ],
            if (_phase == _ThreadRecordPhase.recording) ...[
              Text(
                'Merekam… ${formatRibuan(_elapsedSec)}s / ${formatRibuan(widget.maxSeconds)}s',
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _ampLevel.clamp(0.05, 1.0),
                  minHeight: 10,
                  backgroundColor: theme.colors.secondary,
                  color: theme.colors.error,
                ),
              ),
              const Gap(12),
              FButton(
                onPress: _stopRecording,
                child: Text(AppLocalizations.of(context).recordDone),
              ),
            ] else if (_phase == _ThreadRecordPhase.preview ||
                _phase == _ThreadRecordPhase.submitting) ...[
              AudioTrimEditor(
                peaks: _peaks,
                totalSec: _totalSec,
                range: _range,
                minSelectionSec: _minSelectionSec,
                busy: _peaksBusy || _trimBusy,
                enabled: _phase != _ThreadRecordPhase.submitting && !_trimBusy,
                onChanged: _onRangeChanged,
              ),
              const Gap(12),
              Row(
                children: [
                  Expanded(
                    child: FButton(
                      variant: FButtonVariant.outline,
                      onPress:
                          (_phase == _ThreadRecordPhase.submitting || _trimBusy)
                          ? null
                          : _togglePreview,
                      prefix: Icon(
                        _previewPlaying
                            ? FLucideIcons.pause
                            : FLucideIcons.play,
                        size: 16,
                      ),
                      child: Text(
                        _previewPlaying
                            ? AppLocalizations.of(context).dictRecPause
                            : AppLocalizations.of(context).dictRecPreview,
                      ),
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: FButton(
                      variant: FButtonVariant.outline,
                      onPress: _phase == _ThreadRecordPhase.submitting
                          ? null
                          : _reset,
                      child: Text(AppLocalizations.of(context).recordRetry),
                    ),
                  ),
                ],
              ),
              const Gap(8),
              FButton(
                onPress:
                    (_phase == _ThreadRecordPhase.submitting || _trimBusy)
                    ? null
                    : _submit,
                child: Text(
                  _phase == _ThreadRecordPhase.submitting
                      ? AppLocalizations.of(context).dictRecSending
                      : localAttach
                      ? AppLocalizations.of(context).recordSheetUseRecording
                      : widget.submitLabel,
                ),
              ),
            ] else ...[
              FButton(
                onPress: _startRecording,
                prefix: const Icon(FLucideIcons.mic, size: 16),
                child: Text(AppLocalizations.of(context).recordStart),
              ),
            ],
            const Gap(8),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: _blockDismiss
                  ? null
                  : () => Navigator.of(context).pop(),
              child: Text(AppLocalizations.of(context).commonCancel),
            ),
          ],
        ),
      ),
    );
  }
}
