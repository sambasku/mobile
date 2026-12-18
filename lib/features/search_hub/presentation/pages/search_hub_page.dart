import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../domain/search_hub_models.dart';
import '../providers/search_hub_providers.dart';
import '../search_hub_navigation.dart';
import '../widgets/search_hub_kind_drawer.dart';

/// Hub pencarian generik (#518).
class SearchHubPage extends ConsumerStatefulWidget {
  const SearchHubPage({super.key});

  @override
  ConsumerState<SearchHubPage> createState() => _SearchHubPageState();
}

class _SearchHubPageState extends ConsumerState<SearchHubPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logSearchHubOpen());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final state = ref.watch(searchHubProvider);
    final notifier = ref.read(searchHubProvider.notifier);

    final titleStyle = theme.typography.body.sm.copyWith(
      fontWeight: FontWeight.w600,
    );

    final filterActive = state.chip != SearchHubChip.all;

    // childPad false: inset manual di field/list (pola full-bleed).
    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        title: Text(l10n.searchHubTitle, style: titleStyle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
        suffixes: [
          FHeaderAction(
            icon: Icon(
              FLucideIcons.listFilter,
              color: filterActive
                  ? theme.colors.primary
                  : theme.colors.foreground,
            ),
            onPress: () {
              FocusManager.instance.primaryFocus?.unfocus();
              showSearchHubKindDrawer(
                context,
                selected: state.chip,
                onSelect: notifier.setChip,
              );
            },
            semanticsLabel: l10n.searchHubFilterOpen,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
            child: FTextField(
              control: FTextFieldControl.managed(
                controller: _controller,
                onChange: (value) => notifier.onQueryChanged(value.text),
              ),
              focusNode: _focus,
              textInputAction: TextInputAction.search,
              hint: l10n.searchHubHint,
              clearable: (value) => value.text.isNotEmpty,
              style: FTextFieldStyleDelta.delta(
                contentPadding: const EdgeInsetsGeometryDelta.value(
                  EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                constraints: const BoxConstraints(minHeight: 36),
              ),
              // Pola list wisata/usaha: prefixIconBuilder (start:12 end:4).
              prefixBuilder: (context, style, variants) =>
                  FTextField.prefixIconBuilder(
                    context,
                    style,
                    variants,
                    const Icon(FLucideIcons.search),
                  ),
            ),
          ),
          if (filterActive)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Text(
                l10n.searchHubFilterActiveLabel(
                  searchHubChipLabel(l10n, state.chip),
                ),
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
          Expanded(child: _buildBody(context, l10n, state, notifier)),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    SearchHubState state,
    SearchHubNotifier notifier,
  ) {
    final theme = context.theme;
    if (!state.hasQuery) {
      return _buildEmptyQuery(context, l10n, state, notifier);
    }
    if (state.isSearching && state.results.isEmpty) {
      return const Center(child: FCircularProgress());
    }
    if (state.searchError && state.results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.searchHubError,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () => notifier.onQueryChanged(state.query),
                child: Text(l10n.searchHubRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (state.results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.searchHubEmptyResults,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
      );
    }
    if (state.chip == SearchHubChip.all) {
      return _buildGroupedResults(context, l10n, state, notifier);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      itemCount: state.results.length,
      separatorBuilder: (_, _) => const Gap(2),
      itemBuilder: (context, i) =>
          _ResultTile(item: state.results[i], showKind: false),
    );
  }

  Widget _buildEmptyQuery(
    BuildContext context,
    AppLocalizations l10n,
    SearchHubState state,
    SearchHubNotifier notifier,
  ) {
    final theme = context.theme;
    if (state.isLoadingTrending && !state.trendingLoaded) {
      return const Center(child: FCircularProgress());
    }
    if (state.trendingError && state.trending.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.searchHubError,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () => unawaited(notifier.loadTrending()),
                child: Text(l10n.searchHubRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (state.trending.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.searchHubEmptyTrending,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      itemCount: state.trending.length + 1,
      separatorBuilder: (_, _) => const Gap(2),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              l10n.searchHubTrendingTitle,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        final item = state.trending[i - 1];
        return _TrendingTile(item: item);
      },
    );
  }

  Widget _buildGroupedResults(
    BuildContext context,
    AppLocalizations l10n,
    SearchHubState state,
    SearchHubNotifier notifier,
  ) {
    final theme = context.theme;

    final groups = <SearchHubChip, List<HubSearchItem>>{
      SearchHubChip.hashtag: [],
      SearchHubChip.user: [],
      SearchHubChip.word: [],
      SearchHubChip.content: [],
      SearchHubChip.explore: [],
    };
    for (final item in state.results) {
      final key = switch (item.kind) {
        'hashtag' => SearchHubChip.hashtag,
        'user' => SearchHubChip.user,
        'word' => SearchHubChip.word,
        'content' => SearchHubChip.content,
        'explore' => SearchHubChip.explore,
        _ => null,
      };
      if (key != null) groups[key]!.add(item);
    }

    final children = <Widget>[];
    for (final chip in [
      SearchHubChip.hashtag,
      SearchHubChip.user,
      SearchHubChip.word,
      SearchHubChip.content,
      SearchHubChip.explore,
    ]) {
      final items = groups[chip]!;
      if (items.isEmpty) continue;
      final preview = items.take(3).toList();
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _sectionTitle(l10n, chip),
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (items.length > 3)
                GestureDetector(
                  onTap: () => notifier.setChip(chip),
                  child: Text(
                    l10n.searchHubSeeAll,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      for (final item in preview) {
        children.add(_ResultTile(item: item, showKind: false));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      children: children,
    );
  }
}

class _TrendingTile extends StatelessWidget {
  const _TrendingTile({required this.item});

  final TrendingHashtag item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          unawaited(
            AnalyticsService.instance.logHashtagTrendingTap(tag: item.tag),
          );
          openTrendingHashtag(context, item.tag);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                FLucideIcons.hash,
                size: 14,
                color: theme.colors.mutedForeground,
              ),
              const Gap(8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${item.tag}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    if (item.recentAuthors > 0) ...[
                      const Gap(1),
                      Text(
                        l10n.searchHubTrendingAuthors(item.recentAuthors),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.item, required this.showKind});

  final HubSearchItem item;
  final bool showKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final title = _title(l10n, item);
    final subtitle = _subtitle(l10n, item);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          unawaited(
            AnalyticsService.instance.logSearchHubResultTap(
              kind: item.kind,
              id: item.id,
              tag: switch (item) {
                HubSearchHashtag(:final tag) => tag,
                _ => null,
              },
            ),
          );
          openHubSearchItem(context, item);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            // Center: ikon sejajar baris judul (bukan top+offset yang miring).
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (item case HubSearchUser(:final avatarUrl, :final displayName, :final username))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: UserAvatar(
                    imageUrl: avatarUrl,
                    name: displayPublicAccountLabel(
                      displayName: displayName,
                      username: username,
                    ),
                    size: 28,
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: theme.colors.muted,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(
                          _iconFor(item),
                          size: 14,
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const Gap(1),
                      Text(
                        [
                          if (showKind) _kindLabel(l10n, item.kind),
                          subtitle,
                        ].where((s) => s.isNotEmpty).join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(HubSearchItem item) {
    return switch (item) {
      HubSearchHashtag() => FLucideIcons.hash,
      HubSearchWord() => FLucideIcons.bookOpen,
      HubSearchContent() => FLucideIcons.messageSquare,
      HubSearchUser() => FLucideIcons.user,
      HubSearchExplore(:final sourceKind) => switch (sourceKind) {
        'komunitas' => FLucideIcons.users,
        'acara' => FLucideIcons.calendarDays,
        'kuliner' => FLucideIcons.utensilsCrossed,
        'usaha' => FLucideIcons.store,
        'layanan' => FLucideIcons.phone,
        'pantun' => FLucideIcons.feather,
        'tutur_adat' => FLucideIcons.scrollText,
        'bekesah' => FLucideIcons.bookOpen,
        _ => FLucideIcons.compass,
      },
    };
  }

  String _title(AppLocalizations l10n, HubSearchItem item) {
    return switch (item) {
      HubSearchHashtag(:final tag) => '#$tag',
      HubSearchUser(:final displayName, :final username) =>
        displayPublicAccountLabel(
          displayName: displayName,
          username: username,
        ),
      HubSearchWord(:final lemma) => lemma,
      HubSearchContent(:final preview) =>
        preview.isEmpty ? l10n.searchHubContentFallback : preview,
      HubSearchExplore(:final preview) =>
        preview.isEmpty ? l10n.searchHubExploreFallback : preview,
    };
  }

  String? _subtitle(AppLocalizations l10n, HubSearchItem item) {
    return switch (item) {
      HubSearchHashtag() => l10n.searchHubSectionHashtag,
      HubSearchUser(:final username) =>
        username.isEmpty ? null : '@$username',
      HubSearchWord() => l10n.searchHubSectionWord,
      HubSearchContent(:final sourceKind, :final createdAt) => [
          _contentSourceLabel(l10n, sourceKind),
          formatRelativeCompact(createdAt),
        ].where((s) => s.isNotEmpty).join(' · '),
      HubSearchExplore(:final sourceKind, :final createdAt) => [
          _exploreSourceLabel(l10n, sourceKind),
          formatRelativeCompact(createdAt),
        ].where((s) => s.isNotEmpty).join(' · '),
    };
  }
}

String _sectionTitle(AppLocalizations l10n, SearchHubChip chip) {
  return switch (chip) {
    SearchHubChip.all => l10n.searchHubChipAll,
    SearchHubChip.hashtag => l10n.searchHubSectionHashtag,
    SearchHubChip.user => l10n.searchHubSectionPeople,
    SearchHubChip.word => l10n.searchHubSectionWord,
    SearchHubChip.content => l10n.searchHubSectionContent,
    SearchHubChip.explore => l10n.searchHubSectionExplore,
  };
}

String _kindLabel(AppLocalizations l10n, String kind) {
  return switch (kind) {
    'hashtag' => l10n.searchHubSectionHashtag,
    'user' => l10n.searchHubSectionPeople,
    'word' => l10n.searchHubSectionWord,
    'content' => l10n.searchHubSectionContent,
    'explore' => l10n.searchHubSectionExplore,
    _ => kind,
  };
}

String _contentSourceLabel(AppLocalizations l10n, String sourceKind) {
  return switch (sourceKind) {
    'jinye' => l10n.hashtagTimelineKindJinye,
    'chat' => l10n.hashtagTimelineKindChat,
    'discussion' => l10n.hashtagTimelineKindDiscussion,
    'discussion_reply' => l10n.hashtagTimelineKindDiscussionReply,
    'comment' => l10n.hashtagTimelineKindComment,
    _ => sourceKind,
  };
}

String _exploreSourceLabel(AppLocalizations l10n, String sourceKind) {
  return switch (sourceKind) {
    'komunitas' => l10n.exploreCategoryKomunitas,
    'acara' => l10n.exploreCategoryAcara,
    'kuliner' => l10n.exploreCategoryKuliner,
    'usaha' => l10n.usahaTitle,
    'layanan' => l10n.exploreCategoryLayanan,
    'pantun' => l10n.exploreCategoryPantun,
    'tutur_adat' => l10n.tuturAdatTitle,
    'bekesah' => l10n.exploreCategoryBekesah,
    _ => sourceKind,
  };
}
