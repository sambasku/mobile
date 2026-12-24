import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/models/api_response.dart';
import '../../domain/entities/verifier_application.dart';
import '../../domain/failures/verifier_application_failure.dart';
import '../../domain/repositories/verifier_application_repository.dart';
import '../datasources/verifier_application_remote_datasource.dart';
import '../models/verifier_application_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

class VerifierApplicationRepositoryImpl
    implements VerifierApplicationRepository {
  VerifierApplicationRepositoryImpl(this._remote);

  final VerifierApplicationRemoteDatasource _remote;

  @override
  Future<Either<VerifierApplicationFailure, VerifierApplication?>>
  getMine() async {
    try {
      final response = await _remote.getMine();
      if (response.success == false || response.data == null) {
        if (response.errorCode == 'VERIFIER_APPLICATION_NOT_FOUND') {
          return Either.right(null);
        }
        return Either.left(
          VerifierApplicationFailure(
            response.message ?? l10n.verifierApplicationLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(_map(response.data!));
    } on DioException catch (error) {
      final failure = _mapDio(error);
      if (failure.isNotFound) return Either.right(null);
      return Either.left(failure);
    } catch (error, stack) {
      return Either.left(
        VerifierApplicationFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  @override
  Future<Either<VerifierApplicationFailure, VerifierApplication>> submit({
    required String phone,
    required String address,
    required String fullName,
    required List<SocialLink> socialLinks,
    required String dialect,
    required String? dialectNote,
    required String reason,
    required SocialScreenshot? photo,
  }) {
    return _mutate(
      () => _remote.submit(
        _toRequest(
          phone,
          address,
          fullName,
          socialLinks,
          dialect,
          dialectNote,
          reason,
          photo,
        ),
      ),
    );
  }

  @override
  Future<Either<VerifierApplicationFailure, VerifierApplication>> resubmit({
    required String phone,
    required String address,
    required String fullName,
    required List<SocialLink> socialLinks,
    required String dialect,
    required String? dialectNote,
    required String reason,
    required SocialScreenshot? photo,
  }) {
    return _mutate(
      () => _remote.resubmit(
        _toRequest(
          phone,
          address,
          fullName,
          socialLinks,
          dialect,
          dialectNote,
          reason,
          photo,
        ),
      ),
    );
  }

  Future<Either<VerifierApplicationFailure, VerifierApplication>> _mutate(
    Future<ApiResponse<VerifierApplicationDto>> Function() call,
  ) async {
    try {
      final response = await call();
      if (response.success == false || response.data == null) {
        return Either.left(
          VerifierApplicationFailure(
            response.message ?? l10n.verifierApplicationSendFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(_map(response.data!));
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        VerifierApplicationFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  SubmitVerifierApplicationRequestDto _toRequest(
    String phone,
    String address,
    String fullName,
    List<SocialLink> socialLinks,
    String dialect,
    String? dialectNote,
    String reason,
    SocialScreenshot? photo,
  ) => SubmitVerifierApplicationRequestDto(
    phone: phone,
    address: address,
    fullName: fullName,
    dialect: dialect,
    dialectNote: dialectNote,
    reason: reason,
    photo: photo == null
        ? null
        : SocialScreenshotDto(
            url: photo.url,
            providerFileId: photo.providerFileId,
          ),
    socialLinks: socialLinks
        .map(
          (l) => SocialLinkDto(
            platform: l.platform,
            username: l.username,
            screenshot: SocialScreenshotDto(
              url: l.screenshot.url,
              providerFileId: l.screenshot.providerFileId,
            ),
          ),
        )
        .toList(),
  );

  VerifierApplication _map(VerifierApplicationDto dto) => VerifierApplication(
    id: dto.id,
    status: dto.status,
    phone: dto.phone,
    address: dto.address,
    fullName: dto.fullName,
    socialLinks: dto.socialLinks
        .map(
          (l) => SocialLink(
            platform: l.platform,
            username: l.username,
            screenshot: SocialScreenshot(
              url: l.screenshot.url,
              providerFileId: l.screenshot.providerFileId,
            ),
          ),
        )
        .toList(),
    dialect: dto.dialect,
    dialectNote: dto.dialectNote,
    reason: dto.reason,
    photo: dto.photo == null
        ? null
        : SocialScreenshot(
            url: dto.photo!.url,
            providerFileId: dto.photo!.providerFileId,
          ),
    adminComment: dto.adminComment,
    reviewedAt: dto.reviewedAt,
    createdAt: dto.createdAt,
    updatedAt: dto.updatedAt,
  );

  VerifierApplicationFailure _mapDio(DioException error) {
    final code = error.apiCode;
    return VerifierApplicationFailure(
      code == 'VERIFIER_APPLICATION_NOT_FOUND'
          ? l10n.verifierApplicationNotFound
          : error.errorText(error.statusText() ?? l10n.commonGenericError),
      errorCode: code,
    );
  }
}
