import 'dart:io';

import 'package:dio/dio.dart';

/// Unggah foto privat Cloudinary untuk silsilah online.
class BejelujorMediaUploadApi {
  BejelujorMediaUploadApi(this._dio);

  final Dio _dio;

  Future<BejelujorMediaUploadResult> upload({
    required String treeId,
    required String mediaId,
    required File file,
  }) async {
    final name = file.path.toLowerCase().endsWith('.png')
        ? 'foto.png'
        : file.path.toLowerCase().endsWith('.webp')
        ? 'foto.webp'
        : 'foto.jpg';
    final res = await _dio.post<Map<String, dynamic>>(
      '/api/v1/bejelujor/trees/$treeId/media/$mediaId/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: name),
      }),
      options: Options(
        contentType: Headers.multipartFormDataContentType,
        headers: {Headers.contentTypeHeader: null},
      ),
    );
    final data = res.data?['data'];
    if (data is! Map) {
      throw StateError('respons unggah media kosong');
    }
    return BejelujorMediaUploadResult(
      publicId: data['public_id']!.toString(),
      bytes: (data['bytes'] as num?)?.toInt(),
      width: (data['width'] as num?)?.toInt(),
      height: (data['height'] as num?)?.toInt(),
      format: data['format']?.toString(),
      downloadUrl: data['download_url']?.toString(),
    );
  }
}

class BejelujorMediaUploadResult {
  const BejelujorMediaUploadResult({
    required this.publicId,
    this.bytes,
    this.width,
    this.height,
    this.format,
    this.downloadUrl,
  });

  final String publicId;
  final int? bytes;
  final int? width;
  final int? height;
  final String? format;
  final String? downloadUrl;
}
