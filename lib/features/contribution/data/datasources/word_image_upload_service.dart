import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/failures/contribution_failure.dart';
import '../models/create_word_image_dto.dart';
import 'image_remote_datasource.dart';
import '../../../../shared/upload/imagekit_uploader.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

/// Upload gambar kata kontributor ke ImageKit staging (`/words`).
/// Setelah admin approve, API mempromosikan ke GitHub publik.
/// 503 IMAGE_UPLOAD_UNAVAILABLE → Left (UI sembunyikan field).
class WordImageUploadService {
  WordImageUploadService(this._remote, this._uploader);

  final ImageRemoteDatasource _remote;
  final ImageKitUploader _uploader;

  static const stagingFolder = '/words';

  Future<Either<ContributionFailure, CreateWordImageDto>> uploadFile(
    File file, {
    bool isPrimary = false,
    String? altText,
  }) async {
    try {
      final tokenRes = await _remote.getUploadToken(folder: stagingFolder);
      if (tokenRes.success == false || tokenRes.data == null) {
        return Either.left(
          ContributionFailure(
            tokenRes.message ?? l10n.contributeUploadTokenFailed,
            errorCode: tokenRes.errorCode,
          ),
        );
      }

      final uploaded = await _uploader.upload(
        file: file,
        creds: tokenRes.data!,
        folder: stagingFolder,
      );

      return Either.right(
        CreateWordImageDto(
          url: uploaded.url,
          providerFileId: uploaded.fileId,
          provider: 'imagekit',
          altText: altText,
          isPrimary: isPrimary,
        ),
      );
    } on DioException catch (e) {
      final code = e.apiCode;
      if (code == 'IMAGE_UPLOAD_UNAVAILABLE' ||
          code == 'PUBLIC_IMAGE_UPLOAD_UNAVAILABLE' ||
          e.response?.statusCode == 503) {
        return Either.left(
          ContributionFailure(
            e.apiMessage ?? l10n.contributeStorageUnavailable,
            errorCode: 'IMAGE_UPLOAD_UNAVAILABLE',
          ),
        );
      }
      return Either.left(
        ContributionFailure(
          e.errorText(l10n.contributeImageUploadFailed),
          errorCode: code,
        ),
      );
    } catch (_) {
      return Either.left(ContributionFailure(l10n.contributeImageUploadFailed));
    }
  }
}
