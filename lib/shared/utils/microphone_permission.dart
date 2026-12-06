import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

/// Hasil permintaan izin mikrofon (permission_handler + fallback native record).
enum MicrophoneAccessOutcome {
  granted,
  denied,
  permanentlyDenied,
}

/// Hasil siap rekam lewat instance [AudioRecorder] yang sudah ada di UI.
enum RecorderMicReady {
  ready,
  denied,
  permanentlyDenied,
  unavailable,
}

bool _isMicGrantedStatus(PermissionStatus status) => status.isGranted;

bool _isMicBlockedStatus(PermissionStatus status) =>
    status.isPermanentlyDenied || status.isRestricted;

/// True bila mic boleh dipakai tanpa memicu dialog sistem.
Future<bool> isMicrophoneAccessGranted() async {
  final status = await Permission.microphone.status;
  if (_isMicGrantedStatus(status)) return true;

  final recorder = AudioRecorder();
  try {
    return await recorder.hasPermission(request: false);
  } catch (_) {
    return false;
  } finally {
    await recorder.dispose();
  }
}

/// Minta izin mic: permission_handler dulu, lalu fallback [AudioRecorder.hasPermission].
Future<MicrophoneAccessOutcome> requestMicrophoneAccess() async {
  var status = await Permission.microphone.status;
  if (_isMicGrantedStatus(status)) return MicrophoneAccessOutcome.granted;
  if (_isMicBlockedStatus(status)) {
    return MicrophoneAccessOutcome.permanentlyDenied;
  }

  status = await Permission.microphone.request();
  if (_isMicGrantedStatus(status)) return MicrophoneAccessOutcome.granted;
  if (_isMicBlockedStatus(status)) {
    return MicrophoneAccessOutcome.permanentlyDenied;
  }

  final recorder = AudioRecorder();
  try {
    if (await recorder.hasPermission(request: true)) {
      return MicrophoneAccessOutcome.granted;
    }
  } catch (_) {
    // Lanjut ke status akhir permission_handler.
  } finally {
    await recorder.dispose();
  }

  final after = await Permission.microphone.status;
  if (_isMicGrantedStatus(after)) return MicrophoneAccessOutcome.granted;
  if (_isMicBlockedStatus(after)) {
    return MicrophoneAccessOutcome.permanentlyDenied;
  }
  return MicrophoneAccessOutcome.denied;
}

/// Cek [recorder] tanpa prompt; recovery sekali bila OS vs plugin desync.
Future<RecorderMicReady> ensureRecorderCanCapture(AudioRecorder recorder) async {
  if (await recorder.hasPermission(request: false)) {
    return RecorderMicReady.ready;
  }

  if (await isMicrophoneAccessGranted()) {
    if (await recorder.hasPermission(request: false)) {
      return RecorderMicReady.ready;
    }
  }

  final outcome = await requestMicrophoneAccess();
  switch (outcome) {
    case MicrophoneAccessOutcome.granted:
      if (await recorder.hasPermission(request: false)) {
        return RecorderMicReady.ready;
      }
      return RecorderMicReady.unavailable;
    case MicrophoneAccessOutcome.permanentlyDenied:
      return RecorderMicReady.permanentlyDenied;
    case MicrophoneAccessOutcome.denied:
      return RecorderMicReady.denied;
  }
}