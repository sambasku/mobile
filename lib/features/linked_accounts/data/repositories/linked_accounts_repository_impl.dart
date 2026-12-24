import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../domain/failures/linked_accounts_failure.dart';
import '../../domain/repositories/linked_accounts_repository.dart';
import '../datasources/linked_accounts_remote_datasource.dart';
import '../models/auth_providers_dto.dart';
import '../models/github_link_request_dto.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';

class LinkedAccountsRepositoryImpl implements LinkedAccountsRepository {
  LinkedAccountsRepositoryImpl(this._remote);

  final LinkedAccountsRemoteDatasource _remote;

  @override
  Future<Either<LinkedAccountsFailure, LinkedAccountsStatus>>
  getLinkStatus() async {
    try {
      final response = await _remote.listProviders();
      if (response.success == false || response.data == null) {
        return Either.left(
          LinkedAccountsFailure(
            response.message ?? l10n.linkedAccountsLoadFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      final providers = response.data!.providers;
      String? linkedAtFor(String name) =>
          providers.where((p) => p.provider == name).firstOrNull?.linkedAt;
      return Either.right(
        LinkedAccountsStatus(
          googleLinked: providers.any((p) => p.provider == 'google'),
          githubLinked: providers.any((p) => p.provider == 'github'),
          googleLinkedAt: linkedAtFor('google'),
          githubLinkedAt: linkedAtFor('github'),
          hasPassword: response.data!.hasPassword,
        ),
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        LinkedAccountsFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  @override
  Future<Either<LinkedAccountsFailure, void>> linkGoogle(String idToken) async {
    try {
      final response = await _remote.linkGoogle(
        GoogleLinkRequestDto(idToken: idToken),
      );
      if (response.success == false) {
        return Either.left(
          LinkedAccountsFailure(
            response.message ?? l10n.linkedAccountsLinkFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(null);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        LinkedAccountsFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  @override
  Future<Either<LinkedAccountsFailure, String>> unlinkGoogle() async {
    try {
      final response = await _remote.unlinkGoogle();
      if (response.success == false) {
        return Either.left(
          LinkedAccountsFailure(
            response.message ?? l10n.linkedAccountsUnlinkFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(
        response.data?.message ?? l10n.linkedAccountsUnlinkSuccess,
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        LinkedAccountsFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  @override
  Future<Either<LinkedAccountsFailure, void>> linkGithub({
    required String code,
    required String redirectUri,
    String? codeVerifier,
  }) async {
    try {
      final response = await _remote.linkGithub(
        GithubLinkRequestDto(
          code: code,
          redirectUri: redirectUri,
          codeVerifier: codeVerifier,
        ),
      );
      if (response.success == false) {
        return Either.left(
          LinkedAccountsFailure(
            response.message ?? l10n.linkedAccountsLinkFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(null);
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        LinkedAccountsFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  @override
  Future<Either<LinkedAccountsFailure, String>> unlinkGithub() async {
    try {
      final response = await _remote.unlinkGithub();
      if (response.success == false) {
        return Either.left(
          LinkedAccountsFailure(
            response.message ?? l10n.linkedAccountsUnlinkFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return Either.right(
        response.data?.message ?? l10n.linkedAccountsUnlinkSuccess,
      );
    } on DioException catch (error) {
      return Either.left(_mapDio(error));
    } catch (error, stack) {
      return Either.left(
        LinkedAccountsFailure(unexpectedErrorText(error, stack)),
      );
    }
  }

  LinkedAccountsFailure _mapDio(DioException error) => LinkedAccountsFailure(
    error.errorText(l10n.commonGenericError),
    errorCode: error.apiCode,
  );
}
