import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_letter_pad/sambasku_letter_pad.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart'
    show AnalyticsEvents, AnalyticsService;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../auth/auth_router.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/tujuman_providers.dart';
import '../../domain/tujuman_models.dart';
import '../../domain/tujuman_share.dart';
import '../../tujuman_router.dart';
import '../tujuman_letter_pad_states.dart';
import '../providers/tujuman_session_provider.dart';
import '../widgets/tujuman_board.dart';
import '../widgets/tujuman_clue_card.dart';
import '../widgets/tujuman_share_grid.dart';

class TujumanPage extends HookConsumerWidget {
  const TujumanPage({super.key, required this.mode});

  final TujumanMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = tujumanSessionProvider(mode);
    final state = ref.watch(session);
    final notifier = ref.read(session.notifier);
    final guessController = useTextEditingController();
    final shakeToken = useState(0);
    final sharingFeed = useState(false);

    useEffect(() {
      if (!state.shakeInput) return null;
      shakeToken.value++;
      // clearShake setelah frame - jangan mutate provider di lifecycle sinkron.
      Future(() {
        if (context.mounted) notifier.clearShake();
      });
      return null;
    }, [state.shakeInput]);

    ref.listen(session.select((s) => (s.errorMessage, s.errorCode)), (_, next) {
      final (msg, code) = next;
      if (!context.mounted) return;
      if (msg == null && code == null) return;
      final text = msg ?? l10n.tujumanLoadFailed;
      showAppErrorSheet(context, message: text).whenComplete(() {
        if (context.mounted) notifier.clearError();
      });
    });

    final puzzle = state.puzzle;
    final finished = puzzle?.play.finished ?? false;

    void appendLetter(String ch) {
      if (state.submitting || finished) return;
      final n = puzzle?.letterCount ?? 0;
      if (guessController.text.length >= n) return;
      final up = ch.toUpperCase();
      if (up.length != 1 || !RegExp(r'^[A-Z]$').hasMatch(up)) return;
      guessController.text = '${guessController.text}$up';
      guessController.selection = TextSelection.collapsed(
        offset: guessController.text.length,
      );
    }

