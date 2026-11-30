import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../features/dictionary/application/wav_trim.dart';
import '../widgets/seeded_audio_peaks.dart';

/// Peak waveform untuk URL audio (WAV). Cache per-URL selama sesi.
///
/// Jinye/thread rekam sebagai WAV - RMS dari file asli. Bukan WAV / gagal
/// unduh → fallback [seededAudioPeaks] supaya UI tetap ada siluet.
final audioPeaksProvider = FutureProvider.autoDispose
    .family<List<double>, String>((ref, url) async {
  final uri = url.trim();
  if (uri.isEmpty) return seededAudioPeaks('audio');

  // KeepAlive singkat: buka circle / scrub ulang jangan unduh 2x.
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 5), link.close);
  ref.onDispose(timer.cancel);

  try {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        responseType: ResponseType.bytes,
        followRedirects: true,
        validateStatus: (code) => code != null && code >= 200 && code < 400,
      ),
    );
    final res = await dio.get<List<int>>(uri);
    final raw = res.data;
    if (raw == null || raw.isEmpty) return seededAudioPeaks(uri);
    final bytes = Uint8List.fromList(raw);
    // RIFF/WAVE? Kalau bukan, parser lempar → fallback seed.
    final peaks = await computeWavPeaksFromBytes(bytes, barCount: 56);
    if (peaks.isEmpty) return seededAudioPeaks(uri);
    return peaks;
  } catch (_) {
    return seededAudioPeaks(uri);
  }
});
