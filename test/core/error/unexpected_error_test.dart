import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/error/unexpected_error.dart';
import 'package:sambasku_mobile/core/i18n/l10n.dart';
import 'package:sambasku_mobile/core/services/crashlytics_service.dart';

class _FakeCrashlytics implements CrashlyticsService {
  final recorded = <Object>[];

  @override
  Future<void> init() async {}

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) async => recorded.add(error);
}

void main() {
  late _FakeCrashlytics crashlytics;

  setUp(() => CrashlyticsService.debugReset(crashlytics = _FakeCrashlytics()));
  tearDown(CrashlyticsService.debugReset);

  test('error tak terduga dicatat dan teks mentahnya disembunyikan', () {
    const error = FormatException('Unexpected character at <html>');
    expect(
      unexpectedErrorText(error, StackTrace.empty),
      l10n.commonGenericError,
    );
    expect(
      unexpectedErrorText(error, StackTrace.empty, fallback: 'Gagal memuat'),
      'Gagal memuat',
    );
    expect(crashlytics.recorded, [error, error]);
  });

  test('masalah jaringan punya pesan sendiri dan tidak dicatat', () {
    final dio = DioException.connectionError(
      requestOptions: RequestOptions(path: '/x'),
      reason: 'raw',
    );
    final cases = <Object, String>{
      dio: l10n.commonConnectionFailed,
      const SocketException('raw'): l10n.commonConnectionFailed,
      TimeoutException('raw'): l10n.commonServerTimeout,
    };
    cases.forEach((error, text) {
      expect(unexpectedErrorText(error, StackTrace.empty), text);
    });
    expect(crashlytics.recorded, isEmpty);
  });

  test('safeErrorText tidak mencatat', () {
    expect(safeErrorText(StateError('raw')), l10n.commonGenericError);
    expect(crashlytics.recorded, isEmpty);
  });
}
