import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_number.dart';
import '../../domain/entities/search_miss.dart';
import '../providers/search_miss_list_providers.dart';
import '../widgets/search_miss_skeleton_list.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;

const _searchMissHeroAsset = 'assets/images/search_miss/hero.webp';

/// Halaman list "Dicari warga" (ex-tab Kontribusi).
class SearchMissListPage extends HookConsumerWidget {
  const SearchMissListPage({super.key});

  static const _limit = 30;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(searchMissListProvider(_limit));
    await ref.read(searchMissListProvider(_limit).future);
  }

  Future<void> _openMissActions(BuildContext context, SearchMiss item) async {
    final l10n = AppLocalizations.of(context);
    AnalyticsService.instance.log(
      AnalyticsEvents.searchMissTap,
      params: {'miss_id': item.id},
    );
    final choice = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: SafeArea(
          top: false,
          child: FTileGroup(
            children: [
              FTile(
                title: Text(item.term),
                subtitle: Text(_missSubtitle(item, l10n)),
              ),
              FTile(
                title: Text(l10n.dictProposeThisWord),
                onPress: () => Navigator.pop(sheetContext, 'propose'),
              ),
              FTile(
                title: Text(l10n.dictCorrectSpellingCta),
                onPress: () => Navigator.pop(sheetContext, 'correct'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || choice == null) return;
    AnalyticsService.instance.log(
      AnalyticsEvents.contributeStart,
      params: {
        'guest': 1,
        'from': choice == 'correct' ? 'search_miss_correct' : 'search_miss',
      },
    );
    final q = Uri(
      queryParameters: <String, String>{
        'lemma': item.term,
        'search_in': item.searchIn,
        'miss_id': item.id,
        if (choice == 'correct') 'correction': '1',
      },
    ).query;
    context.push('/contribute?$q');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(AnalyticsService.instance.logSearchMissListOpen(from: 'home'));
      return null;
    }, const []);

    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final missesAsync = ref.watch(searchMissListProvider(_limit));

    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;
    const hPad = 12.0;

    Widget hint() => Text(
      'Pilih kata yang warga cari tapi belum ada, nanti form usulannya terbuka.',
      style: theme.typography.body.sm.copyWith(
        color: theme.colors.mutedForeground,
      ),
    );

    final bodySlivers = missesAsync.when<List<Widget>>(
      loading: () => [
        SliverToBoxAdapter(
          child: SearchMissSkeletonList(
            itemCount: 8,
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(hPad, 8, hPad, 32),
            header: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: hint(),
            ),
          ),
        ),
      ],
      error: (_, _) => [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(hPad, 8, hPad, 32),
          sliver: SliverToBoxAdapter(
            child: FAlert(
              variant: FAlertVariant.destructive,
              title: Text(l10n.searchMissLoadFailed),
              icon: const Icon(FLucideIcons.circleAlert),
            ),
          ),
        ),
      ],
      data: (items) => [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(hPad, 12, hPad, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              if (items.isEmpty)
                Text(
                  'Belum ada kata yang dicari warga. Coba lagi dalam beberapa saat, atau usulkan kata baru dari menu di atas.',
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                )
              else ...[
                hint(),
                const Gap(12),
                FTileGroup(
                  children: [
                    for (final item in items)
                      FTile(
                        title: Text(item.term),
                        subtitle: Text(_missSubtitle(item, l10n)),
                        suffix: Icon(
                          FLucideIcons.chevronRight,
                          color: theme.colors.mutedForeground,
                        ),
                        onPress: () => _openMissActions(context, item),
                      ),
                  ],
                ),
              ],
            ]),
          ),
        ),
      ],
    );

    return FScaffold(
      childPad: false,
      child: ProfileHeroShell(
        showBack: true,
        onBack: () => context.pop(),
        backLabel: l10n.commonBack,
        coverHeight: ProfileIdentityHeader.coverHeightOf(
          ProfileHeaderVariant.compact,
          MediaQuery.sizeOf(context).width,
        ),
        title: l10n.searchMissTitle,
        compactActions: true,
        scrollView: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: ProfileBarClearanceHeader(height: barOffset),
              ),
              SliverToBoxAdapter(
                child: OverlapAboveBox(
                  overlap: barOffset,
                  child: CoverHero(
                    asset: _searchMissHeroAsset,
                    title: l10n.searchMissTitle,
                    subtitle: l10n.searchMissHeroSubtitle,
                    semanticLabel: l10n.searchMissHeroSemantics,
                  ),
                ),
              ),
              ...bodySlivers,
            ],
          ),
        ),
      ),
    );
  }

  static String _missSubtitle(SearchMiss item, AppLocalizations l10n) {
    final direction = item.searchIn == 'translation'
        ? l10n.searchMissDirectionIdToSbs
        : l10n.searchMissDirectionSbsToId;
    return '$direction · ${l10n.searchMissHitCount(formatRibuan(item.hitCount))}';
  }
}
