import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cover_hero.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';
import '../../../../shared/widgets/profile_hero_shell.dart';
import '../../../../shared/widgets/profile_identity_header.dart';
import '../../../../shared/widgets/public_browse_list_divider.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../explore/explore_router.dart';
import '../../../user_profile/presentation/widgets/profile_activity_section.dart'
    show OverlapAboveBox, ProfileBarClearanceHeader;
import '../../karya_router.dart';
import '../../domain/karya.dart';
import '../karya_providers.dart';
import '../widgets/karya_book_poster_tile.dart';
import '../widgets/karya_cover_thumb.dart';
import '../widgets/karya_film_poster_tile.dart';
import '../widgets/karya_music_track_tile.dart';

const _karyaHeroAsset = 'assets/images/karya/hero.webp';

class KaryaListPage extends ConsumerStatefulWidget {
  const KaryaListPage({super.key});

  @override
  ConsumerState<KaryaListPage> createState() => _KaryaListPageState();
}

class _KaryaListPageState extends ConsumerState<KaryaListPage> {
  String? _kind;
  String _q = '';
  Timer? _debounce;
  final _scroll = ScrollController();

  KaryaBrowseQuery get _query => KaryaBrowseQuery(
        kind: _kind,
        q: _q,
      );

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logKaryaListOpen());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _q = value);
    });
  }

  Future<void> _propose() async {
    final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
    if (!authed) {
      context.push('/login');
      return;
    }
    final l10n = AppLocalizations.of(context);
    var handled = false;
    final path = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        void go(String value) {
          if (handled) return;
          handled = true;
          Navigator.of(sheetContext).pop(value);
        }

        return Padding(
          padding: MediaQuery.of(sheetContext).viewInsets,
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FTileGroup(
                  children: [
                    FTile(
                      title: Text(l10n.karyaContributePickTitle),
                      subtitle: Text(l10n.karyaContributePickSubtitle),
                    ),
                    FTile(
                      title: Text(l10n.karyaContributeMusic),
                      prefix: const Icon(FLucideIcons.music, size: 18),
                      onPress: () => go('music'),
                    ),
                    FTile(
                      title: Text(l10n.karyaContributeFilm),
                      prefix: const Icon(FLucideIcons.clapperboard, size: 18),
                      onPress: () => go('film'),
                    ),
                    FTile(
                      title: Text(l10n.karyaContributeBook),
                      prefix: const Icon(FLucideIcons.book, size: 18),
                      onPress: () => go('book'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || path == null) return;
    context.push(KaryaRouter.contributePath(kind: path));
  }

  Future<void> _reload() async {
    ref.invalidate(karyaBrowseProvider(_query));
    await ref.read(karyaBrowseProvider(_query).future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final listAsync = ref.watch(karyaBrowseProvider(_query));
    final barOffset =
        MediaQuery.paddingOf(context).top + ProfileHeroShell.barHeight;

    return ExcludeSemanticsOnExit(
      child: FScaffold(
        childPad: false,
        child: ProfileHeroShell(
          showBack: true,
          onBack: () => context.canPop()
              ? context.pop()
              : context.go(ExploreRouter.hub.path),
          backLabel: l10n.commonBack,
          coverHeight: ProfileIdentityHeader.coverHeightOf(
            ProfileHeaderVariant.compact,
            MediaQuery.sizeOf(context).width,
          ),
          title: l10n.karyaTitle,
          compactActions: true,
          actions: [
            ProfileHeroAction(
              icon: FLucideIcons.clipboardList,
              tooltip: l10n.karyaProposalsTitle,
              onPress: () async {
                final authed =
                    ref.read(authStatusProvider).value?.isAuth ?? false;
                if (!authed) {
                  context.push('/login');
                  return;
                }
                context.push(KaryaRouter.proposals.path);
              },
            ),
            ProfileHeroAction(
              icon: FLucideIcons.plus,
              tooltip: l10n.karyaContribute,
              onPress: _propose,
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
                      asset: _karyaHeroAsset,
                      title: l10n.karyaTitle,
                      subtitle: l10n.karyaListSubtitle,
                      semanticLabel: l10n.karyaHeroSemantics,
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
                      hint: l10n.karyaSearchPlaceholder,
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
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: _KindBar(
                      selected: _kind,
                      onSelect: (value) => setState(() => _kind = value),
                    ),
                  ),
                ),
                ...listAsync.when(
                  loading: () => [
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: FCircularProgress()),
                    ),
                  ],
                  error: (_, _) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(child: Text(l10n.karyaLoadFailed)),
                    ),
                  ],
                  data: (items) {
                    if (items.isEmpty) {
                      return [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _EmptyBody(
                            hasFilter: _kind != null || _q.trim().isNotEmpty,
                            onPropose: _propose,
                          ),
                        ),
                      ];
                    }
                    return [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          12,
                          8,
                          12,
                          MediaQuery.paddingOf(context).bottom + 16,
                        ),
                        sliver: SliverList.separated(
                          itemCount: items.length,
                          separatorBuilder: (context, _) =>
                              const PublicBrowseListDivider(),
                          itemBuilder: (context, i) {
                            final item = items[i];
                            if (_kind == 'music' && item.isMusic) {
                              return KaryaMusicTrackTile(item: item);
                            }
                            if (_kind == 'film' && item.isFilm) {
                              return KaryaFilmPosterTile(item: item);
                            }
                            if (_kind == 'book' && item.isBook) {
                              return KaryaBookPosterTile(item: item);
                            }
                            return _KaryaListTile(
                              item: item,
                              showKind: _kind == null,
                            );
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

class _KaryaListTile extends StatelessWidget {
  const _KaryaListTile({
    required this.item,
    required this.showKind,
  });

  final KaryaEntry item;
  final bool showKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final kindLabel = item.isMusic
        ? l10n.karyaKindMusic
        : item.isBook
            ? l10n.karyaKindBook
            : l10n.karyaKindFilm;
    final yearLabel =
        item.year == null ? null : l10n.karyaYearLabel(item.year!);
    final subtitle = showKind
        ? (yearLabel == null ? kindLabel : '$kindLabel · $yearLabel')
        : (yearLabel ?? kindLabel);

    return FTappable(
      onPress: () => context.push(KaryaRouter.detailPath(item.slug)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            KaryaCoverThumb(
              coverUrl: item.coverUrl,
              width: 40,
              height: 40,
              borderRadius: 8,
              icon: item.isMusic
                  ? FLucideIcons.disc3
                  : item.isBook
                      ? FLucideIcons.book
                      : FLucideIcons.clapperboard,
              iconSize: 18,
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
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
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

class _KindBar extends StatelessWidget {
  const _KindBar({
    required this.selected,
    required this.onSelect,
  });

  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip(
            label: l10n.usahaFilterAll,
            active: selected == null,
            onTap: () => onSelect(null),
          ),
          const Gap(6),
          _chip(
            label: l10n.karyaKindMusic,
            active: selected == 'music',
            onTap: () => onSelect('music'),
          ),
          const Gap(6),
          _chip(
            label: l10n.karyaKindFilm,
            active: selected == 'film',
            onTap: () => onSelect('film'),
          ),
          const Gap(6),
          _chip(
            label: l10n.karyaKindBook,
            active: selected == 'book',
            onTap: () => onSelect('book'),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: FBadge(
        variant: active ? FBadgeVariant.primary : FBadgeVariant.secondary,
        child: Text(label),
      ),
    );
  }
}

class _EmptyBody extends StatelessWidget {
  const _EmptyBody({
    required this.hasFilter,
    required this.onPropose,
  });

  final bool hasFilter;
  final VoidCallback onPropose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FLucideIcons.clapperboard,
            size: 40,
            color: theme.colors.mutedForeground,
          ),
          const Gap(10),
          Text(
            hasFilter ? l10n.karyaEmptyFilter : l10n.karyaEmpty,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(4),
          Text(
            hasFilter ? l10n.karyaEmptyFilterHint : l10n.karyaEmptyHint,
            textAlign: TextAlign.center,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FButton(
            variant: FButtonVariant.outline,
            onPress: onPropose,
            child: Text(l10n.karyaContribute),
          ),
        ],
      ),
    );
  }
}