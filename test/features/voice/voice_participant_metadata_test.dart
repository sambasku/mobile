import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/voice/presentation/voice_participant_metadata.dart';

void main() {
  test('parse and encode roundtrip', () {
    final json = encodeVoiceParticipantMetadata(
      deviceId: 'dev123',
      avatarUrl: 'https://cdn.example/a.webp',
      username: 'budi',
    );
    final parsed = parseVoiceParticipantMetadata(json);
    expect(parsed?.deviceId, 'dev123');
    expect(parsed?.avatarUrl, 'https://cdn.example/a.webp');
    expect(parsed?.username, 'budi');
  });

  test('invalid json returns null', () {
    expect(parseVoiceParticipantMetadata('{'), isNull);
  });
}