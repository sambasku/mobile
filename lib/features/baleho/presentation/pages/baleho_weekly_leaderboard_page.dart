import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_datetime.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/leaderboard_api.dart';
import '../../domain/baleho_models.dart';
import '../../domain/leaderboard_models.dart';
import '../providers/weekly_leaderboard_provider.dart';
import '../widgets/weekly_leaderboard_list.dart';

const _kHistoryPageSize = 10;

List<Widget> _weeklyCoverSlivers(BuildContext context, AppLocalizations l10n) {
  final barOffset =
      MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;
  return [
    SliverPersistentHeader(
      pinned: true,
      delegate: ProfileBarClearanceHeader(height: barOffset),
    ),
    SliverToBoxAdapter(
      child: OverlapAboveBox(
        overlap: barOffset,
        child: CoverHero(
          asset: 'assets/images/baleho_weekly_hero.webp',
          title: l10n.balehoWeeklyLeaderboardTitle,
          subtitle: l10n.balehoWeeklyLeaderboardCta,
          semanticLabel: l10n.balehoWeeklyLeaderboardHeroSemantics,
        ),
      ),
    ),
  ];
}

/// Papan Peringkat Mingguan (Baleho).
class BalehoWeeklyLeaderboardPage extends HookConsumerWidget {
  const BalehoWeeklyLeaderboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(
        AnalyticsService.instance.logLeaderboardView(source: 'weekly'),
      );
      return null;
    }, const []);

    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final weekOptions = ref.watch(weeklyLeaderboardHistoryWeekOptionsProvider);
    final currentAsync = ref.watch(weeklyLeaderboardCurrentProvider);

    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;
    final section = useState(WeeklyLeaderboardSection.current);

    return FScaffold(
      childPad: false,
      footer: isAuth ? const _ShareRankFooter() : null,
      child: ProfileHeroShell(
        showBack: true,
        onBack: () => context.canPop() ? context.pop() : context.go('/baleho'),
        backLabel: l10n.commonBack,
        coverHeight: ProfileIdentityHeader.coverHeightOf(
          ProfileHeaderVariant.compact,
          MediaQuery.sizeOf(context).width,
        ),
        title: l10n.balehoWeeklyLeaderboardTitle,
        compactActions: true,
        actions: [
          ProfileHeroAction(
            icon: FLucideIcons.info,
            tooltip: l10n.balehoPointsGuideOpenSemantics,
            onPress: () =>
                context.push(BalehoBoard.weeklyLeaderboardPointsPath),
          ),
        ],
        scrollView: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(weeklyLeaderboardCurrentProvider);
            await ref.read(weeklyLeaderboardCurrentProvider.future);
            if (weekOptions.isNotEmpty) {
              final lastWeekId = weekOptions.first;
              ref.invalidate(weeklyLeaderboardHistoryProvider(lastWeekId));
              await ref.read(
                weeklyLeaderboardHistoryProvider(lastWeekId).future,
              );
            }
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              ..._weeklyCoverSlivers(context, l10n),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: WeeklyLeaderboardSectionChips(
                    selected: section.value,
                    onChanged: (value) => section.value = value,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                sliver: SliverToBoxAdapter(
                  child: switch (section.value) {
                    WeeklyLeaderboardSection.current => _CurrentTabBody(
                      async: currentAsync,
                      weekOptions: weekOptions,
                      l10n: l10n,
                      theme: theme,
                      onRefresh: () async {
                        ref.invalidate(weeklyLeaderboardCurrentProvider);
                        await ref.read(weeklyLeaderboardCurrentProvider.future);
                      },
                    ),
                    WeeklyLeaderboardSection.history => _HistoryWeekListTab(
                      weekOptions: weekOptions,
                      l10n: l10n,
                      theme: theme,
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CTA bagikan posisi minggu berjalan ke feed. Kelayakan (peringkat 1-25)
/// diputuskan server dari user token.
class _ShareRankFooter extends HookConsumerWidget {
  const _ShareRankFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = useState(false);

    Future<void> onShare() async {
      busy.value = true;
      try {
        final rank = await ref.read(leaderboardApiProvider).shareMyRank();
        if (!context.mounted) return;
        showFToast(
          context: context,
          title: Text(l10n.balehoLeaderboardShareSuccess(rank)),
        );
      } on LeaderboardApiException catch (e) {
        if (!context.mounted) return;
        switch (e.code) {
          case 'RATE_LIMITED':
            showFToast(context: context, title: Text(e.message));
          case 'LEADERBOARD_NOT_IN_TOP':
            await showAppErrorSheet(
              context,
              message: l10n.balehoLeaderboardShareNotInTop,
            );
          case 'UNAUTHORIZED':
            await showAppErrorSheet(
              context,
              message: l10n.balehoLeaderboardShareLoginRequired,
            );
          default:
            await showAppErrorSheet(
              context,
              message: l10n.balehoLeaderboardShareFailed,
            );
        }
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: FButton(
          onPress: busy.value ? null : onShare,
          prefix: busy.value
              ? const FCircularProgress()
              : const Icon(FLucideIcons.share2),
          child: Text(
            busy.value
                ? l10n.balehoLeaderboardShareBusy
                : l10n.balehoLeaderboardShareCta,
          ),
        ),
      ),
    );
  }
}

class _CurrentTabBody extends HookConsumerWidget {
  const _CurrentTabBody({
    required this.async,
    required this.weekOptions,
    required this.l10n,
    required this.theme,
    required this.onRefresh,
  });

  final AsyncValue<WeeklyLeaderboardViewData> async;
  final List<String> weekOptions;
  final AppLocalizations l10n;
  final FThemeData theme;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resetsAt = async.asData?.value.resetsAt;
    final tick = useState(0);
    final lastWeekId = weekOptions.isNotEmpty ? weekOptions.first : null;
    final lastWeekAsync = lastWeekId == null
        ? null
        : ref.watch(weeklyLeaderboardHistoryProvider(lastWeekId));

    useEffect(() {
      if (resetsAt == null) return null;
      final timer = Timer.periodic(const Duration(seconds: 30), (_) {
        tick.value++;
      });
      return timer.cancel;
    }, [resetsAt?.millisecondsSinceEpoch]);

    return async.when(
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: FCircularProgress(size: .md),
      ),
      error: (_, _) => _ErrorScroll(
        message: l10n.balehoLeaderboardLoadFailed,
        retryLabel: l10n.commonRetry,
        onRetry: () => onRefresh(),
      ),
      data: (view) {
        final _ = tick.value;
        final countdown = _formatCountdown(l10n, view.resetsAt);
        final showLastWeek =
            view.entries.isEmpty && lastWeekId != null && lastWeekAsync != null;
        final lastSnap = lastWeekAsync?.asData?.value;
        final lastEntries = lastSnap?.entries ?? const <LeaderboardEntry>[];
        final lastWeekReady = showLastWeek && lastEntries.isNotEmpty;

        return WeeklyLeaderboardEntryList(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          entries: view.entries,
          l10n: l10n,
          theme: theme,
          header: WeeklyLeaderboardStatusCard(
            theme: theme,
            l10n: l10n,
            weekLabel: view.weekId != null && view.weekId!.isNotEmpty
                ? l10n.balehoLeaderboardWeekLabel(view.weekId!)
                : null,
            statusLine:
                countdown ??
                (view.resetsAt != null
                    ? l10n.balehoLeaderboardResetsAt(
                        formatDateTime(view.resetsAt),
                      )
                    : null),
            onOpenPointsGuide: () =>
                context.push(BalehoBoard.weeklyLeaderboardPointsPath),
          ),
          emptyMessage: lastWeekReady
              ? l10n.balehoLeaderboardLastWeekHint
              : l10n.balehoLeaderboardEmpty,
          trailing: lastWeekReady
              ? [
                  const Gap(8),
                  WeeklyLeaderboardMetaCard(
                    theme: theme,
                    icon: FLucideIcons.history,
                    weekLabel: l10n.balehoLeaderboardLastWeekTitle,
                    subtitle: l10n.balehoLeaderboardWeekLabel(lastWeekId),
                    onPress: () => context.push(
                      BalehoBoard.weeklyLeaderboardHistoryWeekPath(lastWeekId),
                    ),
                  ),
                  const Gap(12),
                  ...weeklyLeaderboardEntryChildren(
                    context: context,
                    entries: lastEntries,
                    l10n: l10n,
                    theme: theme,
                    emptyMessage: l10n.balehoLeaderboardHistoryEmpty,
                  ),
                  const Gap(12),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: () => context.push(
                      BalehoBoard.weeklyLeaderboardHistoryWeekPath(lastWeekId),
                    ),
                    child: Text(l10n.balehoLeaderboardOpenWeek),
                  ),
                ]
              : null,
        );
      },
    );
  }

  String? _formatCountdown(AppLocalizations l10n, DateTime? resetsAt) {
    if (resetsAt == null) return null;
    final now = DateTime.now();
    var diff = resetsAt.toLocal().difference(now);
    if (diff.isNegative) {
      return l10n.balehoLeaderboardResetsAt(formatDateTime(resetsAt));
    }
    final days = diff.inDays;
    diff -= Duration(days: days);
    final hours = diff.inHours;
    diff -= Duration(hours: hours);
    final minutes = diff.inMinutes;
    if (days >= 1) {
      return l10n.balehoLeaderboardResetsInDaysHours(days, hours);
    }
    if (hours >= 1) {
      return l10n.balehoLeaderboardResetsInHoursMinutes(hours, minutes);
    }
    if (minutes >= 1) {
      return l10n.balehoLeaderboardResetsInMinutes(minutes);
    }
    return l10n.balehoLeaderboardResetsSoon;
  }
}

/// Daftar minggu riwayat (data saja) + paginasi; tap membuka detail.
class _HistoryWeekListTab extends HookWidget {
  const _HistoryWeekListTab({
    required this.weekOptions,
    required this.l10n,
    required this.theme,
  });

  final List<String> weekOptions;
  final AppLocalizations l10n;
  final FThemeData theme;

  @override
  Widget build(BuildContext context) {
    final visibleCount = useState(
      weekOptions.isEmpty ? 0 : weekOptions.length.clamp(0, _kHistoryPageSize),
    );

    useEffect(() {
      if (weekOptions.isEmpty) {
        visibleCount.value = 0;
      } else if (visibleCount.value == 0) {
        visibleCount.value = weekOptions.length.clamp(0, _kHistoryPageSize);
      } else if (visibleCount.value > weekOptions.length) {
        visibleCount.value = weekOptions.length;
      }
      return null;
    }, [weekOptions.length]);

    if (weekOptions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Text(
              l10n.balehoLeaderboardHistoryNoWeeks,
              textAlign: TextAlign.center,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
        ],
      );
    }

    final shown = weekOptions.take(visibleCount.value).toList();
    final hasMore = visibleCount.value < weekOptions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FTileGroup(
          children: [
            for (final weekId in shown)
              FTile(
                prefix: Icon(
                  FLucideIcons.calendarDays,
                  size: 18,
                  color: theme.colors.mutedForeground,
                ),
                title: Text(l10n.balehoLeaderboardWeekLabel(weekId)),
                subtitle: Text(l10n.balehoLeaderboardHistoryWeekHint),
                suffix: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
                onPress: () => context.push(
                  BalehoBoard.weeklyLeaderboardHistoryWeekPath(weekId),
                ),
              ),
          ],
        ),
        if (hasMore) ...[
          const Gap(12),
          FButton(
            variant: FButtonVariant.outline,
            onPress: () {
              final next = visibleCount.value + _kHistoryPageSize;
              visibleCount.value = next.clamp(0, weekOptions.length);
            },
            child: Text(l10n.balehoLeaderboardHistoryLoadMore),
          ),
        ],
      ],
    );
  }
}

class _ErrorScroll extends StatelessWidget {
  const _ErrorScroll({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              const Gap(12),
              FButton(
                variant: FButtonVariant.outline,
                onPress: onRetry,
                child: Text(retryLabel),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
