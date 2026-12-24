import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/api_error_text.dart';
import '../../domain/failures/change_password_failure.dart';
import '../../domain/repositories/change_password_repository.dart';
import '../datasources/change_password_remote_datasource.dart';
import '../models/change_password_request_dto.dart';

class ChangePasswordRepositoryImpl implements ChangePasswordRepository {
  ChangePasswordRepositoryImpl(this._remoteDatasource);

  final ChangePasswordRemoteDatasource _remoteDatasource;

  @override
  Future<Either<ChangePasswordFailure, String>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await _remoteDatasource.changePassword(
        ChangePasswordRequestDto(
          oldPassword: oldPassword,
          newPassword: newPassword,
          confirmPassword: confirmPassword,
        ),
      );
      return Either.right(
        response.data?.message ??
            'Password berhasil diubah. Silakan login kembali.',
      );
    } on DioException catch (error) {
      return Either.left(
        ChangePasswordFailure(
          error.errorText(l10n.commonGenericError),
          errorCode: error.apiCode,
        ),
      );
    } catch (error, stack) {
      return Either.left(
        ChangePasswordFailure(unexpectedErrorText(error, stack)),
      );
    }
  }
}
