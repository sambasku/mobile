import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kGameSoundOn = 'game_sound_on';

/// SFX permainan, dipakai Merangkai dan Tujuman (`assets/sounds/merangkai_*.wav`).
/// Regenerate: `mobile/tool/generate_merangkai_sfx.py`.
///
/// Satu player per suara, dimuat sekali saat halaman game dibuka ([acquire])
/// dan dilepas saat halaman terakhir ditutup ([release]).
abstract final class GameSfx {
  /// `merangkai_step_1..8.wav`: tangga nada naik mengikuti panjang rantai.
  static const _stepCount = 8;
  static const _dir = 'assets/sounds';
  static const _submitAsset = '$_dir/merangkai_submit.wav';
  static const _wordOkAsset = '$_dir/merangkai_word_ok.wav';
  static const _wordMissAsset = '$_dir/merangkai_word_miss.wav';
  static const _winAsset = '$_dir/merangkai_win.wav';
  static const _loseAsset = '$_dir/merangkai_lose.wav';

  static String _stepAsset(int n) => '$_dir/merangkai_step_$n.wav';

  static final Map<String, double> _volumes = {
    for (var n = 1; n <= _stepCount; n++) _stepAsset(n): 0.42,
    _submitAsset: 0.38,
    _wordOkAsset: 0.48,
    _wordMissAsset: 0.32,
    _winAsset: 0.52,
    _loseAsset: 0.42,
  };

  static final Map<String, Future<AudioPlayer?>> _players = {};
  static int _users = 0;

  static final ValueNotifier<bool> _soundOn = ValueNotifier(true);

  /// Pilihan pemain, tersimpan di perangkat. Getaran tidak ikut dimatikan.
  static ValueListenable<bool> get soundOn => _soundOn;

  /// Pengganti pemutaran di test: plugin audio sama sekali tidak disentuh.
  @visibleForTesting
  static void Function(String asset)? debugOnPlay;

  /// Panggil saat halaman game dibuka, pasangkan dengan [release].
  static Future<void> acquire() async {
    _users++;
    try {
      final prefs = await SharedPreferences.getInstance();
      _soundOn.value = prefs.getBool(_kGameSoundOn) ?? true;
    } catch (e, st) {
      debugPrint('GameSfx pref failed: $e\n$st');
    }
    if (_users > 0 && _soundOn.value) _preload();
  }

  static void release() {
    if (_users > 0) _users--;
    if (_users > 0) return;
    final players = _players.values.toList();
    _players.clear();
    for (final player in players) {
      unawaited(player.then(_disposePlayer));
    }
  }

  static Future<void> setSoundOn(bool on) async {
    _soundOn.value = on;
    if (on && _users > 0) _preload();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kGameSoundOn, on);
    } catch (e, st) {
      debugPrint('GameSfx pref failed: $e\n$st');
    }
  }

  /// Huruf ke-[n] (mulai 1): makin panjang makin tinggi nadanya.
  static Future<void> step(int n) => _play(_stepAsset(n.clamp(1, _stepCount)));

  /// Rantai dilepas untuk submit.
  static Future<void> submitRelease() => _play(_submitAsset);

  /// Kata valid dari API.
  static Future<void> success() => _play(_wordOkAsset);

  /// Bukan kata / terlalu pendek.
  static Future<void> miss() => _play(_wordMissAsset);

  static Future<void> win() => _play(_winAsset);

  static Future<void> lose() => _play(_loseAsset);

  static void _preload() {
    if (debugOnPlay != null) return;
    for (final asset in _volumes.keys) {
      unawaited(_playerFor(asset));
    }
  }

  static Future<AudioPlayer?> _playerFor(String asset) =>
      _players.putIfAbsent(asset, () => _load(asset));

  static Future<AudioPlayer?> _load(String asset) async {
    AudioPlayer? player;
    try {
      // SFX pendek tidak perlu merebut fokus audio dari app musik.
      player = AudioPlayer(
        handleAudioSessionActivation: false,
        handleInterruptions: false,
      );
      await player.setVolume(_volumes[asset]!);
      await player.setAudioSource(AudioSource.asset(asset));
      return player;
    } catch (e, st) {
      debugPrint('GameSfx failed ($asset): $e\n$st');
      await _disposePlayer(player);
      return null;
    }
  }

  static Future<void> _disposePlayer(AudioPlayer? player) async {
    try {
      await player?.dispose();
    } catch (e, st) {
      debugPrint('GameSfx dispose failed: $e\n$st');
    }
  }

  static Future<void> _play(String asset) async {
    if (!_soundOn.value) return;
    final fake = debugOnPlay;
    if (fake != null) return fake(asset);
    // Halaman sudah ditutup: jangan memuat player baru yang tidak dilepas.
    if (_users == 0) return;
    final player = await _playerFor(asset);
    if (player == null || _users == 0 || !_soundOn.value) return;
    try {
      await player.seek(Duration.zero);
      unawaited(player.play());
    } catch (e, st) {
      debugPrint('GameSfx failed ($asset): $e\n$st');
    }
  }
}
