import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../domain/suggest_edit_feedback.dart';

typedef LemmaHit = ({String id, String lemma, String? sense});

/// Usulan perubahan kata. Error diteruskan sebagai [DioException] karena
/// pemanggil memetakan `details` ke field formulir.
class SuggestEditApi {
  const SuggestEditApi(this._dio);

  final Dio _dio;

  /// Kirim usulan. Mengembalikan status usulan dari server.
  Future<String?> submit({
    required String wordId,
    required Map<String, dynamic> proposedChanges,
    required String reasonCode,
    String? reasonText,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/v1/words/$wordId/suggest-edit',
      data: {
        'proposed_changes': proposedChanges,
        'reason_code': reasonCode,
        if (reasonText != null && reasonText.isNotEmpty)
          'reason_text': reasonText,
      },
    );
    return suggestEditStatusFromResponse(res.data);
  }

  /// Tambah contoh kalimat. True bila langsung terbit tanpa antrean tinjauan.
  Future<bool> addExample({
    required String meaningId,
    required String sourceLanguageId,
    required String sentence,
    String? targetLanguageId,
    String? translation,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/v1/meanings/$meaningId/examples',
      data: {
        'source_language_id': sourceLanguageId,
        'source_sentence': sentence,
        if (targetLanguageId != null) ...{
          'target_language_id': targetLanguageId,
          'target_sentence': translation,
        },
      },
    );
    final data = res.data?['data'];
    return data is Map && data['status'] == 'published';
  }

  /// Cari lemma untuk relasi/varian. Baris tanpa lemma dibuang.
  Future<List<LemmaHit>> searchLemmas(String query, {int limit = 12}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/v1/words/search',
      queryParameters: {'q': query, 'limit': limit},
    );
    final data = res.data?['data'];
    final hits = <LemmaHit>[];
    for (final item in data is List ? data : const <Object?>[]) {
      if (item is! Map) continue;
      final lemma = item['lemma']?.toString().trim() ?? '';
      if (lemma.isEmpty) continue;
      hits.add((
        id: item['id']?.toString() ?? lemma,
        lemma: lemma,
        sense:
            item['sense']?.toString() ??
            item['definition']?.toString() ??
            item['matched_translation']?.toString(),
      ));
    }
    return hits;
  }
}

final suggestEditApiProvider = Provider<SuggestEditApi>(
  (ref) => SuggestEditApi(ref.watch(dioProvider)),
);
