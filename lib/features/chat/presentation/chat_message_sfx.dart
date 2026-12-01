import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// SFX singkat saat pesan chat baru (hanya dipicu dari [ChatPage]).
abstract final class ChatMessageSfx {
  static const _asset = 'assets/sounds/chat_message_in.wav';
  /// Rendah supaya tidak bentrok bel ping / voice SFX.
  static const _volume = 0.22;

  static AudioPlayer? _player;
  static Future<void>? _chain;

  static Future<void> playIncoming() {
    final next = () async {
      await _chain;
      try {
        final player = _player ??= AudioPlayer();
        await player.stop();
        await player.setVolume(_volume);
        await player.setAudioSource(AudioSource.asset(_asset));
        await player.seek(Duration.zero);
        unawaited(player.play());
      } catch (e, st) {
        debugPrint('ChatMessageSfx failed: $e\n$st');
      }
    }();
    _chain = next;
    return next;
  }
}