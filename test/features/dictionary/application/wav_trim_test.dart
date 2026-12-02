import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/dictionary/application/wav_trim.dart';

Uint8List _pcm16MonoWav({
  required int sampleRate,
  required int sampleCount,
}) {
  final dataSize = sampleCount * 2;
  final bytes = BytesBuilder(copy: false);
  void u32(int v) {
    final b = ByteData(4)..setUint32(0, v, Endian.little);
    bytes.add(b.buffer.asUint8List());
  }

  void u16(int v) {
    final b = ByteData(2)..setUint16(0, v, Endian.little);
    bytes.add(b.buffer.asUint8List());
  }

  bytes.add('RIFF'.codeUnits);
  u32(36 + dataSize);
  bytes.add('WAVE'.codeUnits);
  bytes.add('fmt '.codeUnits);
  u32(16);
  u16(1); // PCM
  u16(1); // mono
  u32(sampleRate);
  u32(sampleRate * 2);
  u16(2);
  u16(16);
  bytes.add('data'.codeUnits);
  u32(dataSize);
  // Silence + a mid spike so peaks non-empty if needed.
  final pcm = ByteData(dataSize);
  for (var i = 0; i < sampleCount; i++) {
    final v = (i > sampleCount ~/ 3 && i < (2 * sampleCount) ~/ 3) ? 8000 : 0;
    pcm.setInt16(i * 2, v, Endian.little);
  }
  bytes.add(pcm.buffer.asUint8List());
  return bytes.toBytes();
}

void main() {
  test('trimWavFile memotong awalan/akhiran dan hitung durationMs', () async {
    final dir = await Directory.systemTemp.createTemp('wav_trim_test_');
    addTearDown(() => dir.delete(recursive: true));

    // 1 detik @ 8kHz mono.
    final raw = _pcm16MonoWav(sampleRate: 8000, sampleCount: 8000);
    final source = File('${dir.path}/src.wav');
    await source.writeAsBytes(raw, flush: true);

    final trimmed = await trimWavFile(
      source,
      startSec: 0.2,
      endSec: 0.7,
    );
    expect(trimmed.durationMs, closeTo(500, 20));
    expect(await trimmed.file.exists(), isTrue);

    final peaks = await computeWavPeaks(trimmed.file, barCount: 16);
    expect(peaks, isNotEmpty);
  });
}
