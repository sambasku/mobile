import 'dart:async';

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/services/analytics_service.dart' show AnalyticsEvents, AnalyticsService;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../domain/petakate_models.dart';
import '../../domain/petakate_share.dart';
import '../../petakate_router.dart';
import '../providers/petakate_session_provider.dart';
import '../widgets/petakate_tile_row.dart';

class PetakatePage extends HookConsumerWidget {
  const PetakatePage({super.key, required this.mode});

  final PetakateMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = petakateSessionProvider(mode);
    final state = ref.watch(session);
    final notifier = ref.read(session.notifier);
    final guessController = useTextEditingController();
    final shakeToken = useState(0);

    useEffect(() {
      if (!state.shakeInput) return null;
      shakeToken.value++;
      // clearShake setelah frame - jangan mutate provider di lifecycle sinkron.
      Future(() {
        if (context.mounted) notifier.clearShake();
      });
      return null;
    }, [state.shakeInput]);

    ref.listen(
      session.select((s) => (s.errorMessage, s.errorCode)),
      (_, next) {
        final (msg, code) = next;
        if (!context.mounted) return;
        if (msg == null && code == null) return;
        final text = msg ?? l10n.petakateLoadFailed;
        showAppErrorSheet(context, message: text).whenComplete(() {
          if (context.mounted) notifier.clearError();
        });
      },
    );

    Future<void> submit() async {
      final raw = guessController.text;
      if (state.submitting || state.puzzle?.play.finished == true) return;
      final result = await notifier.submitGuess(raw);
      if (!context.mounted) return;
      if (result == null) return;
      if (!result.isOk) {
        final msg = _invalidToast(l10n, result);
        if (msg != null) {
          showFToast(context: context, title: Text(msg));
        }
        if (result.reason == 'WRONG_LENGTH') {
          HapticFeedback.lightImpact();
        }
        return;
      }
      guessController.clear();
      HapticFeedback.mediumImpact();
      if (result.playStatus == PetakatePlayStatus.won) {
        HapticFeedback.heavyImpact();
      } else if (result.playStatus == PetakatePlayStatus.lost) {
        HapticFeedback.selectionClick();
      }
    }

    final puzzle = state.puzzle;
    final finished = puzzle?.play.finished ?? false;
    final title = mode == PetakateMode.daily
        ? l10n.petakateTitle
        : l10n.petakatePracticeTitle;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/entertainment'),
          ),
        ],
      ),
      footer: finished || state.loading || puzzle == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: FButton(
                  onPress: state.submitting ? null : submit,
                  prefix: state.submitting
                      ? const FCircularProgress(size: .sm)
                      : null,
                  child: Text(
                    state.submitting
                        ? l10n.petakateSubmitting
                        : l10n.petakateSubmitCta,
                  ),
                ),
              ),
            ),
      child: state.loading
          ? const Center(child: FCircularProgress())
          : puzzle == null
              ? _EmptyToday(l10n: l10n, onRetry: notifier.reload)
              : ListView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 8,
                  ),
                  children: [
                    Text(
                      l10n.petakateTagline,
                      style: context.theme.typography.body.sm.copyWith(
                        color: context.theme.colors.mutedForeground,
                      ),
                    ),
                    if (mode == PetakateMode.daily && state.streak > 0) ...[
                      const Gap(8),
                      Text(
                        l10n.petakateStreakLabel(state.streak),
                        style: context.theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const Gap(12),
                    FTileGroup(
                      children: [
                        FTile(
                          title: Text(l10n.petakateClueLabel),
                          subtitle: Text(puzzle.clue),
                        ),
                      ],
                    ),
                    const Gap(12),
                    PetakateLivesRow(
                      remaining: puzzle.play.remaining,
                      total: 6,
                    ),
                    const Gap(8),
                    Text(
                      l10n.petakateLivesRemaining(puzzle.play.remaining),
                      textAlign: TextAlign.center,
                      style: context.theme.typography.body.sm,
                    ),
                    const Gap(16),
                    PetakateTileRow(
                      empty: true,
                      guess: null,
                      tiles: const [],
                      letterCount: puzzle.letterCount,
                    ),
                    const Gap(12),
                    for (final g in puzzle.play.guesses) ...[
                      PetakateTileRow(
                        guess: g.guess,
                        tiles: g.tiles,
                        letterCount: puzzle.letterCount,
                      ),
                      const Gap(6),
                    ],
                    if (!finished) ...[
                      const Gap(12),
                      FTextField(
                        control: FTextFieldControl.managed(
                          controller: guessController,
                        ),
                        hint: l10n.petakateGuessHint,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(puzzle.letterCount),
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[A-Za-z\u00C0-\u024F\u02BC\u0027\s-]'),
                          ),
                        ],
                        onSubmit: (_) => submit(),
                      ),
                      if (state.shakeInput)
                        KeyedSubtree(
                          key: ValueKey(shakeToken.value),
                          child: const SizedBox.shrink(),
                        ),
                    ],
                    if (finished) ...[
                      const Gap(16),
                      _ResultCard(
                        puzzle: puzzle,
                        l10n: l10n,
                        onShare: () => _share(context, puzzle),
                        onLearn: () {
                          final lemma = puzzle.play.solution;
                          if (lemma == null || lemma.isEmpty) return;
                          context.push(
                            '/words/${Uri.encodeComponent(lemma)}',
                          );
                        },
                        onPractice: mode == PetakateMode.daily
                            ? () => context.push(PetakateRouter.practice.path)
                            : null,
                        onPlayAgain: mode == PetakateMode.practice
                            ? notifier.reload
                            : null,
                      ),
                    ],
                  ],
                ),
    );
  }

  String? _invalidToast(AppLocalizations l10n, PetakateGuessResult result) {
    if (result.message != null && result.message!.trim().isNotEmpty) {
      return result.message;
    }
    return switch (result.reason) {
      'NOT_IN_DICT' => l10n.petakateToastNotInDict,
      'WRONG_LENGTH' => l10n.petakateToastWrongLength,
      'ALREADY_GUESSED' => l10n.petakateToastAlreadyGuessed,
      'VARIANT_OF' when result.hint != null =>
        l10n.petakateToastVariantOf(result.hint!),
      _ => null,
    };
  }

  Future<void> _share(BuildContext context, PetakatePuzzle puzzle) async {
    final text = buildPetakateShareText(
      mode: puzzle.mode,
      guesses: puzzle.play.guesses,
      date: puzzle.date,
    );
    unawaited(
      AnalyticsService.instance.log(
        AnalyticsEvents.petakateShare,
        params: {
          'mode': puzzle.mode == PetakateMode.daily ? 'daily' : 'practice',
        },
      ),
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }
}

