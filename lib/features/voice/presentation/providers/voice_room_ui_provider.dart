import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Strip voice compact vs expand (baris avatar scroll penuh).
final voiceRoomUiExpandedProvider =
    NotifierProvider<VoiceRoomUiExpandedNotifier, bool>(
  VoiceRoomUiExpandedNotifier.new,
);

class VoiceRoomUiExpandedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;

  void expand() => state = true;

  void collapse() => state = false;
}