import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import '../dictionary_labels.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/word_detail.dart';
import '../models/word_list_state.dart';
import '../providers/search_history_provider.dart';
import '../providers/categories_provider.dart';
import '../providers/word_list_providers.dart';
import '../providers/lemma_merge_selection_provider.dart';
import '../widgets/alphabet_letter_strip.dart';
import '../widgets/dict_category_drawer.dart';
import '../widgets/dict_search_direction_toggle.dart';
import '../widgets/lemma_merge_selection_bar.dart';
import '../widgets/lemma_merge_word_tile.dart';
import '../../../../shared/widgets/exclude_semantics_on_exit.dart';

/// Daftar kata. q kosong di mode Sambas = A-Z (`GET /words`).
/// Setelah jeda ketikan (~700 ms) fetch + boleh rekam miss; Enter/blur
/// tetap commit segera tanpa menunggu jeda.
class WordListPage extends HookConsumerWidget {
  const WordListPage({
    super.key,
    this.autofocus = false,
    this.initialLetter,
  });

  /// true saat dibuka dari kolom cari beranda (`?focus=1`).
  final bool autofocus;

  /// Huruf dari query `?letter=` atau redirect `/huruf/:letter`.
  final String? initialLetter;

  static const _blurIdleMs = 600;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wordListProvider);
    final notifier = ref.read(wordListProvider.notifier);
    final controller = useTextEditingController(text: state.q);
    final focusNode = useFocusNode();
    final scroll = useScrollController();
    final history = ref.watch(searchHistoryControllerProvider);
    final categories = ref.watch(categoriesProvider);
    final showHistory =
        state.q.trim().isEmpty &&
        !state.isLoading &&
        state.items.isEmpty &&
        history.isNotEmpty;

    useEffect(() {
      if (!autofocus) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        focusNode.requestFocus();
      });
      return null;
    }, [autofocus]);

    final initialLetterApplied = useRef(false);
    useEffect(() {
      final letter = initialLetter;
      if (letter == null || initialLetterApplied.value) return null;
      initialLetterApplied.value = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        notifier.onLetterChanged(letter);
      });
      return null;
    }, [initialLetter, notifier]);

    // Blur idle: setelah field kehilangan fokus, commit miss.
    useEffect(() {
      Timer? blurTimer;
      void onFocusChange() {
        if (focusNode.hasFocus) {
          blurTimer?.cancel();
          return;
        }
        blurTimer?.cancel();
        blurTimer = Timer(const Duration(milliseconds: _blurIdleMs), () {
          notifier.commitSearch();
        });
      }

      focusNode.addListener(onFocusChange);
      return () {
        blurTimer?.cancel();
        focusNode.removeListener(onFocusChange);
      };
    }, [focusNode, notifier]);

    useEffect(() {
      void listener() {
        if (!scroll.hasClients) return;
        if (scroll.position.maxScrollExtent - scroll.position.pixels < 200) {
          notifier.loadMore();
        }
      }

      scroll.addListener(listener);
      return () => scroll.removeListener(listener);
    }, [scroll]);

    // Halaman pertama yang lebih pendek dari layar tidak memicu scroll,
    // jadi sisa halaman tidak pernah dimuat.
    useEffect(
      () {
        if (state.isLoading ||
            state.isLoadingMore ||
            !state.hasMore ||
            state.errorMessage != null) {
          return null;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!scroll.hasClients) return;
          if (scroll.position.maxScrollExtent - scroll.position.pixels < 200) {
            notifier.loadMore();
          }
        });
        return null;
      },
      [
        state.items.length,
        state.hasMore,
        state.isLoading,
        state.isLoadingMore,
        state.errorMessage,
      ],
    );

    final theme = context.theme;

    final mergeSel = ref.watch(lemmaMergeSelectionProvider);
    final showLetterShortcuts =
        state.searchIn == 'lemma' && state.q.trim().isEmpty;
    final categoryItems = categories.maybeWhen(
      data: (items) => items,
      orElse: () => const <WordCategory>[],
    );
    final showCategoryFilter =
        state.searchIn == 'lemma' && categoryItems.isNotEmpty;

    return ExcludeSemanticsOnExit(
      child: PopScope(
        canPop: !mergeSel.active,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && mergeSel.active) {
            ref.read(lemmaMergeSelectionProvider.notifier).cancel();
          }
        },
        child: FScaffold(
        footer: const LemmaMergeSelectionBar(),
        childPad: true,
        header: FHeader.nested(
          title: Text(AppLocalizations.of(context).dictWordListHeaderTitle),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
          suffixes: [
            if (showCategoryFilter)
              FHeaderAction(
                icon: Icon(
                  FLucideIcons.listFilter,
                  color: state.filters.isActive
                      ? theme.colors.primary
                      : theme.colors.foreground,
                ),
                onPress: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  showDictFilterDrawer(
                    context,
                    categories: categoryItems,
                    filters: state.filters,
                    onApply: notifier.onFiltersChanged,
                  );
                },
                semanticsLabel:
                    AppLocalizations.of(context).dictCategoryFilterOpen,
              ),
          ],
        ),
        child: Column(
          children: [
            AnimatedSize(
              duration: kDictSearchToggleAnim,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FTextField(
                    control: FTextFieldControl.managed(
                      controller: controller,
                      onChange: (value) => notifier.onQueryChanged(value.text),
                    ),
                    focusNode: focusNode,
                    textInputAction: TextInputAction.search,
                    onSubmit: (_) => notifier.commitSearch(),
                    hint: state.searchIn == 'translation'
                        ? AppLocalizations.of(context).dictSearchIndonesianHint
                        : AppLocalizations.of(context).dictSearchSambasHint,
                    clearable: (value) => value.text.isNotEmpty,
                    prefixBuilder: (context, style, variants) {
                      void toggleSearchIn() {
                        FocusManager.instance.primaryFocus?.unfocus();
                        notifier.onSearchInChanged(
                          state.searchIn == 'lemma' ? 'translation' : 'lemma',
                        );
                      }

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DictSearchDirectionFieldPrefix(
                            searchIn: state.searchIn,
                            onToggle: toggleSearchIn,
                          ),
                          Container(
                            width: 1,
                            height: 20,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            color: theme.colors.border,
                          ),
                        ],
                      );
                    },
                  ),
                  if (showLetterShortcuts) ...[
                    const Gap(10),
                    AlphabetLetterStrip(
                      activeLetter: state.letter,
                      onLetterSelected: notifier.onLetterChanged,
                    ),
                  ],
                ],
              ),
            ),
            const Gap(10),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 6, 0, 0),
                child: FAlert(
                  variant: FAlertVariant.destructive,
                  title: Text(state.errorMessage!),
                ),
              ),
            if (showHistory)
              _SearchHistorySection(
                history: history,
                onPick: (q) {
                  controller.text = q;
                  notifier.onQueryChanged(q);
                  notifier.commitSearch();
                },
                onRemove: (q) => ref
                    .read(searchHistoryControllerProvider.notifier)
                    .remove(q),
                onClear: () =>
                    ref.read(searchHistoryControllerProvider.notifier).clear(),
              )
            else
              Expanded(
                child: AnimatedSwitcher(
                  duration: kDictSearchToggleAnim,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      ...previous,
                      ?current,
                    ],
                  ),
                  transitionBuilder: dictSearchPanelTransition,
                  child: KeyedSubtree(
                    key: ValueKey<String>(state.searchIn),
                    child: _buildBody(context, ref, theme, state, scroll),
                  ),
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    FThemeData theme,
    WordListState state,
    ScrollController scroll,
  ) {
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final skeletonPerPage = (viewportHeight ~/ 80) + 2;

    if (state.isLoading) {
      return _ListSkeleton(itemCount: skeletonPerPage);
    }

    if (state.items.isEmpty) {
      final query = state.q.trim();
      final askIndonesia = state.searchIn == 'translation' && query.isEmpty;
      // Header + search + kategori menyisakan tinggi kecil; Column tanpa
      // scroll overflow ~60px saat miss + 2 CTA + retry.
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      askIndonesia ? FLucideIcons.search : FLucideIcons.list,
                      size: 40,
                      color: theme.colors.mutedForeground,
                    ),
                    const Gap(8),
                    Text(
                      askIndonesia
                          ? AppLocalizations.of(
                              context,
                            ).dictSearchIndonesianEmpty
                          : query.isEmpty
                          ? AppLocalizations.of(context).dictNoPublishedWord
                          : AppLocalizations.of(
                              context,
                            ).dictNoMatchFor(query),
                      textAlign: TextAlign.center,
                      style: theme.typography.body.md.copyWith(
                        color: theme.colors.foreground,
                      ),
                    ),
                    if (query.isNotEmpty) ...[
                      const Gap(4),
                      Text(
                        AppLocalizations.of(context).dictNotInDictionary,
                        textAlign: TextAlign.center,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                      const Gap(12),
                      FButton(
                        onPress: () {
                          final params = Uri(
                            queryParameters: {
                              'lemma': query,
                              'search_in': state.searchIn,
                              if (state.lastSearchMissId != null)
                                'miss_id': state.lastSearchMissId!,
                            },
                          ).query;
                          context.push('/contribute?$params');
                        },
                        child: Text(
                          AppLocalizations.of(context).dictProposeThisWord,
                        ),
                      ),
                      const Gap(8),
                      FButton(
                        variant: FButtonVariant.outline,
                        onPress: () {
                          final params = Uri(
                            queryParameters: {
                              'lemma': query,
                              'search_in': state.searchIn,
                              'correction': '1',
                              if (state.lastSearchMissId != null)
                                'miss_id': state.lastSearchMissId!,
                            },
                          ).query;
                          context.push('/contribute?$params');
                        },
                        child: Text(
                          AppLocalizations.of(context).dictCorrectSpellingCta,
                        ),
                      ),
                    ],
                    if (!askIndonesia) ...[
                      const Gap(8),
                      FButton(
                        onPress: () =>
                            ref.read(wordListProvider.notifier).load(),
                        variant: FButtonVariant.outline,
                        prefix: const Icon(FLucideIcons.rotateCcw),
                        child: Text(AppLocalizations.of(context).commonRetry),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(wordListProvider.notifier).load(),
              child: NotificationListener<UserScrollNotification>(
                onNotification: (_) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  return false;
                },
                child: FTileGroup.builder(
                  scrollController: scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  count: state.items.length,
                  tileBuilder: (context, index) => LemmaMergeWordTile(
                    item: state.items[index],
                    fromSearch: state.viaSearch && state.q.trim().isNotEmpty,
                    subtitleBuilder: (ctx, item) {
                      final gloss = item.sense?.trim();
                      final matched = item.matchedTranslation?.trim();
                      String? subtitle;
                      if (gloss != null && gloss.isNotEmpty) {
                        subtitle = gloss;
                      } else if (state.searchIn == 'translation' &&
                          matched != null &&
                          matched.isNotEmpty) {
                        subtitle = matched;
                      } else if (state.searchIn != 'translation' &&
                          item.wordType != 'word') {
                        subtitle = wordSummaryTypeLabel(
                          item,
                          AppLocalizations.of(ctx),
                        );
                      }
                      if (item.isRelatedGroupMatch) {
                        final l10n = AppLocalizations.of(ctx);
                        subtitle = subtitle == null
                            ? l10n.dictRelatedMeanings
                            : l10n.dictRelatedMeaningSubtitle(subtitle);
                      }
                      return subtitle;
                    },
                  ),
                ),
              ),
            ),
          ),
          if (state.isLoadingMore) const _LoadingMoreFooter(),
        ],
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              FTileGroup(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < itemCount; i++) const _SkeletonTile(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget with FTileMixin {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return FTile(
      title: Text(AppLocalizations.of(context).dictSkeletonWord),
      suffix: Icon(
        FLucideIcons.circleDashedCheck,
        size: 18,
        color: context.theme.colors.mutedForeground,
      ),
    );
  }
}

class _LoadingMoreFooter extends StatelessWidget {
  const _LoadingMoreFooter();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FCircularProgress(size: .xs),
            const Gap(8),
            Text(
              AppLocalizations.of(context).dictLoading,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Riwayat pencarian: tampil saat field kosong. Tap = jalankan query itu,
/// ikon x = hapus satu, "Hapus" = bersihkan semua. Data lokal di HP
/// (shared_preferences), tidak dikirim ke server.
class _SearchHistorySection extends StatelessWidget {
  const _SearchHistorySection({
    required this.history,
    required this.onPick,
    required this.onRemove,
    required this.onClear,
  });

  final List<String> history;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).dictSearchHistory,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Text(
                    AppLocalizations.of(context).commonDelete,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Gap(4),
          Expanded(
            child: ListView.builder(
              itemCount: history.length,
              itemBuilder: (context, index) {
                final q = history[index];
                return FTile(
                  prefix: const Icon(FLucideIcons.history, size: 16),
                  title: Text(q),
                  suffix: GestureDetector(
                    onTap: () => onRemove(q),
                    child: const Icon(FLucideIcons.x, size: 16),
                  ),
                  onPress: () => onPick(q),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
