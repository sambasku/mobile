import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/cache/cache_providers.dart';
import 'package:sambasku_mobile/core/cache/response_cache_store_impl.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/shared/reference/reference_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gagal sekali, lalu berhasil.
class _FlakyAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (++calls == 1) {
      throw DioException.connectionError(requestOptions: options, reason: 'x');
    }
    return ResponseBody.fromString(
      '{"data":[{"id":"l1","code":"SBS","name":"Sambas"}]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('kegagalan tidak menempel, hasil sukses disimpan', () async {
    SharedPreferences.setMockInitialValues({});
    final adapter = _FlakyAdapter();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        dioProvider.overrideWithValue(Dio()..httpClientAdapter = adapter),
        responseCacheStoreProvider.overrideWithValue(ResponseCacheStoreImpl()),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(referenceLanguagesProvider.future),
      throwsA(isA<DioException>()),
    );
    await container.pump();

    final items = await container.read(referenceLanguagesProvider.future);
    expect(referenceLanguageId(items, 'SBS'), 'l1');
    await container.pump();
    await container.read(referenceLanguagesProvider.future);
    expect(adapter.calls, 2);
  });
}
