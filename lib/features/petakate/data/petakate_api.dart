import 'package:dio/dio.dart';

import '../../../core/network/api_error_text.dart';
import '../domain/petakate_models.dart';

class PetakateApi {
  PetakateApi(this._dio);

  final Dio _dio;
  static const _base = '/api/v1/petakate';

  Future<PetakatePuzzle?> fetchToday() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/today');
      final data = _unwrap(res.data);
      if (data == null) return null;
      return PetakatePuzzle.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<PetakatePuzzle?> fetchPractice() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/practice');
      final data = _unwrap(res.data);
      if (data == null) return null;
      return PetakatePuzzle.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<PetakateGuessResult> submitGuess({
    required String puzzleId,
    required String guess,
    required String guessId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '$_base/guess',
        data: {
          'puzzle_id': puzzleId,
          'guess': guess,
          'guess_id': guessId,
        },
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw PetakateApiException('Respons tebakan tidak lengkap');
      }
      return PetakateGuessResult.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Map<String, dynamic>? _unwrap(dynamic raw) {
    if (raw is! Map) return null;
    final data = raw['data'];
    if (data == null) return null;
    if (data is! Map) return null;
    return Map<String, dynamic>.from(data);
  }

  PetakateApiException _fromDio(DioException e) {
    final data = e.response?.data;
    final code = data is Map ? data['error_code'] as String? : null;
    final fallback = code ?? 'PETAKATE_REQUEST_FAILED';
    final message = apiErrorText(data, fallback);
    return PetakateApiException(message, code: code);
  }
}