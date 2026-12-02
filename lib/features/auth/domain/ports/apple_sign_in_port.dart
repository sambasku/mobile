class AppleSignInCredential {
  const AppleSignInCredential({
    required this.identityToken,
    this.givenName,
    this.familyName,
  });

  final String identityToken;
  final String? givenName;
  final String? familyName;
}

abstract interface class AppleSignInPort {
  Future<AppleSignInCredential?> authenticate();
}