import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/voice/presentation/voice_presence_gate.dart';

void main() {
  group('shouldReportVoiceLeft', () {
    test('false bila belum announce joined', () {
      expect(shouldReportVoiceLeft(presenceAnnounced: false), isFalse);
    });

    test('true bila sudah announce joined', () {
      expect(shouldReportVoiceLeft(presenceAnnounced: true), isTrue);
    });
  });
}