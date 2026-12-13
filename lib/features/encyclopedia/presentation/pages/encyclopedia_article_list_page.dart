import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../../shared/widgets/public_browse_list_divider.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../domain/encyclopedia.entity.dart';
import '../../encyclopedia_router.dart';
import '../providers/encyclopedia_list_providers.dart';
import '../utils/encyclopedia_auth.dart';
import '../utils/encyclopedia_back.dart';

const _kCoverSize = 64.0;
const _encyclopediaHeroAsset = 'assets/images/encyclopedia/hero.webp';

class EncyclopediaArticleListPage extends ConsumerStatefulWidget {
  const EncyclopediaArticleListPage({super.key, this.initialCategoryId});
  final String? initialCategoryId;

  @override
  ConsumerState<EncyclopediaArticleListPage> createState() =>
      _EncyclopediaArticleListPageState();
}

class _EncyclopediaArticleListPageState
    extends ConsumerState<EncyclopediaArticleListPage> {
  String? _categoryId;
  String _query = '';
  final _scroll = ScrollController();
  Timer? _debounce;
  bool _autoloadBusy = false;
  Object? _fillToken;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
    _scroll.addListener(_onScroll);
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logEncyclopediaListOpen());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  EncyclopediaListQuery get _queryKey =>
      EncyclopediaListQuery(categoryId: _categoryId, q: _query.trim());

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() => _query = value);
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _onScroll() {
    if (_autoloadBusy || !_scroll.hasClients) return;
    final state = ref.read(encyclopediaListProvider(_queryKey)).value;
    if (state == null ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.nextCursor == null) {
      return;
    }
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels < 200) {
      _autoloadBusy = true;
      ref
          .read(encyclopediaListProvider(_queryKey).notifier)
          .loadMore()
          .whenComplete(() => _autoloadBusy = false);
    }
  }

  void _scheduleFillCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final state = ref.read(encyclopediaListProvider(_queryKey)).value;
      if (state == null || !state.hasMore || state.isLoadingMore) return;
      if (_scroll.position.maxScrollExtent <= _scroll.position.pixels) {
        _onScroll();
      }
    });
  }

  Future<void> _reload() => ref
      .read(encyclopediaListProvider(_queryKey).notifier)
      .reload(keepItems: true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final queryKey = _queryKey;
    final listAsync = ref.watch(encyclopediaListProvider(queryKey));
    final categories = ref.watch(encyclopediaCategoriesProvider).value ?? [];
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: false,
        child: ProfileHeroShell(
          showBack: true,
          onBack: () => encyclopediaPopOrGoExplore(context),
          backLabel: l10n.commonBack,
          coverHeight: ProfileIdentityHeader.coverHeightOf(
            ProfileHeaderVariant.compact,
            MediaQuery.sizeOf(context).width,
          ),
          title: l10n.encyclopediaTitle,
          compactActions: true,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.encyclopediaMyContributionsTitle,
              onPress: () async {
                final ok = await ensureEncyclopediaAuth(
                  context,
                  ref,
                  body: l10n.encyclopediaLoginMyContributionsBody,
                );
                if (!ok || !context.mounted) return;
                context.push(EncyclopediaRouter.myContributions.path);
              },
            ),
            ProfileHeroAction(
              icon: FLucideIcons.plus,
              tooltip: l10n.encyclopediaContributeTitle,
              onPress: () async {
                final ok = await ensureEncyclopediaAuth(
                  context,
                  ref,
                  body: l10n.encyclopediaLoginContributeBody,
                );
                if (!ok || !context.mounted) return;
                context.push(EncyclopediaRouter.contribute.path);
              },
            ),
          ],
          scrollView: RefreshIndicator(
            onRefresh: _reload,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileBarClearanceHeader(height: barOffset),
                ),
                SliverToBoxAdapter(
                  child: OverlapAboveBox(
                    overlap: barOffset,
                    child: CoverHero(
                      asset: _encyclopediaHeroAsset,
                      title: l10n.encyclopediaTitle,
                      subtitle: l10n.encyclopediaSubtitle,
                      semanticLabel: l10n.encyclopediaHeroSemantics,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  sliver: SliverToBoxAdapter(
                    child: FTextField(
                      control: FTextFieldControl.managed(
                        onChange: (value) => _onSearchChanged(value.text),
                      ),
                      hint: l10n.encyclopediaSearchPlaceholder,
                      textInputAction: TextInputAction.search,
                      clearable: (value) => value.text.isNotEmpty,
                      prefixBuilder: (context, style, variants) =>
                          FTextField.prefixIconBuilder(
                            context,
                            style,
                            variants,
                            const Icon(FLucideIcons.search),
                          ),
                    ),
                  ),
                ),
                if (categories.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: _CategoryBar(
                        categories: categories,
                        selectedId: _categoryId,
                        allLabel: l10n.encyclopediaFilterAll,
                        onSelect: (id) {
                          setState(() => _categoryId = id);
                          if (_scroll.hasClients) _scroll.jumpTo(0);
                        },
                      ),
                    ),
                  ),
                ...listAsync.when(
                  loading: () => [
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(12, 8, 12, 16),
                      sliver: SliverToBoxAdapter(child: _SkeletonList()),
                    ),
                  ],
                  error: (_, _) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _ErrorBody(
                        msg: l10n.encyclopediaLoadFailed,
                        retryLabel: l10n.encyclopediaRetry,
                        onRetry: _reload,
                      ),
                    ),
                  ],
                  data: (state) {
                    if (state.items.isEmpty) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyBody(
                            title: l10n.encyclopediaEmptyTitle,
                            body: l10n.encyclopediaEmptyBody,
                          ),
                        ),
                      ];
                    }
                    final fillToken = Object.hash(
                      queryKey,
                      state.items.length,
                      state.hasMore,
                    );
                    if (state.hasMore && fillToken != _fillToken) {
                      _fillToken = fillToken;
                      _scheduleFillCheck();
                    }
                    final count =
                        state.items.length + (state.isLoadingMore ? 1 : 0);
                    return [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          12,
                          8,
                          12,
                          MediaQuery.paddingOf(context).bottom + 16,
                        ),
                        sliver: SliverList.separated(
                          itemCount: count,
                          separatorBuilder: (context, _) =>
                              const PublicBrowseListDivider(),
                          itemBuilder: (context, i) {
                            if (i >= state.items.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: FCircularProgress(size: .sm),
                                ),
                              );
                            }
                            return _ArticleListTile(item: state.items[i]);
                          },
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.categories,
    required this.selectedId,
    required this.allLabel,
    required this.onSelect,
  });

  final List<EncyclopediaCategory> categories;
  final String? selectedId;
  final String allLabel;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onSelect(null),
            child: FBadge(
              variant: selectedId == null
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(allLabel),
            ),
          ),
          for (final category in categories) ...[
            const Gap(6),
            GestureDetector(
              onTap: () => onSelect(category.id),
              child: FBadge(
                variant: selectedId == category.id
                    ? FBadgeVariant.primary
                    : FBadgeVariant.secondary,
                child: Text(category.name),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ArticleListTile extends StatelessWidget {
  const _ArticleListTile({required this.item});

  final EncyclopediaArticleListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final tags = item.tags
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final tagLine = tags.isNotEmpty
        ? tags.join(', ')
        : item.category.name;
    final cover = item.coverUrl?.trim();
    final hasCover = cover != null && cover.isNotEmpty;

    return FTappable(
      onPress: () => context.push(EncyclopediaRouter.detailPath(item.slug)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _kCoverSize,
              height: _kCoverSize,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: hasCover
                    ? CachedNetworkImageWithFallback(
                        imageUrl:
                            displayImageUrl(cover, width: 128) ?? cover,
                        fallbackUrl: cover,
                        fit: BoxFit.cover,
                      )
                    : ColoredBox(
                        color: theme.colors.muted,
                        child: Center(
                          child: Icon(
                            FLucideIcons.bookOpen,
                            size: 28,
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
              ),
            ),
            const Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (tagLine.isNotEmpty) ...[
                    const Gap(4),
                    Text(
                      tagLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Gap(8),
            Icon(
              FLucideIcons.chevronRight,
              size: 16,
              color: theme.colors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = context.theme.colors.muted;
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
      child: Column(
        children: [
          for (var i = 0; i < 8; i++) ...[
            if (i > 0) const PublicBrowseListDivider(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Bone(
                    width: _kCoverSize,
                    height: _kCoverSize,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone(width: 200, height: 14),
                        Gap(6),
                        Bone(width: 140, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.bookOpen,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({
    required this.msg,
    required this.retryLabel,
    required this.onRetry,
  });

  final String msg;
  final String retryLabel;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FAlert(title: Text(msg)),
          const Gap(16),
          FButton(onPress: () => onRetry(), child: Text(retryLabel)),
        ],
      ),
    );
  }
}
