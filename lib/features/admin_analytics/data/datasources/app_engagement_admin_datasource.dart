import 'package:dio/dio.dart';

class AppEngagementTopUserRow {
  const AppEngagementTopUserRow({
    required this.username,
    required this.sessionCount,
    required this.activeDays,
  });

  final String username;
  final int sessionCount;
  final int activeDays;

  factory AppEngagementTopUserRow.fromJson(Map<String, dynamic> json) {
    return AppEngagementTopUserRow(
      username: json['username'] as String,
      sessionCount: (json['session_count'] as num).toInt(),
      activeDays: (json['active_days'] as num).toInt(),
    );
  }
}

class AppEngagementAdminDatasource {
  AppEngagementAdminDatasource(this._dio);

  final Dio _dio;

  Future<List<AppEngagementTopUserRow>> fetchTopUsers({
    int days = 28,
    int limit = 10,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/v1/admin/app-engagement/top-users',
      queryParameters: {
        'days': days,
        'sort': 'sessions',
        'limit': limit,
      },
    );
    final data = res.data?['data'] as Map<String, dynamic>? ?? {};
    final users = (data['users'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return users.map(AppEngagementTopUserRow.fromJson).toList();
  }
}