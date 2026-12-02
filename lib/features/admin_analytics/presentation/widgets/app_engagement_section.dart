import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/mobile_engagement_overview.dart';
import '../../domain/format_analytics_count.dart';
import '../../domain/mobile_engagement_metrics.dart';
import '../providers/admin_analytics_providers.dart';

/// KPI ringkas pemakaian app (GA4) di halaman Analitik.
class AppEngagementSection extends ConsumerWidget {
  const AppEngagementSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final async = ref.watch(mobileEngagementProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.analyticsEngagementTitle,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        async.when(
          loading: () => const Center(child: FProgress()),
          error: (_, _) => FAlert(
            variant: .destructive,
            title: Text(l10n.analyticsEngagementLoadFailed),
            icon: const Icon(FLucideIcons.circleAlert),
          ),
          data: (overview) => _Body(overview: overview),
        ),
        const Gap(14),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.overview});

  final MobileEngagementOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return switch (overview.status) {
      'not_configured' => _InfoBanner(text: l10n.analyticsEngagementNotConfigured),
      'empty' => _InfoBanner(text: l10n.analyticsEngagementEmpty),
      'error' => FAlert(
          variant: .destructive,
          title: Text(l10n.analyticsEngagementLoadFailed),
          icon: const Icon(FLucideIcons.circleAlert),
        ),
      _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colors.border),
              ),
              child: Column(
                children: [
                  _Row(
                    label: l10n.analyticsEngagementMau,
                    value: formatAnalyticsCount(overview.activeUsers),
                  ),
                  _Row(
                    label: l10n.analyticsEngagementAvgDau,
                    value: formatAnalyticsCount(overview.avgDau),
                  ),
                  _Row(
                    label: l10n.analyticsEngagementSessions,
                    value: formatAnalyticsCount(overview.sessions),
                  ),
                  _Row(
                    label: l10n.analyticsEngagementAvgDuration,
                    value: formatDurationId(overview.avgSessionDurationSec),
                  ),
                  _Row(
                    label: l10n.analyticsEngagementStickiness,
                    value: formatStickinessId(overview.stickiness),
                    showDivider: false,
                  ),
                ],
              ),
            ),
            const Gap(6),
            Text(
              l10n.analyticsEngagementSourceGa4,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(10),
            const _InternalTopUsers(),
          ],
        ),
    };
  }
}

/// Top 10 user login (data internal), di bawah KPI GA4.
class _InternalTopUsers extends ConsumerWidget {
  const _InternalTopUsers();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final async = ref.watch(appEngagementTopUsersProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.analyticsEngagementTopUsersTitle,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(6),
        async.when(
          loading: () => const Center(child: FProgress()),
          error: (_, _) => const SizedBox.shrink(),
          data: (users) {
            if (users.isEmpty) return const SizedBox.shrink();
            return DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.colors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < users.length; i++)
                    _Row(
                      label: '${i + 1}. @${users[i].username}',
                      value:
                          '${formatAnalyticsCount(users[i].sessionCount)} sesi · ${users[i].activeDays} hari',
                      showDivider: i < users.length - 1,
                    ),
                ],
              ),
            );
          },
        ),
        const Gap(4),
        Text(
          l10n.analyticsEngagementTopUsersSource,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.secondary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          text,
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
              Text(
                value,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          DecoratedBox(
            decoration: BoxDecoration(color: theme.colors.border),
            child: const SizedBox(height: 1, width: double.infinity),
          ),
      ],
    );
  }
}