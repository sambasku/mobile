import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/failures/achievement_failure.dart';
import '../providers/achievement_providers.dart';
import '../share/achievement_detail_sheet.dart';
import '../widgets/achievement_tile.dart';
import '../../../../l10n/app_localizations.dart';

/// Semua pencapaian milik user login: ringkasan progres + katalog
/// (dimiliki / belum dibuka).
class MyAchievementsPage extends ConsumerWidget {
  const MyAchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(myAchievementsProvider());
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.achievementTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: async.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (err, _) => _ErrorState(
          message: err is AchievementFailure
              ? err.message
              : l10n.achievementLoadFailed,
          onRetry: () => ref.invalidate(myAchievementsProvider),
        ),
        data: (items) => _Body(items: items),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.items});

  final List<Achievement> items;

  void _openDetail(BuildContext context, WidgetRef ref, Achievement item) {
    final auth = ref.read(authStatusProvider).value;
    final username = auth?.username?.trim() ?? '';
    showAchievementDetailSheet(
      context,
      item: item,
      enableShare: item.isOwned,
      username: username,
      avatarUrl: auth?.avatarUrl,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final owned = items.where((e) => e.isOwned).toList(growable: false);
    final locked = items.where((e) => !e.isOwned).toList(growable: false);
    final total = items.length;
    final unlocked = owned.length;
    final progress = total == 0 ? 0.0 : unlocked / total;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (total > 0) ...[
          Text(
            l10n.achievementUnlockSummary(unlocked, total),
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(8),
          _UnlockProgressBar(value: progress),
          const Gap(16),
        ],
        if (owned.isNotEmpty) ...[
          Text(
            l10n.achievementOwnedSection,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(4),
          FTileGroup(
            children: [
              for (final item in owned)
                AchievementTile(
                  item: item,
                  dense: true,
                  onTap: () => _openDetail(context, ref, item),
                ),
            ],
          ),
          const Gap(16),
        ],
        if (locked.isNotEmpty) ...[
          Text(
            l10n.achievementLockedSection,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(4),
          FTileGroup(
            children: [
              for (final item in locked)
                AchievementTile(
                  item: item,
                  dense: true,
                  onTap: () => _openDetail(context, ref, item),
                ),
            ],
          ),
        ],
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              l10n.achievementCatalogEmpty,
              textAlign: TextAlign.center,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}

class _UnlockProgressBar extends StatelessWidget {
  const _UnlockProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: theme.colors.muted),
            FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: clamped,
              child: ColoredBox(color: theme.colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FAlert(variant: FAlertVariant.destructive, title: Text(message)),
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              onPress: onRetry,
              child: Text(AppLocalizations.of(context).commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}