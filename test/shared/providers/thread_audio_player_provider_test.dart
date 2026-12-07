import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/shared/providers/thread_audio_player_provider.dart';

void main() {
  test('remapActiveAudioId hanya jika id aktif cocok', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(threadAudioPlayerProvider.notifier);
    notifier.state = const ThreadAudioView(
      activeAudioId: 'chat-local-1',
      playbackState: ThreadAudioPlaybackState.playing,
      position: Duration(seconds: 2),
      duration: Duration(seconds: 10),
    );

    notifier.remapActiveAudioId('chat-local-1', 'chat-server-9');
    expect(
      container.read(threadAudioPlayerProvider).activeAudioId,
      'chat-server-9',
    );
    expect(
      container.read(threadAudioPlayerProvider).position,
      const Duration(seconds: 2),
    );

    notifier.remapActiveAudioId('chat-other', 'chat-x');
    expect(
      container.read(threadAudioPlayerProvider).activeAudioId,
      'chat-server-9',
    );
  });
}