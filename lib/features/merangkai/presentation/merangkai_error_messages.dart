import '../../../l10n/app_localizations.dart';

/// Pesan singkat ID untuk sheet/toast; jangan tampilkan `details` API mentah.
String merangkaiApiErrorMessage(AppLocalizations l10n, String? errorCode) {
  return switch (errorCode) {
    'VALIDATION_ERROR' => l10n.merangkaiErrorValidation,
    'SESSION_NOT_FOUND' || 'SESSION_GONE' => l10n.merangkaiErrorSessionGone,
    'RATE_LIMITED' => l10n.commonRateLimited,
    'MERANGKAI_REQUEST_FAILED' => l10n.merangkaiErrorConnection,
    _ => l10n.merangkaiErrorGeneric,
  };
}

String merangkaiSubmitCodeMessage(AppLocalizations l10n, String code) {
  return switch (code) {
    'NOT_IN_DICT' => l10n.merangkaiToastNotInDict,
    'TOO_SHORT' => l10n.merangkaiToastTooShort,
    'TOO_LONG' => l10n.merangkaiToastTooLong,
    'ALREADY_FOUND' => l10n.merangkaiToastAlreadyFound,
    'BAD_PATH' => l10n.merangkaiToastBadPath,
    'SESSION_GONE' => l10n.merangkaiErrorSessionGone,
    'SUBMIT_THROTTLED' => l10n.merangkaiToastSubmitThrottled,
    _ => l10n.merangkaiErrorGeneric,
  };
}