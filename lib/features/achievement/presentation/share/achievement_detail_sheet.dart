import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/achievement.dart';
import '../widgets/achievement_detail_header.dart';
import 'achievement_share_card_data.dart';
import 'achievement_share_sheet.dart';

/// Detail pencapaian: owned punya CTA bagikan kartu.
Future<void> showAchievementDetailSheet(
  BuildContext context, {
  required Achievement item,
  bool enableShare = false,
  String username = '',
  String? avatarUrl,
}) {
  final l10n = AppLocalizations.of(context);
  AnalyticsService.instance.logAchievementBadgeView(code: item.code);
  final String message;
  if (item.isOwned) {
    message = l10n.achievementDetailOwned(item.description);
  } else if (item.progress != null) {
    message = l10n.achievementDetailLockedProgress(
      item.description,
      item.progress!.current,
      item.progress!.target,
    );
  } else {
    message = l10n.achievementDetailLocked(item.description);
  }

  final theme = context.theme;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: theme.colors.background,
    builder: (sheetContext) {
      final sheetTheme = sheetContext.theme;
      final sheetL10n = AppLocalizations.of(sheetContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AchievementDetailHeader(item: item),
              const Gap(12),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.4,
                ),
                child: SingleChildScrollView(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: sheetTheme.typography.body.sm.copyWith(
                      color: sheetTheme.colors.mutedForeground,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
              const Gap(16),
              if (item.isOwned && enableShare) ...[
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: () {
                    final data = AchievementShareCardData.fromAchievement(
                      item,
                      username: username,
                      avatarUrl: avatarUrl,
                    );
                    Navigator.of(sheetContext).pop();
                    if (context.mounted) {
                      showAchievementShareSheet(context, data: data);
                    }
                  },
                  child: Text(sheetL10n.achievementShareCta),
                ),
                const Gap(8),
              ],
              FButton(
                onPress: () => Navigator.of(sheetContext).pop(),
                child: Text(sheetL10n.infoSheetUnderstood),
              ),
            ],
          ),
        ),
      );
    },
  );
}