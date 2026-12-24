class DeleteAccountFailure {
  /// Akun tertaut Apple: server perlu kode otorisasi Apple yang baru.
  static const appleReauthRequired = 'APPLE_REAUTH_REQUIRED';

  const DeleteAccountFailure(this.message, {this.errorCode});

  final String message;
  final String? errorCode;
}
