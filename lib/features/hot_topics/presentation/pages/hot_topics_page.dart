import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/hot_topics.dart';
import '../providers/hot_topics_providers.dart';
import '../widgets/hot_topics_list_tile.dart';
import '../widgets/hot_topics_settings_sheet.dart';

class HotTopicsPage extends ConsumerStatefulWidget {
  const HotTopicsPage({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<HotTopicsPage> createState() => _HotTopicsPageState();
}

class _HotTopicsPageState extends ConsumerState<HotTopicsPage> {
  static const _tabCount = 6;
  late int _tab;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, _tabCount - 1);
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logHotTopicsOpen());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final async = ref.watch(hotTopicsProvider);
    final prefs = ref.watch(hotTopicsPrefsProvider);

    return FScaffold(
      // childPad false: baris chip full-bleed seperti Home. Gutter 12
      // dipasang manual di teks dan daftar, bukan di seluruh scroll view.
      childPad: false,
      header: FHeader.nested(
        title: Text(hotTopicsTitleForWindow(l10n, prefs.windowDays)),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
        suffixes: [
          FHeaderAction(
            icon: Icon(FLucideIcons.slidersHorizontal),
            onPress: () => showHotTopicsSettingsSheet(context),
          ),
        ],
      ),
      child: async.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (_, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            child: Text(
              l10n.hotTopicsTabEmpty,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
        ),
        data: (data) {
          final tabs = _tabDescriptors(l10n, data);
          final safeTab = _tab.clamp(0, tabs.length - 1);
          final active = tabs[safeTab];
          final items = active.tab.items;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(hotTopicsProvider);
              await ref.read(hotTopicsProvider.future);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 28,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                          itemCount: tabs.length,
                          separatorBuilder: (_, _) => const Gap(4),
                          itemBuilder: (context, i) {
                            final selected = safeTab == i;
                            return GestureDetector(
                              onTap: () {
                                setState(() => _tab = i);
                                ref
                                    .read(hotTopicsPrefsProvider.notifier)
                                    .apply(lastTab: i);
                              },
                              child: FBadge(
                                variant: selected
                                    ? FBadgeVariant.primary
                                    : FBadgeVariant.secondary,
                                child: Text(tabs[i].label),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              active.blurb,
                              style: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                            if (active.tab.meta.backfillUsed) ...[
                              const Gap(4),
                              Text(
                                hotTopicsBackfillHintForDays(
                                  l10n,
                                  active.tab.meta.windowDays >= 7
                                      ? 7
                                      : active.tab.meta.windowDays,
                                ),
                                style: theme.typography.body.xs.copyWith(
                                  color: theme.colors.mutedForeground,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                            const Gap(4),
                            Text(
                              l10n.hotTopicsMetaSummary(
                                active.tab.meta.inWindow,
                                items.length,
                              ),
                              style: theme.typography.body.xs.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            ),
                            if (safeTab == 0) ...[
                              const Gap(4),
                              Text(
                                l10n.hotTopicsViewedDayFootnote,
                                style: theme.typography.body.xs.copyWith(
                                  color: theme.colors.mutedForeground,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (items.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              FLucideIcons.chartNoAxesColumn,
                              color: theme.colors.mutedForeground,
                            ),
                            const Gap(8),
                            Text(
                              l10n.hotTopicsTabEmpty,
                              style: theme.typography.body.sm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(4),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Text(
                                active.emptyBody,
                                textAlign: TextAlign.center,
                                style: theme.typography.body.sm.copyWith(
                                  color: theme.colors.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: HotTopicListTile(
                            l10n: l10n,
                            rank: index + 1,
                            item: items[index],
                            showOutsideWindowBadge: true,
                          ),
                        );
                      }, childCount: items.length),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<({String label, String blurb, HotTopicTab tab, String emptyBody})>
  _tabDescriptors(AppLocalizations l10n, HotTopicsBundle data) {
    return [
      (
        label: l10n.hotTopicsTabHits,
        blurb: l10n.hotTopicsTabHitsBlurb,
        tab: data.viewed,
        emptyBody: l10n.hotTopicsTabEmptyViewedBody,
      ),
      (
        label: l10n.hotTopicsTabVerified,
        blurb: l10n.hotTopicsTabVerifiedBlurb,
        tab: data.verified,
        emptyBody: l10n.hotTopicsTabEmptyVerifiedBody,
      ),
      (
        label: l10n.hotTopicsTabCommented,
        blurb: l10n.hotTopicsTabCommentedBlurb,
        tab: data.commented,
        emptyBody: l10n.hotTopicsTabEmptyCommentedBody,
      ),
      (
        label: l10n.hotTopicsTabProposed,
        blurb: l10n.hotTopicsTabProposedBlurb,
        tab: data.proposed,
        emptyBody: l10n.hotTopicsTabEmptyProposedBody,
      ),
      (
        label: l10n.hotTopicsTabSearched,
        blurb: l10n.hotTopicsTabSearchedBlurb,
        tab: data.searched,
        emptyBody: l10n.hotTopicsTabEmptySearchedBody,
      ),
      (
        label: l10n.hotTopicsTabCheck,
        blurb: l10n.hotTopicsTabCheckBlurb,
        tab: data.check,
        emptyBody: l10n.hotTopicsTabEmptyCheckBody,
      ),
    ];
  }
}
