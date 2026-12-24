import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';

class WordViewApi {
  const WordViewApi(this._dio);

  final Dio _dio;

  /// `POST /words/:id/view?src=search` - view + sinyal dicari (dedupe harian
  /// di server). Detail kata mengirim view biasa lagi; itu no-op karena dedupe.
  Future<void> recordSearchHit(String wordId) => _dio.post<dynamic>(
    '/api/v1/words/${Uri.encodeComponent(wordId)}/view',
    queryParameters: {'src': 'search'},
    options: Options(sendTimeout: const Duration(seconds: 5)),
  );
}

final wordViewApiProvider = Provider<WordViewApi>(
  (ref) => WordViewApi(ref.watch(dioProvider)),
);
