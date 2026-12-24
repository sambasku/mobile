import 'dart:io';

import 'package:dio/dio.dart';

import '../../../core/network/api_error_text.dart';
import '../../../core/network/idempotent_retry.dart';
import '../domain/tujuman_models.dart';
import '../domain/tujuman_share_detail.dart';
import '../domain/tujuman_share_id.dart';

class TujumanApi {
  TujumanApi(this._dio);

  final Dio _dio;
  static const _base = '/api/v1/tujuman';

  Future<TujumanPuzzle?> fetchToday() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/today');
      final data = _unwrap(res.data);
      if (data == null) return null;
      return TujumanPuzzle.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<TujumanPuzzle?> fetchPractice() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$_base/practice');
      final data = _unwrap(res.data);
      if (data == null) return null;
      return TujumanPuzzle.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<TujumanGuessResult> submitGuess({
    required String puzzleId,
    required String guess,
    required String guessId,
  }) async {
    try {
      // guess_id sama di tiap percobaan: server membalas hasil pertama.
      final res = await retryIdempotent(
        () => _dio.post<Map<String, dynamic>>(
          '$_base/guess',
          data: {
            'puzzle_id': puzzleId,
            'guess': guess,
            'guess_id': guessId,
          },
        ),
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw TujumanApiException('Respons tebakan tidak lengkap');
      }
      return TujumanGuessResult.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<TujumanShareDetail> fetchShare(String id) async {
    // #512: terima wire feed `tujuman:<ulid>` maupun ULID polos.
    final eventId = tujumanShareEventId(id);
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '$_base/shares/${Uri.encodeComponent(eventId)}',
      );
      final data = _unwrap(res.data);
      if (data == null) {
        throw TujumanApiException('Respons share tidak lengkap');
      }
      return TujumanShareDetail.fromJson(data);
    } on DioException catch (e) {
      throw _fromDio(e);
    }
  }

  Future<void> shareWin({
    required String puzzleId,
    required File file,
    String? caption,
  }) async {
    final trimmedCaption = caption?.trim();
    final form = FormData.fromMap({
      'puzzle_id': puzzleId,
      'file': await MultipartFile.fromFile(
        file.path,
        filename: 'tujuman-grid.png',
      ),
      if (trimmedCaption != null && trimmedCaption.isNotEmpty)
        'caption': trimmedCaption,
    });
    try {
      await _dio.post<Map<String, dynamic>>(
        '$_base/share',
        data: form,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: {Headers.contentTypeHeader: null},
        ),
      );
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

  TujumanApiException _fromDio(DioException e) {
    final data = e.response?.data;
    final code = data is Map ? data['error_code'] as String? : null;
    final fallback = code ?? 'TUJUMAN_REQUEST_FAILED';
    final message = apiErrorText(data, fallback);
    return TujumanApiException(message, code: code);
  }
}