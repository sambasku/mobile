import 'dart:async';

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_letter_pad/sambasku_letter_pad.dart';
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
import '../petakate_letter_pad_states.dart';
import '../providers/petakate_session_provider.dart';
import '../widgets/petakate_board.dart';
import '../widgets/petakate_clue_card.dart';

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

    final puzzle = state.puzzle;
    final finished = puzzle?.play.finished ?? false;

    void appendLetter(String ch) {
      if (state.submitting || finished) return;
      final n = puzzle?.letterCount ?? 0;
      if (guessController.text.length >= n) return;
      final up = ch.toUpperCase();
      if (up.length != 1 || !RegExp(r'^[A-Z]$').hasMatch(up)) return;
      guessController.text = '${guessController.text}$up';
      guessController.selection =
          TextSelection.collapsed(offset: guessController.text.length);
    }

    void backspace() {
      if (state.submitting || finished) return;
      final t = guessController.text;
      if (t.isEmpty) return;
      guessController.text = t.substring(0, t.length - 1);
      guessController.selection =
          TextSelection.collapsed(offset: guessController.text.length);
    }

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
      if (result.notInDict) {
        showFToast(
          context: context,
          title: Text(l10n.petakateToastNotInDict),
        );
      }
      guessController.clear();
      HapticFeedback.mediumImpact();
      if (result.playStatus == PetakatePlayStatus.won) {
        HapticFeedback.heavyImpact();
      } else if (result.playStatus == PetakatePlayStatus.lost) {
        HapticFeedback.selectionClick();
      }
    }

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
        suffixes: [
          if (puzzle != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Semantics(
                label: l10n.petakateLivesRemaining(puzzle.play.remaining),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      FLucideIcons.heart,
                      size: 16,
                      color: context.theme.colors.destructive,
                    ),
                    const Gap(4),
                    Text(
                      '${puzzle.play.remaining}',
                      style: context.theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      footer: state.loading || puzzle == null
          ? null
          : finished
              ? _ResultFooter(
                  l10n: l10n,
                  onLearn: () {
                    final lemma = puzzle.play.solution;
                    if (lemma == null || lemma.isEmpty) return;
                    context.push('/words/${Uri.encodeComponent(lemma)}');
                  },
                  onShare: () => _share(context, puzzle),
                  onPractice: mode == PetakateMode.daily
                      ? () => context.push(PetakateRouter.practice.path)
                      : null,
                  onPlayAgain: mode == PetakateMode.practice
                      ? notifier.reload
                      : null,
                )
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                    child: ListenableBuilder(
                      listenable: guessController,
                      builder: (context, _) {
                        final guesses = puzzle.play.guesses;
                        return SambaskuLetterPad(
                          enabled: !state.submitting && !finished,
                          canBackspace: guessController.text.isNotEmpty,
                          keyStates: petakateLetterPadKeyStates(guesses),
                          onLetter: appendLetter,
                          onBackspace: backspace,
                          onSubmit: state.submitting ? null : submit,
                          submitLabel: state.submitting
                              ? l10n.petakateSubmitting
                              : l10n.petakateSubmitCta,
                          backspaceSemanticsLabel:
                              l10n.petakatePadBackspaceSemantics,
                        );
                      },
                    ),
                  ),
                ),
      child: state.loading
          ? const Center(child: FCircularProgress())
          : puzzle == null
              ? _EmptyToday(l10n: l10n, onRetry: notifier.reload)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (mode == PetakateMode.daily && state.streak > 0) ...[
                      Text(
                        l10n.petakateStreakLabel(state.streak),
                        style: context.theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(8),
                    ],
                    if (puzzle.clue.trim().isNotEmpty) ...[
                      PetakateClueCard(
                        label: l10n.petakateClueLabel,
                        sheetTitle: l10n.petakateClueSheetTitle,
                        clue: puzzle.clue,
                        onOpen: () {
                          unawaited(
                            AnalyticsService.instance.log(
                              AnalyticsEvents.petakateClueOpen,
                              params: {
                                'mode': mode == PetakateMode.daily
                                    ? 'daily'
                                    : 'practice',
                              },
                            ),
                          );
                        },
                      ),
                      const Gap(12),
                    ],
                    // Expanded = tinggi bounded → board bisa shrink vertikal.
                    Expanded(
                      child: Align(
                        alignment: Alignment.center,
                        child: PetakateBoard(
                          letterCount: puzzle.letterCount,
                          guesses: puzzle.play.guesses,
                          controller: guessController,
                          semanticsLabel: l10n.petakateGuessHint,
                          finished: finished,
                          shake: state.shakeInput,
                        ),
                      ),
                    ),
                    if (state.shakeInput)
                      KeyedSubtree(
                        key: ValueKey(shakeToken.value),
                        child: const SizedBox.shrink(),
                      ),
                    if (finished) ...[
                      const Gap(16),
                      _ResultSummary(puzzle: puzzle, l10n: l10n),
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

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({required this.puzzle, required this.l10n});

  final PetakatePuzzle puzzle;
  final AppLocalizations l10n;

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
      ],
    );
  }
}

class _ResultFooter extends StatelessWidget {
  const _ResultFooter({
    required this.l10n,
    required this.onLearn,
    required this.onShare,
    this.onPractice,
    this.onPlayAgain,
  });

  final AppLocalizations l10n;
  final VoidCallback onLearn;
  final VoidCallback onShare;
  final VoidCallback? onPractice;
  final Future<void> Function()? onPlayAgain;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Row(
          children: [
            Expanded(
              child: _FooterNavItem(
                icon: FLucideIcons.bookOpen,
                label: l10n.petakateLearnShort,
                onPress: onLearn,
              ),
            ),
            Expanded(
              child: _FooterNavItem(
                icon: FLucideIcons.share2,
                label: l10n.petakateShare,
                onPress: onShare,
              ),
            ),
            if (onPractice != null)
              Expanded(
                child: _FooterNavItem(
                  icon: FLucideIcons.dumbbell,
                  label: l10n.petakatePractice,
                  onPress: onPractice!,
                ),
              ),
            if (onPlayAgain != null)
              Expanded(
                child: _FooterNavItem(
                  icon: FLucideIcons.rotateCcw,
                  label: l10n.petakatePlayAgain,
                  onPress: () => onPlayAgain!(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FooterNavItem extends StatelessWidget {
  const _FooterNavItem({
    required this.icon,
    required this.label,
    required this.onPress,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return FTappable(
      onPress: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: theme.colors.primary),
            const Gap(4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.typography.body.xs.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}