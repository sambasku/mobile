import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/admin_analytics/domain/entities/mobile_engagement_overview.dart';
import 'package:sambasku_mobile/features/admin_analytics/domain/mobile_engagement_metrics.dart';

void main() {
  test('avgDauFromTrend', () {
    expect(avgDauFromTrend(const []), 0);
    final trend = [
      const MobileEngagementTrendPoint(
        date: '2026-01-01',
        activeUsers: 10,
        sessions: 0,
      ),
      const MobileEngagementTrendPoint(
        date: '2026-01-02',
        activeUsers: 20,
        sessions: 0,
      ),
    ];
    expect(avgDauFromTrend(trend), 15);
  });

  test('stickiness and duration format', () {
    expect(stickinessFrom(50, 500), closeTo(0.1, 0.001));
    expect(formatDurationId(90), '1 m 30 d');
    expect(formatStickinessId(0.123), '12.3%');
  });
}