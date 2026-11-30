import 'dart:math' as math;

/// Peak waveform deterministik dari [seed] (audioId / url).
///
/// Amplop alami (tepi lebih rendah, tengah lebih hidup) supaya siluet
/// mirip voice note, tanpa data amplitude file.
List<double> seededAudioPeaks(String seed, {int count = 56}) {
  final s = seed.trim().isEmpty ? 'audio' : seed.trim();
  var hash = 2166136261;
  for (final unit in s.codeUnits) {
    hash ^= unit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  final rng = math.Random(hash);
  return List<double>.generate(count, (i) {
    final t = count <= 1 ? 0.5 : i / (count - 1);
    // Bell lembut di tengah + noise kecil.
    final envelope = math.sin(math.pi * t);
    final noise = 0.55 + rng.nextDouble() * 0.45;
    return (0.14 + envelope * 0.78 * noise).clamp(0.12, 1.0);
  });
}
