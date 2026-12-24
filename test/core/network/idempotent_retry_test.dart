import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/network/idempotent_retry.dart';

void main() {
  final options = RequestOptions(path: '/x');
  const noDelay = [Duration.zero, Duration.zero];

  DioException offline() => DioException(
    requestOptions: options,
    type: DioExceptionType.connectionError,
  );

  test('kegagalan koneksi diulang sampai berhasil', () async {
    var calls = 0;
    final result = await retryIdempotent(() async {
      if (++calls < 3) throw offline();
      return 'ok';
    }, delays: noDelay);
    expect(result, 'ok');
    expect(calls, 3);
  });

  test('menyerah setelah jatah habis', () async {
    var calls = 0;
    await expectLater(
      retryIdempotent<void>(() async {
        calls++;
        throw offline();
      }, delays: noDelay),
      throwsA(isA<DioException>()),
    );
    expect(calls, 3);
  });

  test('jawaban aplikasi tidak diulang', () async {
    var calls = 0;
    await expectLater(
      retryIdempotent<void>(() async {
        calls++;
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 429,
            data: {'success': false, 'error_code': 'RATE_LIMITED'},
          ),
        );
      }, delays: noDelay),
      throwsA(isA<DioException>()),
    );
    expect(calls, 1);
  });
}
