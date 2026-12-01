import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/response_cache_store.dart';
import '../../../../core/network/auth_token_storage.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/failures/auth_failure.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/apple_login_request_dto.dart';
import '../models/facebook_login_request_dto.dart';
import '../models/github_login_request_dto.dart';
import '../models/google_login_request_dto.dart';
import '../models/login_request_dto.dart';
import '../models/login_response_dto.dart';
import '../models/logout_request_dto.dart';
import '../models/register_request_dto.dart';
import '../models/resend_otp_request_dto.dart';
import '../models/reset_password_dto.dart';
import '../models/verify_email_request_dto.dart';
import '../../../../core/i18n/l10n.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(
    this._remoteDatasource,
    this._tokenStorage, {
    this._responseCache,
  });

  final AuthRemoteDatasource _remoteDatasource;
  final AuthTokenStorage _tokenStorage;
  final ResponseCacheStore? _responseCache;

  @override
  Future<Either<AuthFailure, void>> register({
    required String name,
    required String email,
    String? phone,
    required String password,
    required String confirmPassword,
    required List<({String documentType, String documentVersion})> consents,
  }) async {
    try {
      final response = await _remoteDatasource.register(
        RegisterRequestDto(
          name: name,
          email: email,
          phone: phone,
          password: password,
          confirmPassword: confirmPassword,
          clientId: 'sambasku-mobile',
          consents: consents
              .map(
                (c) => LegalConsentDto(
                  documentType: c.documentType,
                  documentVersion: c.documentVersion,
                ),
              )
              .toList(),
        ),
      );

      if (response.success == true && response.data != null) {
        return Either.right(null);
      }
      return Either.left(
        AuthFailure(
          response.message ?? l10n.authRegisterFailed,
          errorCode: response.errorCode,
        ),
      );
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthSession>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _remoteDatasource.login(
        LoginRequestDto(identifier: email, password: password),
      );

      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authLoginFailed,
            errorCode: response.errorCode,
          ),
        );
      }

      return await _persistSession(payload);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithGoogle({
    required String idToken,
    List<({String documentType, String documentVersion})>? consents,
  }) async {
    try {
      final response = await _remoteDatasource.loginWithGoogle(
        GoogleLoginRequestDto(
          idToken: idToken,
          consents: _toConsentDtos(consents),
        ),
      );
      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authGoogleFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return await _persistSession(payload);
    } on DioException catch (error) {
      // ponytail: 1x retry untuk response hilang setelah picker menaruh
      // app ke background; backend idempotent (identity lookup dulu),
      // user tidak dobel. Kalau race makin sering: queue + resume.
      if (_isTransientNetworkError(error)) {
        return await _loginWithGoogleOnce(idToken, consents);
      }
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  Future<Either<AuthFailure, AuthSession>> _loginWithGoogleOnce(
    String idToken,
    List<({String documentType, String documentVersion})>? consents,
  ) async {
    try {
      final response = await _remoteDatasource.loginWithGoogle(
        GoogleLoginRequestDto(
          idToken: idToken,
          consents: _toConsentDtos(consents),
        ),
      );
      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authGoogleFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return await _persistSession(payload);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  bool _isTransientNetworkError(DioException error) =>
      error.type == DioExceptionType.connectionError ||
      error.type == DioExceptionType.receiveTimeout ||
      error.type == DioExceptionType.connectionTimeout;

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithFacebook({
    required String accessToken,
    List<({String documentType, String documentVersion})>? consents,
  }) async {
    try {
      final response = await _remoteDatasource.loginWithFacebook(
        FacebookLoginRequestDto(
          accessToken: accessToken,
          consents: _toConsentDtos(consents),
        ),
      );
      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authFacebookFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return await _persistSession(payload);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithGithub({
    required String code,
    required String redirectUri,
    String? codeVerifier,
    List<({String documentType, String documentVersion})>? consents,
  }) async {
    try {
      final response = await _remoteDatasource.loginWithGithub(
        GithubLoginRequestDto(
          code: code,
          redirectUri: redirectUri,
          codeVerifier: codeVerifier,
          consents: _toConsentDtos(consents),
        ),
      );
      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authGithubFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return await _persistSession(payload);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthSession>> loginWithApple({
    required String identityToken,
    String? givenName,
    String? familyName,
    List<({String documentType, String documentVersion})>? consents,
  }) async {
    try {
      final hasProfile =
          (givenName?.trim().isNotEmpty ?? false) ||
          (familyName?.trim().isNotEmpty ?? false);
      final response = await _remoteDatasource.loginWithApple(
        AppleLoginRequestDto(
          identityToken: identityToken,
          profile: hasProfile
              ? AppleProfileDto(
                  givenName: givenName?.trim(),
                  familyName: familyName?.trim(),
                )
              : null,
          consents: _toConsentDtos(consents),
        ),
      );
      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authAppleFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return await _persistSession(payload);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthSession>> verifyEmail({
    required String email,
    required String code,
  }) async {
    try {
      final response = await _remoteDatasource.verifyEmail(
        VerifyEmailRequestDto(email: email, code: code),
      );
      final payload = response.data;
      if (payload == null) {
        return Either.left(
          AuthFailure(
            response.message ?? l10n.authVerifyFailed,
            errorCode: response.errorCode,
          ),
        );
      }
      return await _persistSession(payload);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, void>> resendOtp({required String email}) async {
    try {
      await _remoteDatasource.resendOtp(ResendOtpRequestDto(email: email));
      return Either.right(null);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, String>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await _remoteDatasource.forgotPassword(
        ForgotPasswordRequestDto(email: email),
      );
      return Either.right(
        response.data?.message ??
            'Jika email terdaftar, kode reset telah dikirim',
      );
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, String>> resetPassword({
    String? token,
    String? email,
    String? code,
    required String newPassword,
  }) async {
    try {
      final response = await _remoteDatasource.resetPassword(
        ResetPasswordRequestDto(
          token: token,
          email: email,
          code: code,
          newPassword: newPassword,
        ),
      );
      return Either.right(response.data?.message ?? l10n.authResetDone);
    } on DioException catch (error) {
      return Either.left(
        AuthFailure(_mapDioError(error), errorCode: _mapErrorCode(error)),
      );
    } catch (error) {
      return Either.left(AuthFailure(error.toString()));
    }
  }

  /// Record domain -> DTO wire. Null saat tidak ada consent (login page).
  List<LegalConsentDto>? _toConsentDtos(
    List<({String documentType, String documentVersion})>? consents,
  ) {
    if (consents == null) return null;
    return consents
        .map(
          (c) => LegalConsentDto(
            documentType: c.documentType,
            documentVersion: c.documentVersion,
          ),
        )
        .toList();
  }

  Future<Either<AuthFailure, AuthSession>> _persistSession(
    LoginResponseDto payload,
  ) async {
    final refreshToken = payload.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      return Either.left(
        const AuthFailure(
          'Login mobile tanpa refresh_token; cek client_type',
          errorCode: 'INTERNAL_ERROR',
        ),
      );
    }

    await _tokenStorage.saveTokens(
      accessToken: payload.accessToken,
      refreshToken: refreshToken,
    );
    await _tokenStorage.saveSessionUser(
      username: payload.user.username,
      displayName: payload.user.displayName,
      role: payload.user.role,
      userId: payload.user.id,
      avatarUrl: payload.user.avatarUrl,
    );
    await _tokenStorage.setIsAuth(true);

    return Either.right(
      AuthSession(
        userId: payload.user.id,
        username: payload.user.username,
        displayName: payload.user.displayName,
        role: payload.user.role,
        avatarUrl: payload.user.avatarUrl,
        requiresConsent: payload.requiresConsent,
      ),
    );
  }

  @override
  Future<Either<AuthFailure, void>> logout() async {
    try {
      final refreshToken = await _tokenStorage.getRefreshToken();
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await _remoteDatasource.logout(
          LogoutRequestDto(refreshToken: refreshToken),
        );
      }
    } on DioException catch (_) {
      // revoke refresh bersifat best-effort (00-api-auth.md): offline/gagal
      // tetap lanjut clear sesi lokal - refresh token tak lagi dimiliki client
    } finally {
      await _tokenStorage.clearTokens();
      // Publik (reference/WOTD/feed) boleh tetap; user-scoped dihapus.
      await _responseCache?.wipeScope(CacheScope.user);
    }
    return Either.right(null);
  }

  /// Baca envelope error dari body 4xx (error_code + message sudah
  /// ramah user dari backend - jangan ditimpa)
  String _mapDioError(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'];
      if (message is String && message.isNotEmpty) {
        if (error.response?.statusCode == 429) {
          final retry = error.response?.headers.value('retry-after');
          if (retry != null && retry.isNotEmpty) {
            return '$message Coba lagi dalam $retry detik.';
          }
        }
        return message;
      }
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        'Server lama merespons. Coba lagi dalam beberapa saat.',
      DioExceptionType.connectionError => l10n.authServerUnreachable,
      _ => 'Terjadi kesalahan, coba lagi',
    };
  }

  String? _mapErrorCode(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final code = data['error_code'];
      if (code is String && code.isNotEmpty) return code;
    }
    return null;
  }
}
