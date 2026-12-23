import 'package:dio/dio.dart';

import '../../../core/network/api_error_text.dart';
import '../../../core/network/idempotent_retry.dart';
import '../domain/hex_grid.dart';
import '../domain/merangkai_models.dart';

class MerangkaiApi {
  MerangkaiApi(this._dio);

  final Dio _dio;
  static const _base = '/api/v1/merangkai';

  Future<MerangkaiSession> startSession(MerangkaiPlayMode mode) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/sessions',
        data: {'mode': merangkaiModeWire(mode)},
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw MerangkaiApiException('MERANGKAI_BAD_RESPONSE');
      }
      return MerangkaiSession.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<MerangkaiSession> fetchSession(String sessionId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/sessions/${Uri.encodeComponent(sessionId)}',
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw MerangkaiApiException('MERANGKAI_BAD_RESPONSE');
      }
      return MerangkaiSession.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<MerangkaiSubmitResult> submit({
    required String sessionId,
    required String submitId,
    required List<HexCoord> path,
  }) async {
    try {
      // submit_id sama di tiap percobaan: server membalas hasil pertama.
      final res = await retryIdempotent(
        () => _dio.post<Map<String, dynamic>>(
          '$_base/sessions/${Uri.encodeComponent(sessionId)}/submit',
          data: {
            'submit_id': submitId,
            'cells': path.map((c) => [c.r, c.c]).toList(),
          },
        ),
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw MerangkaiApiException('MERANGKAI_BAD_RESPONSE');
      }
      return MerangkaiSubmitResult.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<MerangkaiDailyLeaderboard> fetchDailyLeaderboard({
    String? date,
    int limit = 25,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/leaderboard/daily',
        queryParameters: {
          'limit': limit,
          ...? (date != null ? {'date': date} : null),
        },
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw MerangkaiApiException('MERANGKAI_BAD_RESPONSE');
      }
      return MerangkaiDailyLeaderboard.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Map<String, dynamic>? _unwrap(Map<String, dynamic>? body) {
    if (body == null) return null;
    final data = body['data'];
    if (data is Map<String, dynamic>) return data;
    return null;
  }

  MerangkaiApiException _fromDio(DioException e) {
    final data = e.response?.data;
    final code = data is Map ? data['error_code'] as String? : null;
    return MerangkaiApiException(
      code ?? 'MERANGKAI_REQUEST_FAILED',
      apiErrorText(data, code ?? 'MERANGKAI_REQUEST_FAILED'),
    );
  }
}

class MerangkaiApiException implements Exception {
  MerangkaiApiException(this.errorCode, [this.debugMessage]);

  final String errorCode;
  final String? debugMessage;

  @override
  String toString() => debugMessage ?? errorCode;
}