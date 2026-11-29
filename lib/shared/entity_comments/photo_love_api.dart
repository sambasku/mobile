import 'package:dio/dio.dart';

class PhotoLoveState {
  const PhotoLoveState({required this.count, required this.lovedByMe});

  final int count;
  final bool lovedByMe;

  PhotoLoveState copyWith({int? count, bool? lovedByMe}) => PhotoLoveState(
        count: count ?? this.count,
        lovedByMe: lovedByMe ?? this.lovedByMe,
      );
}

/// Client love foto: path `/api/v1/photos/:kind/:ref/love`.
class PhotoLoveApi {
  PhotoLoveApi(this._dio);

  final Dio _dio;

  String _photoPath(String photoKey) =>
      photoKey.split('/').map(Uri.encodeComponent).join('/');

  Future<PhotoLoveState> getLove(String photoKey) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/v1/photos/${_photoPath(photoKey)}/love',
    );
    return _parseState(res.data?['data'] as Map<String, dynamic>?);
  }

  Future<PhotoLoveState> putLove(String photoKey) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/api/v1/photos/${_photoPath(photoKey)}/love',
    );
    return _parseState(res.data?['data'] as Map<String, dynamic>?);
  }

  Future<PhotoLoveState> deleteLove(String photoKey) async {
    final res = await _dio.delete<Map<String, dynamic>>(
      '/api/v1/photos/${_photoPath(photoKey)}/love',
    );
    return _parseState(res.data?['data'] as Map<String, dynamic>?);
  }

  /// Batch counts. [photoKeys] = `kind/ref`. Mengelompokkan per kind.
  Future<Map<String, PhotoLoveState>> loveCounts(List<String> photoKeys) async {
    final byKind = <String, List<String>>{};
    for (final key in photoKeys) {
      final parts = key.split('/');
      if (parts.length < 2) continue;
      final kind = parts.first;
      final ref = parts.sublist(1).join('/');
      (byKind[kind] ??= []).add(ref);
    }
    final out = <String, PhotoLoveState>{};
    for (final entry in byKind.entries) {
      final refs = entry.value.toSet().toList();
      if (refs.isEmpty) continue;
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/v1/photos/love-counts',
        queryParameters: {
          'kind': entry.key,
          'refs': refs.join(','),
        },
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? {};
      final counts = (data['counts'] as Map?)?.cast<String, dynamic>() ?? {};
      final loved =
          (data['loved_by_me'] as Map?)?.cast<String, dynamic>() ?? {};
      for (final ref in refs) {
        out['${entry.key}/$ref'] = PhotoLoveState(
          count: (counts[ref] as num?)?.toInt() ?? 0,
          lovedByMe: loved[ref] == true,
        );
      }
    }
    return out;
  }

  PhotoLoveState _parseState(Map<String, dynamic>? data) {
    return PhotoLoveState(
      count: (data?['count'] as num?)?.toInt() ?? 0,
      lovedByMe: data?['loved_by_me'] == true,
    );
  }
}
