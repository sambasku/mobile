import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../i18n/l10n.dart';
import '../network/api_error_text.dart';
import '../services/crashlytics_service.dart';

/// Teks aman untuk error yang tidak dikenali. Tidak pernah memuat teks
/// exception mentah.
///
/// Tidak mencatat apa pun, jadi aman dipanggil di `build`.
String safeErrorText(Object error, {String? fallback}) {
  final text = fallback ?? l10n.commonGenericError;
  return switch (error) {
    DioException() => error.errorText(text),
    TimeoutException() => l10n.commonServerTimeout,
    SocketException() => l10n.commonConnectionFailed,
    _ => text,
  };
}

/// Untuk `catch (error, stack)` terakhir: catat ke Crashlytics, lalu
/// kembalikan [safeErrorText]. Masalah jaringan tidak dicatat karena wajar.
String unexpectedErrorText(Object error, StackTrace stack, {String? fallback}) {
  if (error is! DioException &&
      error is! TimeoutException &&
      error is! SocketException) {
    if (kDebugMode) debugPrint('Error tak terduga: $error\n$stack');
    unawaited(CrashlyticsService.instance.recordError(error, stack));
  }
  return safeErrorText(error, fallback: fallback);
}
