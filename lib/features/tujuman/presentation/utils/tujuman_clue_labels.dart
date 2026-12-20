import '../../../../l10n/app_localizations.dart';

String tujumanClueKindLabel(AppLocalizations l10n, String clueKind) {
  if (clueKind == 'definition') {
    return l10n.tujumanClueKindDefinition;
  }
  return l10n.tujumanClueKindTranslation;
}