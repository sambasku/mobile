import 'package:dio/dio.dart';

import '../i18n/l10n.dart';

/// Pesan dari envelope API. `details` didahulukan supaya field yang ditolak
/// (misalnya `word_type`) terlihat, bukan hanya kalimat umum.
String apiErrorText(Object? data, String fallback) {
  if (data is! Map) return fallback;
  final details = data['details'];
  if (details is List) {
    final lines = <String>[];
    for (final raw in details) {
      if (raw is! Map) continue;
      final field = raw['field']?.toString().trim() ?? '';
      final message = raw['message']?.toString().trim() ?? '';
      if (message.isEmpty) continue;
      lines.add(field.isEmpty ? message : '$field: $message');
    }
    if (lines.isNotEmpty) return lines.join('\n');
  }
  final message = data['message']?.toString().trim() ?? '';
  if (message.isNotEmpty) return message;
  return fallback;
}

/// Satu-satunya cara membaca error API dari [DioException].
///
/// Urutan pesan: pesan server, lalu masalah jaringan, lalu fallback pemanggil.
/// Jangan membaca `response?.data['message']` langsung di repository atau UI.
extension DioApiError on DioException {
  Map<Object?, Object?>? get _envelope {
    final data = response?.data;
    return data is Map ? data : null;
  }

  /// `message` dari server. Null bila tidak ada atau kosong.
  String? get apiMessage => _text(_envelope?['message']);

  /// `error_code` dari server. Null bila tidak ada atau kosong.
  String? get apiCode => _text(_envelope?['error_code']);

  /// Server terlalu lama atau tidak terjangkau. Null untuk error lain.
  String? get networkText => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => l10n.commonServerTimeout,
    DioExceptionType.connectionError => l10n.commonConnectionFailed,
    _ => null,
  };

  /// Pesan umum menurut status: 429, 401, dan 5xx. Null untuk status lain.
  String? statusText({String? rateLimited}) {
    final status = response?.statusCode;
    if (status == 429 || apiCode == 'RATE_LIMITED') {
      return rateLimited ?? l10n.commonRateLimited;
    }
    if (status == 401) return l10n.commonSessionExpired;
    if (status != null && status >= 500) return l10n.commonServerError;
    return null;
  }

  /// Pesan siap tampil.
  ///
  /// [withRetryAfter] menambahkan sisa waktu tunggu dari header `retry-after`
  /// pada status 429. [withDetails] mendahulukan `details` per field, untuk
  /// formulir yang perlu menunjukkan isian mana yang ditolak.
  String errorText(
    String fallback, {
    bool withRetryAfter = false,
    bool withDetails = false,
  }) {
    final server = withDetails
        ? _text(apiErrorText(response?.data, ''))
        : apiMessage;
    final message = server ?? networkText ?? fallback;
    if (!withRetryAfter || response?.statusCode != 429) return message;
    final retry = _text(response?.headers.value('retry-after'));
    return retry == null ? message : l10n.commonRetryAfter(message, retry);
  }
}

String? _text(Object? value) {
  final text = value is String ? value.trim() : '';
  return text.isEmpty ? null : text;
}
