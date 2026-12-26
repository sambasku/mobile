import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/i18n/l10n.dart';
import '../../../auth/data/providers/auth_data_providers.dart';
import '../../domain/failures/delete_account_failure.dart';
import '../../domain/providers/delete_account_domain_providers.dart';
import '../models/delete_account_state.dart';

part 'delete_account_providers.g.dart';

@riverpod
class DeleteAccountNotifier extends _$DeleteAccountNotifier {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  Future<void> submit({
    String? password,
    required String confirmation,
  }) async {
    state = state.copyWith(
      isSubmitting: true,
      clearErrorMessage: true,
      clearSuccessMessage: true,
    );

    final deleteAccount = ref.read(deleteAccountUseCaseProvider);
    final appleSignIn = ref.read(appleSignInPortProvider);
    var result = await deleteAccount(
      password: password,
      confirmation: confirmation,
    );
    if (result.getLeft().toNullable()?.errorCode ==
        DeleteAccountFailure.appleReauthRequired) {
      final String? code;
      try {
        code = await appleSignIn.requestAuthorizationCode();
      } on StateError catch (error) {
        _fail(error.message);
        return;
      }
      if (code == null) {
        _fail(l10n.deleteAccountAppleReauthCanceled);
        return;
      }
      result = await deleteAccount(
        password: password,
        confirmation: confirmation,
        appleAuthorizationCode: code,
      );
    }
    if (!ref.mounted) return;

    result.match(
      (failure) => _fail(failure.message),
      (message) => state = state.copyWith(
        isSubmitting: false,
        successMessage: message,
        clearErrorMessage: true,
      ),
    );
  }

  void _fail(String message) {
    if (!ref.mounted) return;
    state = state.copyWith(
      isSubmitting: false,
      errorMessage: message,
      clearSuccessMessage: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearErrorMessage: true);
  }
}
