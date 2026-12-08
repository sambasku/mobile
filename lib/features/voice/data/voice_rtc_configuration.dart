import 'package:livekit_client/livekit_client.dart';

import 'voice_repository.dart';

/// RTC untuk homelab LiveKit: wajib TURN + relay-only supaya tidak stuck di
/// kandidat host/LAN yang tidak routable dari jaringan mobile.
RTCConfiguration buildVoiceRtcConfiguration(TurnCredentials turn) {
  final servers = <RTCIceServer>[];

  for (final url in turn.urls) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) continue;
    servers.add(
      RTCIceServer(
        urls: [trimmed],
        username: turn.username,
        credential: turn.credential,
      ),
    );
  }

  if (servers.isEmpty) {
    servers.add(
      RTCIceServer(
        urls: turn.urls,
        username: turn.username,
        credential: turn.credential,
      ),
    );
  }

  return RTCConfiguration(
    iceServers: servers,
    iceTransportPolicy: RTCIceTransportPolicy.relay,
    iceCandidatePoolSize: 2,
  );
}