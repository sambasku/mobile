import 'package:dio/dio.dart';

class AppEngagementRemoteDatasource {
  AppEngagementRemoteDatasource(this._dio);

  final Dio _dio;

  static const _path = '/api/v1/app-engagement/sessions';

  Future<void> postSession(Map<String, dynamic> body) async {
    await _dio.post<Map<String, dynamic>>(_path, data: body);
  }
}