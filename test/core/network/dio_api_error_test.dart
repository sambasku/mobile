import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/i18n/l10n.dart';
import 'package:sambasku_mobile/core/network/api_error_text.dart';

DioException _error({
  int? status,
  Object? data,
  String? retryAfter,
  DioExceptionType type = DioExceptionType.badResponse,
}) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: type,
    response: status == null
        ? null
        : Response<Object?>(
            requestOptions: options,
            statusCode: status,
            data: data,
            headers: Headers.fromMap({
              if (retryAfter != null) 'retry-after': [retryAfter],
            }),
          ),
  );
}

void main() {
  test('pesan dan kode server menang atas fallback', () {
    final e = _error(
      status: 409,
      data: {'message': ' Sudah ada ', 'error_code': 'DUPLICATE'},
    );
    expect(e.errorText('fallback'), 'Sudah ada');
    expect(e.apiCode, 'DUPLICATE');
  });

  test('body kosong, bukan map, atau salah tipe jatuh ke fallback', () {
    for (final data in <Object?>[
      null,
      '<html>404</html>',
      <String, Object?>{},
      {'message': '  ', 'error_code': ''},
      {'message': 5, 'error_code': 7},
    ]) {
      final e = _error(status: 404, data: data);
      expect(e.errorText('fallback'), 'fallback');
      expect(e.apiCode, isNull);
    }
  });

  test('masalah jaringan punya pesan sendiri', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      expect(_error(type: type).errorText('x'), l10n.commonServerTimeout);
    }
    expect(
      _error(type: DioExceptionType.connectionError).errorText('x'),
      l10n.commonConnectionFailed,
    );
    expect(_error(type: DioExceptionType.cancel).errorText('x'), 'x');
  });

  test('waktu tunggu hanya ditambahkan pada 429 bila diminta', () {
    final data = {'message': 'Terlalu sering.'};
    final limited = _error(status: 429, data: data, retryAfter: '30');
    expect(limited.errorText('x'), 'Terlalu sering.');
    expect(
      limited.errorText('x', withRetryAfter: true),
      'Terlalu sering. Coba lagi dalam 30 detik.',
    );
    expect(
      _error(
        status: 400,
        data: data,
        retryAfter: '30',
      ).errorText('x', withRetryAfter: true),
      'Terlalu sering.',
    );
  });

  test('details per field hanya tampil bila diminta', () {
    final e = _error(
      status: 400,
      data: {
        'message': 'Data tidak valid',
        'details': [
          {'field': 'name', 'message': 'wajib diisi'},
        ],
      },
    );
    expect(e.errorText('x'), 'Data tidak valid');
    expect(e.errorText('x', withDetails: true), contains('wajib diisi'));
  });

  test('statusText memetakan 429, 401, dan 5xx', () {
    expect(_error(status: 429).statusText(), l10n.commonRateLimited);
    expect(_error(status: 429).statusText(rateLimited: 'pelan'), 'pelan');
    expect(
      _error(status: 400, data: {'error_code': 'RATE_LIMITED'}).statusText(),
      l10n.commonRateLimited,
    );
    expect(_error(status: 401).statusText(), l10n.commonSessionExpired);
    expect(_error(status: 503).statusText(), l10n.commonServerError);
    expect(_error(status: 404).statusText(), isNull);
    expect(_error().statusText(), isNull);
  });
}
