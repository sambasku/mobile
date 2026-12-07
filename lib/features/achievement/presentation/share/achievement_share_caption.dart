import '../../../../l10n/app_localizations.dart';
import '../../../share/domain/public_web_link.dart';
import 'achievement_share_card_data.dart';

String buildAchievementShareCaption(
  AppLocalizations l10n,
  AchievementShareCardData data,
) {
  final base = l10n.achievementShareCaption(data.title);
  final username = data.username.trim();
  if (username.isEmpty) return base;
  final url = publicWebEntityUrl('users', username);
  if (url == null || url.isEmpty) return base;
  return '$base\n\n$url';
}