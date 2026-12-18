import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../core/network/network_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../utils/image_sheet_drawer.dart';

/// Unggah gambar inline untuk editor Markdown.
///
/// Mendukung dua jalur:
/// - `POST /api/v1/images?purpose=<purpose>` (butuh login; modul eksplorasi +
///   `encyclopedia` / `jinye` / `bekesah` / dll. terdaftar di server).
/// - Endpoint `/images` khusus modul (mis. `/api/v1/place-contributions/images`)
///   untuk form usulan yang boleh anonim.
class AppMarkdownImageUploader {
  AppMarkdownImageUploader(this._dio, this._l10n);

  final Dio _dio;
  final AppLocalizations _l10n;

  Future<String> upload(
    File file, {
    required String purpose,
    String? uploadPath,
  }) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.uri.pathSegments.last,
      ),
    });
    try {
      final res = await _dio.post<dynamic>(
        uploadPath ?? '/api/v1/images',
        queryParameters: uploadPath == null ? {'purpose': purpose} : null,
        data: form,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          headers: {Headers.contentTypeHeader: null},
        ),
      );
      final root = res.data;
      final data = root is Map && root['data'] is Map
          ? root['data'] as Map
          : root is Map
          ? root
          : null;
      final url = data?['url'];
      if (url is! String || url.isEmpty) {
        throw AppMarkdownUploadException(_l10n.mdEditorUploadFailed);
      }
      return url;
    } on DioException catch (e) {
      final payload = e.response?.data;
      if (payload is Map) {
        final message = payload['message'];
        throw AppMarkdownUploadException(
          message is String && message.isNotEmpty
              ? message
              : _l10n.mdEditorUploadFailed,
          code: payload['error_code'] as String?,
        );
      }
      throw AppMarkdownUploadException(_l10n.mdEditorUploadFailed);
    }
  }

  /// Bangun callback picker + uploader siap pakai untuk [MarkdownEditorPage].
  MarkdownPickAndUploadImage buildPickAndUpload({
    required String purpose,
    String? uploadPath,
  }) {
    return (
      BuildContext context, {
      required ValueChanged<bool> onUploadingChanged,
      required ValueChanged<String> onUploaded,
      required ValueChanged<Object> onError,
    }) {
      showImageSheetDrawer(
        context,
        filePicker: false,
        mediaExplorerPicker: false,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
        onPicked: (file) async {
          onUploadingChanged(true);
          try {
            final url = await upload(
              file,
              purpose: purpose,
              uploadPath: uploadPath,
            );
            onUploaded(url);
          } catch (error) {
            onError(error);
          } finally {
            onUploadingChanged(false);
          }
        },
      );
    };
  }
}

class AppMarkdownUploadException implements Exception {
  AppMarkdownUploadException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => message;
}

final appMarkdownImageUploaderProvider =
    Provider.family<AppMarkdownImageUploader, AppLocalizations>(
      (ref, l10n) => AppMarkdownImageUploader(ref.watch(dioProvider), l10n),
    );
