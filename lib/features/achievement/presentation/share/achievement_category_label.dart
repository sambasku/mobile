import '../../../../l10n/app_localizations.dart';

String achievementCategoryLabel(AppLocalizations l10n, String category) {
  return switch (category) {
    'kohort' => l10n.achievementCategoryKohort,
    'kontribusi' => l10n.achievementCategoryKontribusi,
    'komunitas' => l10n.achievementCategoryKomunitas,
    'kualitas' => l10n.achievementCategoryKualitas,
    'momen' => l10n.achievementCategoryMomen,
    _ => category,
  };
}