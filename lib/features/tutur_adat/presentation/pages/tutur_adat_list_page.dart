import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/public_browse_list_divider.dart';
import '../../domain/tutur_adat.entity.dart';
import '../../tutur_adat_router.dart';
import '../providers/tutur_adat_list_providers.dart';
import '../utils/tutur_adat_auth.dart';
import '../utils/tutur_adat_back.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final queryKey = _queryKey;
    final listAsync = ref.watch(tuturAdatListProvider(queryKey));
    final categories = ref.watch(tuturAdatCategoriesProvider).value ?? [];

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: true,
        header: FHeader.nested(
          title: Text(l10n.tuturAdatTitle),
          prefixes: [
            FHeaderAction.back(
              onPress: () => tuturAdatPopOrGoExplore(context),
            ),
          ],
          suffixes: [
            FHeaderAction(
              icon: const Icon(FLucideIcons.clipboardList),
              onPress: () async {
                final ok = await ensureTuturAdatAuth(
                  context,
                  ref,
                  body: l10n.tuturAdatLoginMyContributionsBody,
                );
                if (!ok || !context.mounted) return;
                context.push(TuturAdatRouter.myContributions.path);
              },
            ),
            FHeaderAction(
              icon: const Icon(FLucideIcons.plus),
              onPress: () async {
                final ok = await ensureTuturAdatAuth(
                  context,
                  ref,
                  body: l10n.tuturAdatLoginContributeBody,
                );
                if (!ok || !context.mounted) return;
                context.push(TuturAdatRouter.contribute.path);
              },
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FTextField(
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
            const Gap(8),
            if (categories.isNotEmpty) ...[
              _CategoryBar(
                categories: categories,
                selectedId: _categoryId,
                allLabel: l10n.tuturAdatFilterAll,
                onSelect: (id) {
                  setState(() => _categoryId = id);
                  if (_scroll.hasClients) _scroll.jumpTo(0);
                },
              ),
              const Gap(8),
            ],
            Expanded(
              child: listAsync.when(
                loading: () => const _SkeletonList(),
                error: (_, _) => _ErrorBody(
                  msg: l10n.tuturAdatLoadFailed,
                  retryLabel: l10n.tuturAdatRetry,
                  onRetry: _reload,
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return _EmptyBody(
                      title: l10n.tuturAdatEmptyTitle,
                      body: l10n.tuturAdatEmptyBody,
                      onRefresh: _reload,
                    );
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
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView.separated(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.paddingOf(context).bottom,
                      ),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount:
                          state.items.length + (state.isLoadingMore ? 1 : 0),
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
                  );
                },
              ),
            ),
          ],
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

  final List<TuturAdatCategory> categories;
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
    final tagLine = tags.isNotEmpty
        ? tags.join(', ')
        : categoryName;

    return FTappable(
      onPress: () => context.push(TuturAdatRouter.detailPath(item.slug)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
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
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: 8,
        separatorBuilder: (context, _) => const PublicBrowseListDivider(),
        itemBuilder: (_, _) => const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone(width: 220, height: 14),
              Gap(6),
              Bone(width: 140, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.title,
    required this.body,
    required this.onRefresh,
  });

  final String title;
  final String body;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const Gap(48),
          Center(
            child: Icon(
              FLucideIcons.scrollText,
              size: 40,
              color: theme.colors.mutedForeground,
            ),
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
