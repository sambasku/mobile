import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejanjang_lok/bejanjang_lok_ticket.dart';

class _Stub extends Interceptor {
  _Stub(this.status, this.body);
  final int status;
  final Object? body;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    handler.resolve(
      Response<Map<String, dynamic>>(
        requestOptions: options,
        statusCode: status,
        data: body is Map<String, dynamic> ? body as Map<String, dynamic> : null,
      ),
    );
  }
}

void main() {
  Dio dioWith(int status, Object? body) {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example'));
    dio.interceptors.add(_Stub(status, body));
    return dio;
  }

  test('tiket sah dibaca dari data', () async {
    String? auth;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          auth = options.headers['Authorization'] as String?;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'success': true,
                'data': {
                  'ticket': 'abc',
                  'relay_url': 'wss://relay.example',
                  'expires_in': 60,
                },
              },
            ),
          );
        },
      ),
    );
    final got = await BejanjangLokTicket.fetch(dio: dio, accessToken: 'sesi');
    expect(auth, 'Bearer sesi');
    expect(got.ticket, 'abc');
    expect(got.relayUrl, 'wss://relay.example');
  });

  test('token kosong tidak mengirim Authorization', () async {
    String? auth = 'belum';
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          auth = options.headers['Authorization'] as String?;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'data': {'ticket': 'abc', 'relay_url': 'wss://relay.example'},
              },
            ),
          );
        },
      ),
    );
    await BejanjangLokTicket.fetch(dio: dio, accessToken: '');
    expect(auth, isNull);
  });

  test('tiket kosong jadi offline', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {
        'data': {'ticket': '', 'relay_url': 'wss://relay.example'},
      }),
    );
    expect(got.ticket, '');
  });

  test('respons rusak jadi offline', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {'success': true, 'data': {}}),
    );
    expect(got.ticket, '');
    expect(got.relayUrl, '');
  });

  test('body bukan peta jadi offline', () async {
    final got = await BejanjangLokTicket.fetch(dio: dioWith(200, null));
    expect(got.ticket, '');
  });

  test('relay bukan string tetap bawa tiket', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {
        'data': {'ticket': 'abc', 'relay_url': 1},
      }),
    );
    expect(got.ticket, 'abc');
    expect(got.relayUrl, '');
  });

  test('relay bukan wss ditolak', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {
        'data': {'ticket': 'abc', 'relay_url': 'https://jahat.example'},
      }),
    );
    expect(got.ticket, 'abc');
    expect(got.relayUrl, '');
  });

  test('relay lokal ws diterima', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {
        'data': {'ticket': 'abc', 'relay_url': 'ws://127.0.0.1:8787'},
      }),
    );
    expect(got.relayUrl, 'ws://127.0.0.1:8787');
  });

  test('relay localhost ws diterima', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {
        'data': {'ticket': 'abc', 'relay_url': 'ws://localhost:8787'},
      }),
    );
    expect(got.relayUrl, 'ws://localhost:8787');
  });

  test('tiket terlalu panjang jadi offline', () async {
    final got = await BejanjangLokTicket.fetch(
      dio: dioWith(200, {
        'data': {'ticket': 'a' * 2049, 'relay_url': 'wss://relay.example'},
      }),
    );
    expect(got.ticket, '');
  });

  test('gagal jaringan jadi offline', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(requestOptions: options, type: DioExceptionType.connectionError),
          );
        },
      ),
    );
    final got = await BejanjangLokTicket.fetch(dio: dio);
    expect(got.ticket, '');
  });
}
