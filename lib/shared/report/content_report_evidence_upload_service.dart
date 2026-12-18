import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../features/contribution/data/datasources/imagekit_uploader.dart';
import '../../features/contribution/data/models/upload_credentials_dto.dart';
import '../widgets/attachment_images_field.dart';
import 'content_report_api.dart';

class ContentReportEvidenceUploadService {
  ContentReportEvidenceUploadService(this._api, {ImageKitUploader? uploader})
    : _uploader = uploader ?? ImageKitUploader();

  final ContentReportApi _api;
  final ImageKitUploader _uploader;

  Future<Either<AttachmentUploadFailure, AttachmentUploadedImage>> upload(
    File file, {
    required bool isPrimary,
  }) async {
    try {
      final creds = await _api.getUploadToken();
      final uploaded = await _uploader.upload(
        file: file,
        creds: UploadCredentialsDto(
          token: creds.token,
          signature: creds.signature,
          expire: creds.expire,
          publicKey: creds.publicKey,
          uploadEndpoint: creds.uploadEndpoint,
        ),
        folder: '/content-reports',
      );
      return Right(
        AttachmentUploadedImage(
          url: uploaded.url,
          providerFileId: uploaded.fileId,
          isPrimary: isPrimary,
        ),
      );
    } on ContentReportFailure catch (e) {
      return Left(AttachmentUploadFailure(e.message));
    } catch (_) {
      return Left(AttachmentUploadFailure('Gagal mengunggah gambar'));
    }
  }
}

final contentReportEvidenceUploadServiceProvider = Provider(
  (ref) => ContentReportEvidenceUploadService(
    ref.watch(contentReportApiProvider),
  ),
);