import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';
import '../../domain/failures/delete_account_failure.dart';
import '../../domain/repositories/delete_account_repository.dart';
import '../datasources/delete_account_remote_datasource.dart';
import '../models/delete_account_request_dto.dart';

class DeleteAccountRepositoryImpl implements DeleteAccountRepository {
  DeleteAccountRepositoryImpl(this._remoteDatasource);

  final DeleteAccountRemoteDatasource _remoteDatasource;

  @override
  Future<Either<DeleteAccountFailure, String>> deleteAccount({
    String? password,
    required String confirmation,
    String? appleAuthorizationCode,
  }) async {
    try {
      final trimmed = password?.trim();
      final response = await _remoteDatasource.deleteAccount(
        DeleteAccountRequestDto(
          password: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
          confirmation: confirmation,
          appleAuthorizationCode: appleAuthorizationCode,
        ),
      );
      return Either.right(
        response.data?.message ?? 'Akun dan data pribadi berhasil dihapus.',
      );
    } on DioException catch (error) {
      return Either.left(
        DeleteAccountFailure(
          error.errorText(l10n.commonGenericError),
          errorCode: error.apiCode,
        ),
      );
    } catch (error, stack) {
      return Either.left(
        DeleteAccountFailure(unexpectedErrorText(error, stack)),
      );
    }
  }
}
