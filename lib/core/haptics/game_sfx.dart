import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// SFX permainan, dipakai Merangkai dan Tujuman (`assets/sounds/merangkai_*.wav`). Regenerate: `mobile/tool/generate_merangkai_sfx.py`.
abstract final class GameSfx {
  /// `merangkai_step_1..8.wav`: tangga nada naik mengikuti panjang rantai.
  static const _stepCount = 8;
  static const _submitAsset = 'assets/sounds/merangkai_submit.wav';
  static const _wordOkAsset = 'assets/sounds/merangkai_word_ok.wav';
  static const _wordMissAsset = 'assets/sounds/merangkai_word_miss.wav';
  static const _winAsset = 'assets/sounds/merangkai_win.wav';

  static const _tapVolume = 0.42;
  static const _submitVolume = 0.38;
  static const _successVolume = 0.48;
  static const _failVolume = 0.32;
  static const _winVolume = 0.52;

  static AudioPlayer? _player;
  static Future<void>? _chain;

  /// Huruf ke-[n] (mulai 1): makin panjang makin tinggi nadanya.
  static Future<void> step(int n) => _play(
    'assets/sounds/merangkai_step_${n.clamp(1, _stepCount)}.wav',
    _tapVolume,
  );

  /// Rantai dilepas untuk submit.
  static Future<void> submitRelease() => _play(_submitAsset, _submitVolume);

  /// Kata valid dari API.
  static Future<void> success() => _play(_wordOkAsset, _successVolume);

  /// Bukan kata / terlalu pendek.
  static Future<void> miss() => _play(_wordMissAsset, _failVolume);

  static Future<void> win() => _play(_winAsset, _winVolume);

  static Future<void> _play(String asset, double volume) {
    final next = () async {
      await _chain;
      try {
        final player = _player ??= AudioPlayer();
        await player.stop();
        await player.setVolume(volume);
        await player.setAudioSource(AudioSource.asset(asset));
        await player.seek(Duration.zero);
        unawaited(player.play());
      } catch (e, st) {
        debugPrint('GameSfx failed ($asset): $e\n$st');
      }
    }();
    _chain = next;
    return next;
  }
}