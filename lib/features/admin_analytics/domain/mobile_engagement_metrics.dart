import 'entities/mobile_engagement_overview.dart';

int avgDauFromTrend(List<MobileEngagementTrendPoint> trend) {
  if (trend.isEmpty) return 0;
  final sum = trend.fold<int>(0, (a, p) => a + p.activeUsers);
  return (sum / trend.length).round();
}

double stickinessFrom(int avgDau, int rangeActiveUsers) {
  if (rangeActiveUsers <= 0) return 0;
  return avgDau / rangeActiveUsers;
}

String formatDurationId(int sec) {
  if (sec <= 0) return '—';
  if (sec < 60) return '$sec d';
  final m = sec ~/ 60;
  final r = sec % 60;
  if (m < 60) return r > 0 ? '$m m $r d' : '$m m';
  final h = m ~/ 60;
  final rm = m % 60;
  return rm > 0 ? '$h j $rm m' : '$h j';
}

String formatStickinessId(double ratio) {
  if (ratio <= 0) return '—';
  return '${(ratio * 100).toStringAsFixed(1)}%';
}