    void backspace() {
      if (state.submitting || finished) return;
      final t = guessController.text;
      if (t.isEmpty) return;
      guessController.text = t.substring(0, t.length - 1);
      guessController.selection = TextSelection.collapsed(
        offset: guessController.text.length,
      );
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
        showFToast(context: context, title: Text(l10n.tujumanToastNotInDict));
      }
      guessController.clear();
      if (result.playStatus == TujumanPlayStatus.won) {
        unawaited(AppHaptics.celebrate());
      } else if (result.playStatus == TujumanPlayStatus.lost) {
        AppHaptics.selection();
      } else {
        AppHaptics.medium();
      }
    }

    final title = mode == TujumanMode.daily
        ? l10n.tujumanTitle
        : l10n.tujumanPracticeTitle;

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
                label: l10n.tujumanLivesRemaining(puzzle.play.remaining),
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
              onShareFeed: puzzle.play.status == TujumanPlayStatus.won
                  ? () => _shareFeed(context, ref, puzzle, sharingFeed)
                  : null,
              shareFeedBusy: sharingFeed.value,
              onPractice: mode == TujumanMode.daily
                  ? () => context.push(TujumanRouter.practice.path)
                  : null,
              onPlayAgain: mode == TujumanMode.practice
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
                      keyStates: tujumanLetterPadKeyStates(guesses),
                      onLetter: appendLetter,
                      onBackspace: backspace,
                      onSubmit: state.submitting ? null : submit,
                      submitLabel: state.submitting
                          ? l10n.tujumanSubmitting
                          : l10n.tujumanSubmitCta,
                      backspaceSemanticsLabel:
                          l10n.tujumanPadBackspaceSemantics,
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
                if (mode == TujumanMode.daily && state.streak > 0) ...[
                  Text(
                    l10n.tujumanStreakLabel(state.streak),
                    style: context.theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(8),
                ],
                if (puzzle.clue.trim().isNotEmpty) ...[
                  TujumanClueCard(
                    label: l10n.tujumanClueLabel,
                    sheetTitle: l10n.tujumanClueSheetTitle,
                    clue: puzzle.clue,
                    onOpen: () {
                      unawaited(
                        AnalyticsService.instance.log(
                          AnalyticsEvents.tujumanClueOpen,
                          params: {
                            'mode': mode == TujumanMode.daily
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
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: TujumanBoard(
                        letterCount: puzzle.letterCount,
                        guesses: puzzle.play.guesses,
                        controller: guessController,
                        semanticsLabel: l10n.tujumanGuessHint,
                        finished: finished,
                        shake: state.shakeInput,
                      ),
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

  String? _invalidToast(AppLocalizations l10n, TujumanGuessResult result) {
    if (result.message != null && result.message!.trim().isNotEmpty) {
      return result.message;
    }
    return switch (result.reason) {
      'WRONG_LENGTH' => l10n.tujumanToastWrongLength,
      'ALREADY_GUESSED' => l10n.tujumanToastAlreadyGuessed,
      'VARIANT_OF' when result.hint != null => l10n.tujumanToastVariantOf(
        result.hint!,
      ),
      _ => null,
    };
  }

  Future<void> _share(BuildContext context, TujumanPuzzle puzzle) async {
    final text = buildTujumanShareText(
      mode: puzzle.mode,
      guesses: puzzle.play.guesses,
      date: puzzle.date,
    );
    unawaited(
      AnalyticsService.instance.log(
        AnalyticsEvents.tujumanShare,
        params: {
          'mode': puzzle.mode == TujumanMode.daily ? 'daily' : 'practice',
        },
      ),
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _shareFeed(
    BuildContext context,
    WidgetRef ref,
    TujumanPuzzle puzzle,
    ValueNotifier<bool> sharing,
  ) async {
    if (sharing.value) return;
    final l10n = AppLocalizations.of(context);
    final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
    if (!authed) {
      context.push(AuthRouter.login.path);
      return;
    }
    sharing.value = true;
    File? file;
    try {
      final bytes = await captureTujumanShareGridPng(
        context: context,
        letterCount: puzzle.letterCount,
        guesses: puzzle.play.guesses,
      );
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/tujuman-feed-share.png');
      await file.writeAsBytes(bytes, flush: true);
      await ref
          .read(tujumanApiProvider)
          .shareWin(puzzleId: puzzle.puzzleId, file: file);
      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.tujumanFeedShare,
          params: {
            'mode': puzzle.mode == TujumanMode.daily ? 'daily' : 'practice',
          },
        ),
      );
      if (!context.mounted) return;
      showFToast(context: context, title: Text(l10n.tujumanShareFeedDone));
    } on TujumanApiException catch (e) {
      if (!context.mounted) return;
      await showAppErrorSheet(context, message: e.message);
    } catch (_) {
      if (!context.mounted) return;
      await showAppErrorSheet(context, message: l10n.tujumanShareFeedFailed);
    } finally {
      sharing.value = false;
      final written = file;
      if (written != null) {
        try {
          await written.delete();
        } catch (_) {}
      }
    }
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
              l10n.tujumanEmptyToday,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.md,
            ),
            const Gap(12),
            FButton(onPress: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({required this.puzzle, required this.l10n});

  final TujumanPuzzle puzzle;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final won = puzzle.play.status == TujumanPlayStatus.won;
    final tries = puzzle.play.guesses.length;
    final lemma = puzzle.play.solution;
    return FTileGroup(
      children: [
        FTile(
          title: Text(won ? l10n.tujumanWinTitle : l10n.tujumanLoseTitle),
          subtitle: Text(
            won ? l10n.tujumanWinSubtitle(tries) : l10n.tujumanLoseSubtitle,
          ),
        ),
        if (lemma != null && lemma.isNotEmpty)
          FTile(title: Text(l10n.tujumanSolutionLabel), subtitle: Text(lemma)),
      ],
    );
  }
}

class _ResultFooter extends StatelessWidget {
  const _ResultFooter({
    required this.l10n,
    required this.onLearn,
    required this.onShare,
    this.onShareFeed,
    this.shareFeedBusy = false,
    this.onPractice,
    this.onPlayAgain,
  });

  final AppLocalizations l10n;
  final VoidCallback onLearn;
  final VoidCallback onShare;
  final VoidCallback? onShareFeed;
  final bool shareFeedBusy;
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
                label: l10n.tujumanLearnShort,
                onPress: onLearn,
              ),
            ),
            Expanded(
              child: _FooterNavItem(
                icon: FLucideIcons.share2,
                label: l10n.tujumanShare,
                onPress: onShare,
              ),
            ),
            if (onShareFeed != null)
              Expanded(
                child: _FooterNavItem(
                  icon: FLucideIcons.send,
                  label: shareFeedBusy
                      ? l10n.tujumanShareFeedBusy
                      : l10n.tujumanShareFeed,
                  onPress: shareFeedBusy ? null : onShareFeed,
                ),
              ),
            if (onPractice != null)
              Expanded(
                child: _FooterNavItem(
                  icon: FLucideIcons.dumbbell,
                  label: l10n.tujumanPractice,
                  onPress: onPractice!,
                ),
              ),
            if (onPlayAgain != null)
              Expanded(
                child: _FooterNavItem(
                  icon: FLucideIcons.rotateCcw,
                  label: l10n.tujumanPlayAgain,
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
  final VoidCallback? onPress;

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
