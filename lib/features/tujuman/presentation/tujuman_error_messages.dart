import '../../../l10n/app_localizations.dart';

/// Pesan sheet error Tujuman. Kode mentah (`TUJUMAN_REQUEST_FAILED`) tidak
/// boleh sampai ke pemain.
String tujumanErrorMessage(
  AppLocalizations l10n, {
  String? code,
  String? message,
}) {
  final text = message?.trim() ?? '';
  if (code == null || text.isEmpty || text == code) {
    return l10n.tujumanErrorConnection;
  }
  return text;
}
