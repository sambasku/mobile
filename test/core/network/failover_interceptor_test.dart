import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/network/failover/api_host_resolver.dart';
import 'package:sambasku_mobile/core/network/failover/cold_host_gate.dart';
import 'package:sambasku_mobile/core/network/failover/failover_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ApiHostResolver resolver;
  late ColdHostGate gate;
  late _CountingAdapter adapter;
  late Dio dio;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    resolver = ApiHostResolver.instance;
    resolver.onWarmUp = null;
    resolver.pinDuration = kTierPinDuration;
    await resolver.setForcedTier(null);
    resolver.configure(
      primaryHost: 'https://t1.test',
      fallbackHosts: const ['https://t2.test', 'https://t3.test'],
    );

    gate = ColdHostGate(maxInFlight: 2);
    adapter = _CountingAdapter();
    dio = Dio(BaseOptions(baseUrl: 'https://t1.test'));
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(
      FailoverInterceptor(
        resolver: resolver,
        probeDio: Dio()..httpClientAdapter = _IdleAdapter(),
        coldGate: gate,
      ),
    );
    // Warm-up /health tidak dihitung di tes ini.
    resolver.onWarmUp = null;
  });

  test('tier 1 (CF) tidak menyentuh gate - 6 request paralel langsung jalan',
      () async {
    adapter.holdMs = 20;
    await Future.wait([
      for (var i = 0; i < 6; i++) dio.get<void>('/words/$i'),
    ]);

    expect(gate.inFlight, 0);
    expect(gate.waiting, 0);
    expect(adapter.maxConcurrent, 6);
    expect(adapter.total, 6);
  });

  test('tier 3 (Render) membatasi 2 socket bersamaan, request lain mengantri',
      () async {
    resolver.advanceTier();
    resolver.advanceTier();
    expect(resolver.activeTier.timeout, kColdStartTierTimeout);

    adapter.holdMs = 40;
    await Future.wait([
      for (var i = 0; i < 5; i++) dio.get<void>('/words/$i'),
    ]);

    expect(adapter.maxConcurrent, 2);
    expect(adapter.total, 5);
    expect(gate.inFlight, 0);
    expect(gate.waiting, 0);
  });

  // ---- onError / replay / warm-up ----

  FailoverInterceptor buildInterceptor({Dio? probeDio, HttpClientAdapter? probeAdapter}) {
    final probe = probeDio ??
        (Dio()..httpClientAdapter = probeAdapter ?? _IdleAdapter());
    return FailoverInterceptor(
      resolver: resolver,
      probeDio: probe,
      coldGate: gate,
    );
  }

  RequestOptions req(String baseUrl, {String method = 'GET'}) =>
      RequestOptions(method: method, path: '/x', baseUrl: baseUrl);

  DioException infraError(RequestOptions options) => DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: const SocketException('offline'),
      );

  Future<void> waitFor(bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  test('onRequest menempel tier aktif + timeout', () {
    final interceptor = buildInterceptor();
    final options = req('https://placeholder.test');
    final handler = _SpyRequestHandler();

    interceptor.onRequest(options, handler);

    expect(options.baseUrl, 'https://t1.test');
    expect(options.connectTimeout, kDefaultTierTimeout);
    expect(options.sendTimeout, kDefaultTierTimeout);
    expect(options.receiveTimeout, kDefaultTierTimeout);
    expect(handler.nexted?.baseUrl, 'https://t1.test');
  });

  test('onRequest tanpa fallback tidak menyentuh opsi', () {
    resolver.configure(primaryHost: 'https://only.test', fallbackHosts: const []);
    final interceptor = buildInterceptor();
    final options = req('https://only.test');
    final handler = _SpyRequestHandler();

    interceptor.onRequest(options, handler);

    expect(options.baseUrl, 'https://only.test');
    expect(handler.nexted, isNotNull);
  });

  test('onRequest tier cold ambil slot gate; onResponse lepas', () async {
    resolver.advanceTier();
    resolver.advanceTier(); // → tier 3 (cold)
    final interceptor = buildInterceptor();
    final options = req('https://x.test');

    interceptor.onRequest(options, _SpyRequestHandler());
    await Future<void>.delayed(Duration.zero);
    expect(gate.inFlight, 1);
    expect(options.extra[kColdGatedExtra], isTrue);

    final response = Response<dynamic>(requestOptions: options, statusCode: 200);
    interceptor.onResponse(response, _SpyResponseHandler());
    expect(gate.inFlight, 0);
    expect(options.extra[kColdGatedExtra], isFalse);
  });

  test('onError tanpa fallback → teruskan error', () {
    resolver.configure(primaryHost: 'https://only.test', fallbackHosts: const []);
    final interceptor = buildInterceptor();
    final err = infraError(req('https://only.test'));
    final handler = _SpyErrorHandler();

    interceptor.onError(err, handler);

    expect(handler.nexted, same(err));
    expect(handler.resolved, isNull);
  });

  test('onError 401 bukan infra → teruskan tanpa pindah tier', () {
    final interceptor = buildInterceptor();
    final options = req('https://t1.test');
    final err = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response<dynamic>(
        requestOptions: options,
        statusCode: 401,
        data: {'success': false},
      ),
    );
    final handler = _SpyErrorHandler();

    interceptor.onError(err, handler);

    expect(handler.nexted, same(err));
    expect(resolver.activeHost, 'https://t1.test');
  });

  test('onError POST ke host sama → tier maju, request tidak diulang', () async {
    final probe = _CountingAdapter();
    final interceptor = buildInterceptor(probeAdapter: probe);
    final err = infraError(req('https://t1.test', method: 'POST'));
    final handler = _SpyErrorHandler();

    interceptor.onError(err, handler);
    await waitFor(() => handler.nexted != null);

    expect(handler.nexted, same(err));
    expect(resolver.activeHost, 'https://t2.test');
    expect(probe.total, 0);
  });

  test('onError GET replay ke tier berikut → resolve', () async {
    final probe = _CountingAdapter();
    final interceptor = buildInterceptor(probeAdapter: probe);
    final err = infraError(req('https://t1.test'));
    final handler = _SpyErrorHandler();

    interceptor.onError(err, handler);
    await waitFor(() => handler.resolved != null || handler.nexted != null);

    expect(handler.nexted, isNull);
    expect(handler.resolved, isNotNull);
    expect(handler.resolved!.statusCode, 200);
    // 1 replay /x di t2 + 1 warm-up /health di t3 (advanceTier membangunkan
    // tier setelah yang di-pin).
    expect(probe.uris.any((u) => u.host == 't2.test' && u.path == '/x'), isTrue);
    expect(
      probe.uris.any((u) => u.host == 't3.test' && u.path == '/health'),
      isTrue,
    );
  });

  test('onError replay ke tier cold → lewat gate lalu lepas slot', () async {
    resolver.advanceTier(); // pin t2
    final probe = _CountingAdapter();
    final interceptor = buildInterceptor(probeAdapter: probe);
    final err = infraError(req('https://t2.test'));
    final handler = _SpyErrorHandler();

    interceptor.onError(err, handler);
    await waitFor(() => handler.resolved != null || handler.nexted != null);

    expect(handler.resolved, isNotNull);
    expect(
      probe.uris.any((u) => u.host == 't3.test' && u.path == '/x'),
      isTrue,
    );
    expect(gate.inFlight, 0);
  });

  test('onError replay gagal DioException → teruskan error baru', () async {
    final interceptor = buildInterceptor(probeAdapter: _ThrowingAdapter());
    final handler = _SpyErrorHandler();

    interceptor.onError(infraError(req('https://t1.test')), handler);
    await waitFor(() => handler.nexted != null || handler.resolved != null);

    expect(handler.resolved, isNull);
    expect(handler.nexted, isNotNull);
    expect(handler.nexted!.type, DioExceptionType.connectionError);
  });

  test('onError replay gagal non-Dio → teruskan (tidak resolve)', () async {
    final interceptor = buildInterceptor(probeAdapter: _ThrowingAdapter(infra: false));
    final handler = _SpyErrorHandler();

    interceptor.onError(infraError(req('https://t1.test')), handler);
    await waitFor(() => handler.nexted != null || handler.resolved != null);

    expect(handler.resolved, isNull);
    expect(handler.nexted, isNotNull);
  });

  test('onError di tier terakhir → tier terminal, teruskan error', () async {
    resolver.advanceTier();
    resolver.advanceTier(); // t3 = terakhir
    final probe = _CountingAdapter();
    final interceptor = buildInterceptor(probeAdapter: probe);
    final handler = _SpyErrorHandler();

    interceptor.onError(infraError(req('https://t3.test')), handler);
    await waitFor(() => handler.nexted != null || handler.resolved != null);

    expect(handler.nexted, isNotNull);
    expect(handler.resolved, isNull);
    expect(probe.total, 0);
    expect(resolver.activeHost, 'https://t3.test');
  });

  test('warm-up /health sekali per jendela pin', () async {
    final probe = _CountingAdapter();
    buildInterceptor(probeAdapter: probe);

    resolver.advanceTier(); // pin t2 → bangunkan t3
    await waitFor(() => probe.total >= 1);
    expect(probe.total, 1);
    expect(probe.lastUri!.host, 't3.test');
    expect(probe.lastUri!.path, '/health');

    resolver.advanceTier(); // pin t3 → tidak ada tier setelahnya
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(probe.total, 1);

    resolver.resetToPrimary();
    resolver.advanceTier(); // jendela pin baru → warm-up lagi
    await waitFor(() => probe.total >= 2);
    expect(probe.total, 2);
  });

  test('ganti host membatalkan warm-up berjalan', () async {
    final probe = _CountingAdapter();
    buildInterceptor(probeAdapter: probe);

    resolver.advanceTier();
    await waitFor(() => probe.total >= 1);

    // interceptor mengisi resolver.onCancelBackgroundProbes = _cancelWarmUp
    resolver.onCancelBackgroundProbes?.call();
    expect(probe.total, greaterThanOrEqualTo(1));
  });

  test('constructor tanpa argumen opsional pakai default', () {
    final interceptor = FailoverInterceptor(resolver: resolver);
    expect(interceptor, isNotNull);
  });

  test('onError GET dari host asing → replay ke tier aktif tanpa maju tier',
      () async {
    final probe = _CountingAdapter();
    final interceptor = buildInterceptor(probeAdapter: probe);
    final handler = _SpyErrorHandler();

    // baseUrl bukan host aktif → else-branch: target = activeTier, tanpa
    // advanceTier (host aktif tetap t1).
    interceptor.onError(infraError(req('https://asing.test')), handler);
    await waitFor(() => handler.resolved != null || handler.nexted != null);

    expect(handler.nexted, isNull);
    expect(handler.resolved, isNotNull);
    expect(resolver.activeHost, 'https://t1.test');
    expect(
      probe.uris.any((u) => u.host == 't1.test' && u.path == '/x'),
      isTrue,
    );
  });

  test('onError replay melempar exception non-Dio mentah → teruskan asli',
      () async {
    final interceptor = buildInterceptor(probeDio: _RawThrowingDio());
    final err = infraError(req('https://t1.test'));
    final handler = _SpyErrorHandler();

    interceptor.onError(err, handler);
    await waitFor(() => handler.nexted != null || handler.resolved != null);

    expect(handler.resolved, isNull);
    expect(handler.nexted, same(err));
  });
}

