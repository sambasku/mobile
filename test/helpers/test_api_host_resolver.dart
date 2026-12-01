import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:sambasku_mobile/core/network/failover/api_host_resolver.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/services/app_engagement_coordinator.dart';
import 'package:sambasku_mobile/features/app_engagement/data/datasources/app_engagement_remote_datasource.dart';
import 'package:sambasku_mobile/features/app_engagement/presentation/providers/app_engagement_providers.dart';

/// Respon JSON kosong sinkron - Dio tanpa `HttpClientAdapter` kustom
/// men-schedule Timer connect di fake-async hingga teardown test gagal.
class _ImmediateJsonAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      '{"data":{}}',
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }
}

Dio createTestStubDio() {
  return Dio(
    BaseOptions(
      baseUrl: 'https://test.api',
      connectTimeout: Duration.zero,
      receiveTimeout: Duration.zero,
    ),
  )..httpClientAdapter = _ImmediateJsonAdapter();
}

/// Override semua request HTTP di harness integrasi `App`.
final testStubDioProviderOverride =
    dioProvider.overrideWithValue(createTestStubDio());

/// Widget test tidak lewat `main()`; [App] mem-watch provider yang membangun
/// Dio via [ApiHostResolver.activeHost]. Panggil sekali di `setUpAll` sebelum
/// `pumpWidget(const App())`.
void ensureTestApiHostResolver() {
  ApiHostResolver.instance.configure(
    primaryHost: 'https://test.api',
    fallbackHosts: const [],
  );
}

/// [App] mem-watch [appEngagementCoordinatorProvider]; attach memicu flush HTTP
/// yang meninggalkan Timer Dio di fake-async. Pakai di `ProviderScope.overrides`.
final noopAppEngagementCoordinatorOverride =
    appEngagementCoordinatorProvider.overrideWith((ref) {
  return AppEngagementCoordinator(
    datasource: AppEngagementRemoteDatasource(createTestStubDio()),
  );
});