class _EmptyToday extends StatelessWidget {
  const _EmptyToday({required this.l10n, required this.onRetry});

  final AppLocalizations l10n;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.petakateEmptyToday,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.md,
            ),
            const Gap(12),
            FButton(
              onPress: onRetry,
              child: Text(l10n.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.puzzle,
    required this.l10n,
    required this.onShare,
    required this.onLearn,
    this.onPractice,
    this.onPlayAgain,
  });

  final PetakatePuzzle puzzle;
  final AppLocalizations l10n;
  final VoidCallback onShare;
  final VoidCallback onLearn;
  final VoidCallback? onPractice;
  final Future<void> Function()? onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final won = puzzle.play.status == PetakatePlayStatus.won;
    final tries = puzzle.play.guesses.length;
    final lemma = puzzle.play.solution;
    return FTileGroup(
      children: [
        FTile(
          title: Text(won ? l10n.petakateWinTitle : l10n.petakateLoseTitle),
          subtitle: Text(
            won
                ? l10n.petakateWinSubtitle(tries)
                : l10n.petakateLoseSubtitle,
          ),
        ),
        if (lemma != null && lemma.isNotEmpty)
          FTile(
            title: Text(l10n.petakateSolutionLabel),
            subtitle: Text(lemma),
          ),
        FTile(
          title: Text(l10n.petakateLearnWord),
          suffix: FButton(
            onPress: onLearn,
            child: Text(l10n.petakateLearnWord),
          ),
        ),
        FTile(
          title: Text(l10n.petakateShare),
          suffix: FButton(
            variant: FButtonVariant.outline,
            onPress: onShare,
            child: Text(l10n.petakateShare),
          ),
        ),
        if (onPractice != null)
          FTile(
            title: Text(l10n.petakatePractice),
            suffix: FButton(
              variant: FButtonVariant.outline,
              onPress: onPractice,
              child: Text(l10n.petakatePractice),
            ),
          ),
        if (onPlayAgain != null)
          FTile(
            title: Text(l10n.petakatePlayAgain),
            suffix: FButton(
              variant: FButtonVariant.outline,
              onPress: () => onPlayAgain!(),
              child: Text(l10n.petakatePlayAgain),
            ),
          ),
      ],
    );
  }
}