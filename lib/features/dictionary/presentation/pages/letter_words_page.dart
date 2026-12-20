import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../dictionary_router.dart';
import '../../domain/entities/word_summary.dart';
import '../models/letter_words_state.dart';
import '../providers/letter_words_providers.dart';
import '../providers/word_list_providers.dart';
import '../providers/lemma_merge_selection_provider.dart';
import '../widgets/lemma_merge_selection_bar.dart';
import '../widgets/lemma_merge_word_tile.dart';
import '../widgets/alphabet_letter_strip.dart';
import '../../../../shared/widgets/simple_list.dart';

/// Direktori kata per huruf - setara web `/huruf/:letter`.
class LetterWordsPage extends HookConsumerWidget {
  const LetterWordsPage({super.key, required this.letter});

  /// Satu huruf a-z (sudah dinormalisasi di router).
  final String letter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(letterWordsProvider(letter));
    final notifier = ref.read(letterWordsProvider(letter).notifier);
    final scroll = useScrollController();
    final theme = context.theme;
    final display = letter.toUpperCase();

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
        letter,
      ],
    );
    // Autoload scroll (ekor < 200px) ditangani SimpleList; fill-check
    // post-frame di atas tetap untuk daftar pendek.

    final mergeSel = ref.watch(lemmaMergeSelectionProvider);

    return PopScope(
      canPop: !mergeSel.active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && mergeSel.active) {
          ref.read(lemmaMergeSelectionProvider.notifier).cancel();
        }
      },
      child: FScaffold(
      childPad: true,
      footer: const LemmaMergeSelectionBar(),
      header: FHeader.nested(
        title: Text(AppLocalizations.of(context).dictLetterTitle(display)),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppLocalizations.of(context).dictLetterSubtitle(display),
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.4,
            ),
          ),
          const Gap(10),
          AlphabetLetterStrip(
            activeLetter: letter,
            onLetterSelected: (l) {
              if (l == letter) return;
              context.pushReplacement(
                Uri(
                  path: DictionaryRouter.list.path,
                  queryParameters: {'letter': l},
                ).toString(),
              );
            },
          ),
          const Gap(8),
          Expanded(child: _buildBody(context, ref, theme, state, scroll)),
        ],
      ),
    ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    FThemeData theme,
    LetterWordsState state,
    ScrollController scroll,
  ) {
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final skeletonPerPage = (viewportHeight ~/ 80) + 2;

    if (state.isLoading && state.items.isEmpty) {
      return _ListSkeleton(itemCount: skeletonPerPage);
    }

    if (state.errorMessage != null && state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                FLucideIcons.circleAlert,
                size: 40,
                color: theme.colors.mutedForeground,
              ),
              const Gap(8),
              Text(
                state.errorMessage!,
                textAlign: TextAlign.center,
                style: theme.typography.body.md.copyWith(
                  color: theme.colors.foreground,
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () =>
                    ref.read(letterWordsProvider(letter).notifier).load(),
                variant: FButtonVariant.outline,
                prefix: const Icon(FLucideIcons.rotateCcw),
                child: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                FLucideIcons.list,
                size: 40,
                color: theme.colors.mutedForeground,
              ),
              const Gap(8),
              Text(
                AppLocalizations.of(
                  context,
                ).dictLetterEmpty(letter.toUpperCase()),
                textAlign: TextAlign.center,
                style: theme.typography.body.md.copyWith(
                  color: theme.colors.foreground,
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () {
                  ref.read(wordListProvider.notifier).clearSearchSession();
                  context.push(DictionaryRouter.list.path);
                },
                variant: FButtonVariant.outline,
                child: Text(AppLocalizations.of(context).dictSeeAllWords),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
      child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(letterWordsProvider(letter).notifier).load(),
              child: SimpleList<WordSummary>(
                items: state.items,
                hasMore: state.hasMore,
                onLoadMore: () =>
                    ref.read(letterWordsProvider(letter).notifier).loadMore(),
                controller: scroll,
                builder: (context, item) => LemmaMergeWordTile(
                  item: item,
                  subtitleBuilder: defaultWordTileSubtitle,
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
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
            itemCount: itemCount,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, _) => const _SkeletonTile(),
          ),
        ),
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return SimpleListRow(
      title: AppLocalizations.of(context).dictSkeletonWord,
      trailing: Icon(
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
