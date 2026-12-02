import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';

void main() {
  test('isReady bila available_at null', () {
    const s = JinyeCreateQuotaStatus(cooldownSeconds: 300);
    expect(s.isReady, isTrue);
    expect(s.remaining, Duration.zero);
  });

  test('remaining dari available_at di masa depan', () {
    final at = DateTime.now().toUtc().add(const Duration(seconds: 90));
    final s = JinyeCreateQuotaStatus(
      cooldownSeconds: 300,
      availableAt: at.toIso8601String(),
    );
    expect(s.isReady, isFalse);
    expect(s.remaining.inSeconds, inInclusiveRange(85, 90));
  });
}