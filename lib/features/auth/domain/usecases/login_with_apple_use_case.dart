import 'dart:async';
import 'dart:developer' as developer;

import 'package:fpdart/fpdart.dart';

import '../entities/auth_session.dart';
import '../failures/auth_failure.dart';
import '../ports/apple_sign_in_port.dart';
import '../repositories/auth_repository.dart';

class LoginWithAppleUseCase {
  final AuthRepository _repository;
  final AppleSignInPort _signIn;
  final Duration authTimeout;

  const LoginWithAppleUseCase(
    this._repository,
    this._signIn, {
    this.authTimeout = const Duration(seconds: 90),
  });

  Future<Either<AuthFailure, AuthSession>> call({
    List<({String documentType, String documentVersion})>? consents,
  }) async {
    try {
      final credential = await _signIn
          .authenticate()
          .timeout(authTimeout, onTimeout: () => null);
      if (credential == null) {
        return Either.left(
          const AuthFailure(
            'Masuk dibatalkan.',
            errorCode: AuthFailure.appleSignInCanceled,
          ),
        );
      }
      if (credential.identityToken.trim().isEmpty) {
        return Either.left(
          const AuthFailure(
            'Tidak bisa masuk dengan Apple.',
            errorCode: 'INVALID_APPLE_TOKEN',
          ),
        );
      }
      return await _repository.loginWithApple(
        identityToken: credential.identityToken,
        givenName: credential.givenName,
        familyName: credential.familyName,
        consents: consents,
      );
    } catch (error, stack) {
      developer.log(
        'loginWithApple gagal',
        name: 'auth',
        error: error,
        stackTrace: stack,
      );
      return Either.left(
        AuthFailure(
          error.toString().replaceFirst('StateError: ', ''),
          errorCode: 'APPLE_AUTH_UNAVAILABLE',
        ),
      );
    }
  }
}