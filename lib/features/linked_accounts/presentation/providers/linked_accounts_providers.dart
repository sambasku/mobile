import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../auth/data/providers/auth_data_providers.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../auth/domain/ports/github_sign_in_port.dart';
import '../../../auth/domain/ports/google_sign_in_port.dart';
import '../../../auth/presentation/models/auth_login_state.dart';
import '../../domain/providers/linked_accounts_domain_providers.dart';
import '../models/linked_accounts_state.dart';

part 'linked_accounts_providers.g.dart';

@riverpod
class LinkedAccountsNotifier extends _$LinkedAccountsNotifier {
  @override
  LinkedAccountsState build() {
    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;
    if (isAuth) Future.microtask(refresh);
    return LinkedAccountsState(isLoading: isAuth);
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    final result = await ref
        .read(getLinkedAccountsStatusUseCaseProvider)
        .call();
    result.match(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorCode: failure.errorCode,
        errorMessage: failure.message,
      ),
      (status) => state = state.copyWith(
        isLoading: false,
        googleLinked: status.googleLinked,
        githubLinked: status.githubLinked,
        googleLinkedAt: status.googleLinkedAt,
        githubLinkedAt: status.githubLinkedAt,
        hasPassword: status.hasPassword,
        clearError: true,
      ),
    );
  }

  Future<void> linkGoogle() async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final GoogleSignInPort google = ref.read(googleSignInPortProvider);
    try {
      final idToken = await google.authenticate();
      if (idToken == null) {
        state = state.copyWith(isBusy: false);
        return;
      }
      final result = await ref
          .read(linkGoogleAccountUseCaseProvider)
          .call(idToken);
      result.match(
        (failure) => state = state.copyWith(
          isBusy: false,
          errorCode: failure.errorCode,
          errorMessage: failure.message,
        ),
        (_) => state = state.copyWith(
          isBusy: false,
          googleLinked: true,
          infoMessage: 'Berhasil ditambahkan ke akun terhubung.',
          clearError: true,
        ),
      );
    } catch (error, stack) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: error is StateError
            ? error.message
            : unexpectedErrorText(error, stack),
      );
    }
  }

  Future<void> unlinkGoogle() async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final result = await ref.read(unlinkGoogleAccountUseCaseProvider).call();
    result.match(
      (failure) => state = state.copyWith(
        isBusy: false,
        errorCode: failure.errorCode,
        errorMessage: failure.message,
      ),
      (message) => state = state.copyWith(
        isBusy: false,
        googleLinked: false,
        clearGoogleLinkedAt: true,
        infoMessage: message,
        clearError: true,
      ),
    );
  }

  Future<void> linkGithub() async {
    if (!isGithubAuthConfigured()) {
      state = state.copyWith(
        errorMessage: 'Masuk dengan GitHub belum siap di perangkat ini.',
      );
      return;
    }
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final GithubSignInPort github = ref.read(githubSignInPortProvider);
    try {
      final auth = await github.authenticate();
      if (auth == null) {
        state = state.copyWith(isBusy: false);
        return;
      }
      final result = await ref
          .read(linkGithubAccountUseCaseProvider)
          .call(
            code: auth.code,
            redirectUri: auth.redirectUri,
            codeVerifier: auth.codeVerifier,
          );
      result.match(
        (failure) => state = state.copyWith(
          isBusy: false,
          errorCode: failure.errorCode,
          errorMessage: failure.message,
        ),
        (_) => state = state.copyWith(
          isBusy: false,
          githubLinked: true,
          infoMessage: 'Berhasil ditambahkan ke akun terhubung.',
          clearError: true,
        ),
      );
    } catch (error, stack) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: error is StateError
            ? error.message
            : unexpectedErrorText(error, stack),
      );
    }
  }

  /// Dipanggil page setelah error sheet ditutup, supaya pesan sama bisa muncul lagi.
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> unlinkGithub() async {
    state = state.copyWith(isBusy: true, clearError: true, clearInfo: true);
    final result = await ref.read(unlinkGithubAccountUseCaseProvider).call();
    result.match(
      (failure) => state = state.copyWith(
        isBusy: false,
        errorCode: failure.errorCode,
        errorMessage: failure.message,
      ),
      (message) => state = state.copyWith(
        isBusy: false,
        githubLinked: false,
        clearGithubLinkedAt: true,
        infoMessage: message,
        clearError: true,
      ),
    );
  }
}
