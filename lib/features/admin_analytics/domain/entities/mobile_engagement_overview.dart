/// Ringkasan GA4 mobile dari GET /api/v1/admin/mobile-analytics/overview.
class MobileEngagementOverview {
  const MobileEngagementOverview({
    required this.status,
    required this.activeUsers,
    required this.sessions,
    required this.avgDau,
    required this.avgSessionDurationSec,
    required this.stickiness,
    required this.trend,
  });

  final String status;
  final int activeUsers;
  final int sessions;
  final int avgDau;
  final int avgSessionDurationSec;
  final double stickiness;
  final List<MobileEngagementTrendPoint> trend;
}

class MobileEngagementTrendPoint {
  const MobileEngagementTrendPoint({
    required this.date,
    required this.activeUsers,
    required this.sessions,
  });

  final String date;
  final int activeUsers;
  final int sessions;
}