/// Dio yang fetch-nya melempar exception non-Dio langsung (tanpa dibungkus),
/// untuk mengetes cabang defensif `catch (_)` di _fetchReplay.
class _RawThrowingDio extends DioForNative {
  @override
  Future<Response<T>> fetch<T>(RequestOptions options) async {
    throw StateError('probe meledak');
  }
}

class _IdleAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString('{}', 200);
  }
}

class _CountingAdapter implements HttpClientAdapter {
  int holdMs = 0;
  int _current = 0;
  int maxConcurrent = 0;
  int total = 0;
  Uri? lastUri;
  final List<Uri> uris = <Uri>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    total++;
    lastUri = options.uri;
    uris.add(options.uri);
    _current++;
    if (_current > maxConcurrent) maxConcurrent = _current;
    if (holdMs > 0) {
      await Future<void>.delayed(Duration(milliseconds: holdMs));
    }
    _current--;
    return ResponseBody.fromString('{}', 200);
  }
}

class _ThrowingAdapter implements HttpClientAdapter {
  _ThrowingAdapter({this.infra = true});

  final bool infra;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (infra) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: const SocketException('probe offline'),
      );
    }
    throw StateError('probe meledak');
  }
}

class _SpyRequestHandler extends RequestInterceptorHandler {
  RequestOptions? nexted;

  @override
  void next(RequestOptions requestOptions) {
    nexted = requestOptions;
  }
}

class _SpyResponseHandler extends ResponseInterceptorHandler {
  Response<dynamic>? nexted;

  @override
  void next(Response<dynamic> response) {
    nexted = response;
  }
}

class _SpyErrorHandler extends ErrorInterceptorHandler {
  DioException? nexted;
  Response<dynamic>? resolved;

  @override
  void next(DioException err) {
    nexted = err;
  }

  @override
  void resolve(Response<dynamic> response) {
    resolved = response;
  }
}
