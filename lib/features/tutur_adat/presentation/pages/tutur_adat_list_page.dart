import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../../shared/widgets/public_browse_list_divider.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../domain/tutur_adat.entity.dart';
import '../../tutur_adat_router.dart';
import '../providers/tutur_adat_list_providers.dart';
import '../utils/tutur_adat_auth.dart';
import '../utils/tutur_adat_back.dart';
import '../utils/tutur_adat_category_order.dart';
import '../widgets/tutur_adat_action_chips.dart';

const _tuturAdatHeroAsset = 'assets/images/tutur_adat/hero.webp';

class TuturAdatListPage extends ConsumerStatefulWidget {
  const TuturAdatListPage({super.key, this.initialCategoryId});
  final String? initialCategoryId;

  @override
  ConsumerState<TuturAdatListPage> createState() => _TuturAdatListPageState();
}

class _TuturAdatListPageState extends ConsumerState<TuturAdatListPage> {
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
      unawaited(AnalyticsService.instance.logTuturAdatListOpen());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  TuturAdatListQuery get _queryKey =>
      TuturAdatListQuery(categoryId: _categoryId, q: _query.trim());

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
    final state = ref.read(tuturAdatListProvider(_queryKey)).value;
    if (state == null ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.nextCursor == null) {
      return;
    }
    if (_scroll.position.maxScrollExtent - _scroll.position.pixels < 200) {
      _autoloadBusy = true;
      ref
          .read(tuturAdatListProvider(_queryKey).notifier)
          .loadMore()
          .whenComplete(() => _autoloadBusy = false);
    }
  }

  void _scheduleFillCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final state = ref.read(tuturAdatListProvider(_queryKey)).value;
      if (state == null || !state.hasMore || state.isLoadingMore) return;
      if (_scroll.position.maxScrollExtent <= _scroll.position.pixels) {
        _onScroll();
      }
    });
  }

  Future<void> _reload() =>
      ref.read(tuturAdatListProvider(_queryKey).notifier).reload(keepItems: true);

  Future<void> _openMyContributions() async {
    final l10n = AppLocalizations.of(context);
    final ok = await ensureTuturAdatAuth(
      context,
      ref,
      body: l10n.tuturAdatLoginMyContributionsBody,
    );
    if (!ok || !mounted) return;
    context.push(TuturAdatRouter.myContributions.path);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final queryKey = _queryKey;
    final listAsync = ref.watch(tuturAdatListProvider(queryKey));
    final categories = sortTuturAdatCategories(
      ref.watch(tuturAdatCategoriesProvider).value ?? [],
    );
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: false,
        child: ProfileHeroShell(
          showBack: true,
          onBack: () => tuturAdatPopOrGoExplore(context),
          backLabel: l10n.commonBack,
          coverHeight: ProfileIdentityHeader.coverHeightOf(
            ProfileHeaderVariant.compact,
            MediaQuery.sizeOf(context).width,
          ),
          title: l10n.tuturAdatTitle,
          compactActions: true,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.tuturAdatMyContributionsTitle,
              onPress: _openMyContributions,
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
                    child: _TuturAdatHero(l10n: l10n),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 4),
                    child: TuturAdatActionChips(),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                  sliver: SliverToBoxAdapter(
                    child: FTextField(
                      control: FTextFieldControl.managed(
                        onChange: (value) => _onSearchChanged(value.text),
                      ),
                      hint: l10n.tuturAdatSearchPlaceholder,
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
                      // Hanya jarak vertikal; gutter horizontal di dalam scroll
                      // (pola chip filter beranda - full-bleed).
                      padding: const EdgeInsets.only(top: 8),
                      child: _CategoryBar(
                        categories: categories,
                        selectedId: _categoryId,
                        allLabel: l10n.tuturAdatFilterAll,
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
                        msg: l10n.tuturAdatLoadFailed,
                        retryLabel: l10n.tuturAdatRetry,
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
                            title: l10n.tuturAdatEmptyTitle,
                            body: l10n.tuturAdatEmptyBody,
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
                            return _EntryListTile(item: state.items[i]);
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

class _TuturAdatHero extends StatelessWidget {
  const _TuturAdatHero({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final coverHeight = ProfileIdentityHeader.coverHeightOf(
      ProfileHeaderVariant.compact,
      MediaQuery.sizeOf(context).width,
    );

    return SizedBox(
      height: coverHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_tuturAdatHeroAsset, fit: BoxFit.cover),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.4, 1.0],
                  colors: [
                    Color(0x40000000),
                    Color(0x14000000),
                    Color(0x33000000),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _HeroGlassBand(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.tuturAdatTitle,
                    style: theme.typography.body.lg.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colors.foreground,
                      height: 1.2,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    l10n.tuturAdatHeroSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroGlassBand extends StatelessWidget {
  const _HeroGlassBand({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).brightness == Brightness.light
        ? Colors.white
        : Colors.black;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.4, 0.7, 1.0],
          colors: [
            base.withValues(alpha: 0),
            base.withValues(alpha: 0.78),
            base.withValues(alpha: 0.92),
            base.withValues(alpha: 0.96),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 14),
        child: child,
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

  final List<TuturAdatCategory> categories;
  final String? selectedId;
  final String allLabel;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = <({String? id, String label})>[
      (id: null, label: allLabel),
      for (final c in categories) (id: c.id, label: c.name),
    ];
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final item = items[i];
          final selected = selectedId == item.id;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(item.id),
            child: FBadge(
              variant: selected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(item.label),
            ),
          );
        },
      ),
    );
  }
}

const _kListLeadingSize = 40.0;

class _EntryListTile extends StatelessWidget {
  const _EntryListTile({required this.item});

  final TuturAdatEntryListItem item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final tags = item.tags
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);
    final categoryName = item.category?.name.trim() ?? '';
    final tagLine = tags.isNotEmpty ? tags.join(', ') : categoryName;

    return FTappable(
      onPress: () => context.push(TuturAdatRouter.detailPath(item.slug)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: _kListLeadingSize,
              height: _kListLeadingSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.secondary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colors.border),
                ),
                child: Center(
                  child: Icon(
                    FLucideIcons.scrollText,
                    size: 18,
                    color: theme.colors.foreground,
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
              size: 18,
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
          for (var i = 0; i < 6; i++) ...[
            if (i > 0) const PublicBrowseListDivider(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Bone(width: _kListLeadingSize, height: _kListLeadingSize),
                  Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Bone(width: 220, height: 14),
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
  const _EmptyBody({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.scrollText,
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
