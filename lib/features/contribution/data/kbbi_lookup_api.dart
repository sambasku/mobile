import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../domain/entities/kbbi_suggestion.dart';

/// Jawaban 200 yang tidak bisa dipakai. [serverMessage] null = bentuk respons
/// tidak dikenal.
class KbbiLookupException implements Exception {
  const KbbiLookupException([this.serverMessage]);

  final String? serverMessage;
}

/// Pencarian definisi KBBI lewat API kita.
class KbbiLookupApi {
  const KbbiLookupApi(this._dio);

  final Dio _dio;

  Future<List<KbbiSuggestion>> lookup(String lemma) async {
    final resp = await _dio.get<dynamic>(
      '/api/v1/lemma-definitions/lookup',
      queryParameters: <String, dynamic>{'lemma': lemma},
    );
    final body = resp.data;
    if (body is! Map<String, dynamic>) throw const KbbiLookupException();
    if (body['success'] != true) {
      final message = body['message']?.toString() ?? '';
      throw KbbiLookupException(message.isEmpty ? null : message);
    }
    final payload = body['data'];
    if (payload is! Map<String, dynamic>) throw const KbbiLookupException();
    final suggestions = payload['suggestions'];
    return [
      if (suggestions is List)
        for (final raw in suggestions.whereType<Map<String, dynamic>>())
          if (raw['definition']?.toString().trim() case final definition?
              when definition.isNotEmpty)
            KbbiSuggestion(
              id: raw['id']?.toString() ?? '',
              lemma: raw['lemma']?.toString() ?? lemma,
              homonymIndex: (raw['homonym_index'] as num?)?.toInt() ?? 1,
              senseIndex: (raw['sense_index'] as num?)?.toInt() ?? 1,
              definition: definition,
              wordClassCode: raw['word_class_code']?.toString(),
              wordClassLabel: raw['word_class_label']?.toString(),
            ),
    ];
  }
}

final kbbiLookupApiProvider = Provider<KbbiLookupApi>(
  (ref) => KbbiLookupApi(ref.watch(dioProvider)),
);
