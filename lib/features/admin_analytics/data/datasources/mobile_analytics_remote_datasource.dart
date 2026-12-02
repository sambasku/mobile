import 'package:dio/dio.dart';

import '../../domain/entities/mobile_engagement_overview.dart';
import '../../domain/mobile_engagement_metrics.dart';

int _asInt(Object? raw) {
  if (raw is int) return raw;
  if (raw is num) return raw.toInt();
  if (raw is String) return int.tryParse(raw) ?? 0;
  return 0;
}

Map<String, dynamic> _asMap(Object? raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  return const {};
}

List<Map<String, dynamic>> _asList(Object? raw) {
  if (raw is! List) return const [];
  return [for (final e in raw) _asMap(e)];
}

/// Admin GA4 mobile overview (28 hari default).
class MobileAnalyticsRemoteDatasource {
  MobileAnalyticsRemoteDatasource(this._dio);

  final Dio _dio;

  static const _path = '/api/v1/admin/mobile-analytics/overview';

  Future<MobileEngagementOverview> fetchOverview({String range = '28d'}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      _path,
      queryParameters: {'range': range},
    );
    final body = res.data ?? const <String, dynamic>{};
    final data = _asMap(body['data']);
    final mobile = _asMap(data['mobile']);
    final status = mobile['status']?.toString() ?? 'error';
    final payload = _asMap(mobile['data']);
  if (status != 'ok' || payload.isEmpty) {
      return MobileEngagementOverview(
        status: status,
        activeUsers: 0,
        sessions: 0,
        avgDau: 0,
        avgSessionDurationSec: 0,
        stickiness: 0,
        trend: const [],
      );
    }

    final totals = _asMap(payload['totals']);
    final trendRaw = _asList(payload['trend']);
    final trend = trendRaw
        .map(
          (p) => MobileEngagementTrendPoint(
            date: p['date']?.toString() ?? '',
            activeUsers: _asInt(p['active_users']),
            sessions: _asInt(p['sessions']),
          ),
        )
        .where((p) => p.date.isNotEmpty)
        .toList();

    final activeUsers = _asInt(totals['active_users']);
    final avgDau = avgDauFromTrend(trend);

    return MobileEngagementOverview(
      status: status,
      activeUsers: activeUsers,
      sessions: _asInt(totals['sessions']),
      avgDau: avgDau,
      avgSessionDurationSec: _asInt(totals['avg_session_duration_sec']),
      stickiness: stickinessFrom(avgDau, activeUsers),
      trend: trend,
    );
  }
}