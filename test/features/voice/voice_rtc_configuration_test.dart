import 'package:flutter_test/flutter_test.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:sambasku_mobile/features/voice/data/voice_repository.dart';
import 'package:sambasku_mobile/features/voice/data/voice_rtc_configuration.dart';

void main() {
  test('buildVoiceRtcConfiguration: relay-only + satu RTCIceServer per URL', () {
    const turn = TurnCredentials(
      urls: [
        'turn:turn.example.com:3478?transport=udp',
        'turns:turn.example.com:5349?transport=tcp',
      ],
      username: '1796734355:abc',
      credential: 'secret',
      ttl: 86400,
      expiryEpoch: 1796734355,
    );

    final rtc = buildVoiceRtcConfiguration(turn);
    expect(rtc.iceTransportPolicy, RTCIceTransportPolicy.relay);
    expect(rtc.iceServers, hasLength(2));
    expect(rtc.iceServers!.first.urls, ['turn:turn.example.com:3478?transport=udp']);
    expect(rtc.iceServers!.first.username, turn.username);
    expect(rtc.iceServers!.last.urls, ['turns:turn.example.com:5349?transport=tcp']);
  });
}