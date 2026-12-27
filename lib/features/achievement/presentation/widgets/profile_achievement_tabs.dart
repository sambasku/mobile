import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/failures/achievement_failure.dart';
import '../providers/achievement_providers.dart';
import '../share/achievement_detail_sheet.dart';
import 'achievement_badge_grid.dart';
import 'achievement_tile.dart';
import 'profile_achievement_badge_strip.dart';
import '../../../../l10n/app_localizations.dart';

/// Daftar lencana untuk sheet (sendiri = owned+locked, orang lain = badge).
List<Achievement> profileAchievementSheetItems({
  String? username,
  required List<Achievement> items,
}) {
  if (username != null) {
    final badges = items.where((e) => e.isBadge).toList(growable: false);
    badges.sort((a, b) {
      final at = a.awardedAt?.millisecondsSinceEpoch ?? 0;
      final bt = b.awardedAt?.millisecondsSinceEpoch ?? 0;
      return bt.compareTo(at);
    });
    return badges;
  }
  final owned = items.where((e) => e.isOwned).toList(growable: false);
  final locked = items.where((e) => !e.isOwned).toList(growable: false);
  return [...owned, ...locked];
}

void openProfileAchievementDetail(
  BuildContext context,
  WidgetRef ref, {
  String? username,
  required Achievement item,
}) {
  final isSelf = username == null;
  final auth = isSelf ? ref.read(authStatusProvider).value : null;
  showAchievementDetailSheet(
    context,
    item: item,
    enableShare: isSelf && item.isOwned,
    username: auth?.username?.trim() ?? '',
    avatarUrl: auth?.avatarUrl,
  );
}

Future<void> showProfileAchievementListSheet(
  BuildContext context,
  WidgetRef ref, {
  String? username,
  required List<Achievement> items,
}) async {
  AnalyticsService.instance.logAchievementsView(tab: 'all');
  final list = profileAchievementSheetItems(username: username, items: items);
  final l10n = AppLocalizations.of(context);
  final sheetTitle = username == null
      ? l10n.achievementTitle
      : l10n.profileAchievementBadgesSection;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    backgroundColor: context.theme.colors.background,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: const SizedBox(width: 36, height: 4),
                    ),
                  ),
                  const Gap(12),
                  Text(
                    sheetTitle,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(8),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        FTileGroup(
                          children: [
                            for (final item in list)
                              AchievementTile(
                                item: item,
                                onTap: () => openProfileAchievementDetail(
                                  sheetContext,
                                  ref,
                                  username: username,
                                  item: item,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// Strip lencana di profil: judul + satu baris ikon + chevron.
class ProfileAchievementTabs extends ConsumerWidget {
  const ProfileAchievementTabs({
    super.key,
    this.username,
    this.showTitle = true,
  });

  /// Null = lencana milik user yang sedang login.
  final String? username;
  final bool showTitle;

  void _openBadgeList(
    BuildContext context,
    WidgetRef ref,
    List<Achievement> items,
  ) {
    showProfileAchievementListSheet(
      context,
      ref,
      username: username,
      items: items,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = username == null
        ? ref.watch(myAchievementsProvider())
        : ref.watch(userAchievementsProvider(username!));

    return async.when(
      loading: () => _AchievementTabsSkeleton(showTitle: showTitle),
      error: (err, _) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            FAlert(
              variant: FAlertVariant.destructive,
              title: Text(
                err is AchievementFailure
                    ? err.message
                    : 'Gagal memuat pencapaian',
              ),
            ),
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              size: .xs,
              onPress: () => ref.invalidate(
                username == null
                    ? myAchievementsProvider()
                    : userAchievementsProvider(username!),
              ),
              child: Text(AppLocalizations.of(context).commonRetry),
            ),
          ],
        ),
      ),
      data: (items) {
        final l10n = AppLocalizations.of(context);
        final badges = AchievementBadgeGrid.ownedFirstTopTiers(
          items.where((e) => e.isBadge).toList(growable: false),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showTitle) ...[
              Text(
                l10n.profileAchievementBadgesSection,
                style: context.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
            ],
            if (badges.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.achievementEmpty,
                  textAlign: TextAlign.center,
                  style: context.theme.typography.body.sm.copyWith(
                    color: context.theme.colors.mutedForeground,
                  ),
                ),
              )
            else
              ProfileAchievementBadgeStrip(
                badges: badges,
                onOpenAll: () => _openBadgeList(context, ref, items),
              ),
          ],
        );
      },
    );
  }
}

class _AchievementTabsSkeleton extends StatelessWidget {
  const _AchievementTabsSkeleton({required this.showTitle});

  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = theme.colors.background.computeLuminance() < 0.5;
    final muted = theme.colors.muted;

    return Skeletonizer(
      enabled: true,
      effect: ShimmerEffect(
        baseColor: isDark
            ? muted.withValues(alpha: 0.35)
            : const Color(0xFFE7E7EA),
        highlightColor: isDark
            ? muted.withValues(alpha: 0.55)
            : const Color(0xFFF4F4F5),
        duration: const Duration(milliseconds: 1500),
      ),
      child: IgnorePointer(
        child: ProfileAchievementStripSkeleton(showTitle: showTitle),
      ),
    );
  }
}
