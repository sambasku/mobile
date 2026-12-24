import 'dart:developer' as developer;

import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/i18n/l10n.dart';
import '../domain/ports/apple_sign_in_port.dart';

class AppleSignInAdapter implements AppleSignInPort {
  @override
  Future<AppleSignInCredential?> authenticate() async {
    if (!await SignInWithApple.isAvailable()) {
      throw StateError(l10n.authAppleUnavailable);
    }

    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final token = credential.identityToken?.trim() ?? '';
      if (token.isEmpty) {
        throw StateError(l10n.authAppleFailed);
      }

      return AppleSignInCredential(
        identityToken: token,
        givenName: credential.givenName?.trim(),
        familyName: credential.familyName?.trim(),
      );
    } on SignInWithAppleAuthorizationException catch (error, stack) {
      developer.log(
        'SignInWithAppleAuthorizationException code=${error.code}',
        name: 'auth.apple',
        error: error,
        stackTrace: stack,
      );
      if (error.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      throw StateError(l10n.authAppleFailed);
    } catch (error, stack) {
      developer.log('Apple sign-in gagal', name: 'auth.apple', error: error, stackTrace: stack);
      rethrow;
    }
  }

  @override
  Future<String?> requestAuthorizationCode() async {
    if (!await SignInWithApple.isAvailable()) {
      throw StateError(l10n.authAppleUnavailable);
    }
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email],
      );
      final code = credential.authorizationCode.trim();
      if (code.isEmpty) throw StateError(l10n.authAppleFailed);
      return code;
    } on SignInWithAppleException catch (error, stack) {
      if (error is SignInWithAppleAuthorizationException &&
          error.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      developer.log(
        'Konfirmasi ulang Apple gagal',
        name: 'auth.apple',
        error: error,
        stackTrace: stack,
      );
      throw StateError(l10n.authAppleFailed);
    }
  }
}
