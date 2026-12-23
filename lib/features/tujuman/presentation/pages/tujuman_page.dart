import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:dio/dio.dart';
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
import '../../../../core/haptics/game_sfx.dart';
import '../../../../core/widgets/game_header.dart';
import '../../../../core/widgets/shell_orientation.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/services/analytics_service.dart'
    show AnalyticsEvents, AnalyticsService;
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../auth/auth_router.dart';
import '../../../jinye/data/jinye_providers.dart';
import '../../../jinye/domain/jinye_models.dart';
import '../../../jinye/presentation/providers/jinye_create_quota_provider.dart';
import '../../../jinye/presentation/utils/jinye_quota_message.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/tujuman_providers.dart';
import '../../data/tujuman_streak_prefs.dart';
import '../../domain/tujuman_models.dart';
import '../../domain/tujuman_share.dart';
import '../../../dictionary/dictionary_router.dart';
import '../../tujuman_router.dart';
import '../tujuman_layout.dart';
import '../tujuman_motion.dart';
import '../tujuman_letter_pad_states.dart';
import '../tujuman_error_messages.dart';
import '../providers/tujuman_session_provider.dart';
import '../widgets/tujuman_board.dart';
import '../widgets/tujuman_clue_card.dart';
import '../widgets/tujuman_how_to_sheet.dart';
import '../widgets/tujuman_share_grid.dart';
import '../widgets/tujuman_share_sheet.dart';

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
      unawaited(GameSfx.acquire());
      return GameSfx.release;
    }, const []);

    // Ubin tebakan terakhir masih terbuka: tahan warna tombol dan hasil akhir
    // supaya tidak membocorkan jawaban.
    final revealing = useState(false);

    ref.listen(session.select((s) => (s.errorMessage, s.errorCode)), (_, next) {
      final (msg, code) = next;
      if (!context.mounted) return;
      if (msg == null && code == null) return;
      // Gagal membuka puzzle tampil di halaman beserta tombol coba lagi.
      if (ref.read(session).puzzle == null) return;
      final text = tujumanErrorMessage(l10n, code: code, message: msg);
      showAppErrorSheet(context, message: text).whenComplete(() {
        if (context.mounted) notifier.clearError();
      });
    });

    final puzzle = state.puzzle;
    final finished = puzzle?.play.finished ?? false;
    final showResult = finished && !revealing.value;

    Future<void> openHowTo(String source) {
      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.tujumanHowToOpen,
          params: {
            'mode': mode == TujumanMode.daily ? 'daily' : 'practice',
            'source': source,
          },
        ),
      );
      return showTujumanHowToSheet(context);
    }

    final howToReady =
        puzzle != null && !finished && state.errorMessage == null;
    useEffect(() {
      if (!howToReady) return null;
      var cancelled = false;
      unawaited(() async {
        if (await TujumanHowToPrefs.seen()) return;
        if (cancelled || !context.mounted) return;
        await TujumanHowToPrefs.markSeen();
        if (!context.mounted) return;
        unawaited(openHowTo('auto'));
      }());
      return () => cancelled = true;
    }, [howToReady]);

    void appendLetter(String ch) {
      if (state.submitting || finished) return;
      final n = puzzle?.letterCount ?? 0;
      final up = ch.toUpperCase();
      if (up.length != 1 || !RegExp(r'^[A-Z]$').hasMatch(up)) return;
      final draft = guessController.text;
      if (draft.length >= n) return;
      final next = '$draft$up';
      guessController.value = guessController.value.copyWith(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
        composing: TextRange.empty,
      );
    }

    void backspace() {
      if (state.submitting || finished) return;
      final draft = guessController.text;
      if (draft.isEmpty) return;
      final next = draft.substring(0, draft.length - 1);
      guessController.value = guessController.value.copyWith(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
        composing: TextRange.empty,
      );
    }

    Future<void> submit() async {
      final raw = guessController.text;
      if (state.submitting || revealing.value || finished) return;
      final result = await notifier.submitGuess(raw);
      if (!context.mounted) return;
      if (result == null) return;
      if (!result.isOk) {
        final msg = _invalidToast(l10n, result);
        if (msg != null) {
          showFToast(context: context, title: Text(msg));
        }
        shakeToken.value++;
        AppHaptics.medium();
        unawaited(GameSfx.miss());
        return;
      }
      guessController.clear();
      final letterCount = puzzle?.letterCount ?? 0;
      if (letterCount > 0 && !MediaQuery.disableAnimationsOf(context)) {
        revealing.value = true;
        for (var i = 0; i < letterCount; i++) {
          await Future<void>.delayed(
            i == 0 ? kTujumanFlipDuration ~/ 2 : kTujumanFlipStagger,
          );
          if (!context.mounted) return;
          AppHaptics.selection();
          unawaited(GameSfx.step(i + 1));
        }
        await Future<void>.delayed(kTujumanFlipDuration ~/ 2);
        if (!context.mounted) return;
        if (result.playStatus != TujumanPlayStatus.won) {
          revealing.value = false;
        }
      }
      if (result.notInDict) {
        showFToast(context: context, title: Text(l10n.tujumanToastNotInDict));
      }
      if (result.playStatus == TujumanPlayStatus.won) {
        unawaited(GameSfx.win());
        unawaited(AppHaptics.celebrate());
        if (revealing.value) {
          await Future<void>.delayed(tujumanBounceDuration(letterCount));
          if (!context.mounted) return;
          revealing.value = false;
        }
      } else if (result.playStatus == TujumanPlayStatus.lost) {
        unawaited(GameSfx.lose());
        AppHaptics.medium();
      } else {
        AppHaptics.medium();
      }
    }

    final title = mode == TujumanMode.daily
        ? l10n.tujumanTitle
        : l10n.tujumanPracticeTitle;

    void openPracticeDictionary() {
      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.tujumanPracticeDictOpen,
          params: {'mode': 'practice'},
        ),
      );
      context.push(
        wordListPath(
          focus: true,
          searchIn: 'translation',
        ),
      );
    }

    Widget wrapFooterBottomGap(Widget child) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: kTujumanPadBottomGap),
        ],
      );
    }

    final letterPadFooter = puzzle == null
        ? null
        : SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 4, 2, 0),
              child: wrapFooterBottomGap(
                SambaskuLetterPad(
                  enabled: !state.submitting && !finished,
                  draftController: guessController,
                  keyStates: tujumanLetterPadKeyStates(
                    revealing.value
                        ? puzzle.play.guesses
                              .take(math.max(0, puzzle.play.guesses.length - 1))
                              .toList()
                        : puzzle.play.guesses,
                  ),
                  onLetter: appendLetter,
                  onBackspace: backspace,
                  onSubmit: state.submitting ? null : submit,
                  submitLabel: state.submitting
                      ? l10n.tujumanSubmitting
                      : l10n.tujumanSubmitCta,
                  backspaceSemanticsLabel: l10n.tujumanPadBackspaceSemantics,
                ),
              ),
            ),
          );

    final footerWidget = state.loading || puzzle == null
        ? null
        : showResult
        ? wrapFooterBottomGap(
            _ResultFooter(
              l10n: l10n,
              onLearn: () {
                final lemma = puzzle.play.solution;
                if (lemma == null || lemma.isEmpty) return;
                context.push('/words/${Uri.encodeComponent(lemma)}');
              },
              onShare: () => _openShareSheet(context, ref, puzzle, sharingFeed),
              shareBusy: sharingFeed.value,
              onPractice: mode == TujumanMode.daily
                  ? () => context.push(TujumanRouter.practice.path)
                  : null,
              onPlayAgain: mode == TujumanMode.practice ? notifier.reload : null,
            ),
          )
        : letterPadFooter;
    // Landscape: layar dibagi dua - kiri streak + grid, kanan petunjuk +
    // letter pad (atau aksi hasil), supaya grid tidak tertekan tinggi layar.
    final split = isLandscapeOf(context) && footerWidget != null;
    final clueCard = puzzle == null || puzzle.clue.trim().isEmpty
        ? null
        : TujumanClueCard(
            clueKind: puzzle.clueKind,
            clue: puzzle.clue,
            moreClues: puzzle.moreClues,
            onOpen: () {
              unawaited(
                AnalyticsService.instance.log(
                  AnalyticsEvents.tujumanClueOpen,
                  params: {
                    'mode': mode == TujumanMode.daily ? 'daily' : 'practice',
                    'clue_kind': puzzle.clueKind,
                    'more_count': puzzle.moreClues.length,
                  },
                ),
              );
            },
          );
    final content = state.loading
        ? const Center(child: FCircularProgress())
        : puzzle == null
        ? _EmptyPuzzle(
            message: state.errorCode != null || state.errorMessage != null
                ? tujumanErrorMessage(
                    l10n,
                    code: state.errorCode,
                    message: state.errorMessage,
                  )
                : mode == TujumanMode.daily
                ? l10n.tujumanEmptyToday
                : l10n.tujumanEmptyPractice,
            onRetry: notifier.reload,
          )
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
              if (clueCard != null && !split) ...[clueCard, const Gap(12)],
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
                      shakeToken: shakeToken.value,
                    ),
                  ),
                ),
              ),
              if (showResult) ...[
                const Gap(16),
                _ResultSummary(puzzle: puzzle, l10n: l10n),
                const Gap(12),
              ],
            ],
          );
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: GameHeaderTitle(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/entertainment'),
          ),
        ],
        suffixes: [
          if (puzzle != null) const GameSoundAction(game: 'tujuman'),
          if (puzzle != null && !finished) ...[
            if (mode == TujumanMode.practice)
              Semantics(
                label: l10n.tujumanPracticeSearchDictionarySemantics,
                button: true,
                child: FHeaderAction(
                  icon: Icon(
                    FLucideIcons.search,
                    color: context.theme.colors.foreground,
                  ),
                  onPress: openPracticeDictionary,
                ),
              ),
            FHeaderAction(
              icon: Icon(
                FLucideIcons.circleHelp,
                color: context.theme.colors.foreground,
              ),
              onPress: () => unawaited(openHowTo('header')),
            ),
          ],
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
      footer: split ? null : footerWidget,
      child: split
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: content),
                const Gap(12),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (clueCard != null) ...[clueCard, const Gap(12)],
                          footerWidget,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : content,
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

  Future<void> _share(
    BuildContext context,
    TujumanPuzzle puzzle, {
    String caption = '',
  }) async {
    final hasCaption = caption.isNotEmpty;
    final text = buildTujumanShareText(
      mode: puzzle.mode,
      guesses: puzzle.play.guesses,
      date: puzzle.date,
      caption: caption,
    );
    unawaited(
      AnalyticsService.instance.log(
        AnalyticsEvents.tujumanShare,
        params: {
          'mode': puzzle.mode == TujumanMode.daily ? 'daily' : 'practice',
          'has_caption': hasCaption ? 1 : 0,
        },
      ),
    );
    await SharePlus.instance.share(ShareParams(text: text));
  }

  /// #488: menang -> sheet pilihan (Linimasa / Jinye / sistem); kalah -> share teks.
  Future<void> _openShareSheet(
    BuildContext context,
    WidgetRef ref,
    TujumanPuzzle puzzle,
    ValueNotifier<bool> sharing,
  ) async {
    if (sharing.value) return;
    if (puzzle.play.status != TujumanPlayStatus.won) {
      await _share(context, puzzle);
      return;
    }
    unawaited(
      AnalyticsService.instance.log(AnalyticsEvents.tujumanShareSheetOpen),
    );
    final target = await showTujumanShareSheet(context);
    if (target == null || !context.mounted) return;

    final l10n = AppLocalizations.of(context);
    final tries = puzzle.play.guesses.length;
    final daily = puzzle.mode == TujumanMode.daily;
    final template = daily
        ? l10n.tujumanShareJinyeCaptionDaily(tries)
        : l10n.tujumanShareJinyeCaptionPractice(tries);
    final captionMax = target == TujumanShareTarget.jinye
        ? (kJinyeBodyMax - template.length - 2).clamp(0, kJinyeBodyMax)
        : kTujumanShareCaptionMax;

    final caption = await showTujumanShareConfirmSheet(
      context,
      target: target,
      templatePreview: template,
      captionMax: captionMax,
    );
    if (caption == null || !context.mounted) return;

    final hasCaption = caption.isNotEmpty;
    _logConfirm(target, hasCaption: hasCaption);

    if (target == TujumanShareTarget.system) {
      await _share(context, puzzle, caption: caption);
      return;
    }
    await _shareWin(
      context,
      ref,
      puzzle,
      sharing,
      target,
      caption: caption,
    );
  }

  Future<JinyeCreateQuotaStatus?> _jinyeQuotaOrNull(WidgetRef ref) async {
    try {
      return await ref.read(jinyeRepositoryProvider).getCreateQuotaStatus();
    } catch (_) {
      return null;
    }
  }

  void _logConfirm(TujumanShareTarget target, {required bool hasCaption}) =>
      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.tujumanShareConfirm,
          params: {
            'target': target.name,
            'has_caption': hasCaption ? 1 : 0,
          },
        ),
      );

  Future<void> _shareWin(
    BuildContext context,
    WidgetRef ref,
    TujumanPuzzle puzzle,
    ValueNotifier<bool> sharing,
    TujumanShareTarget target, {
    String caption = '',
  }) async {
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
      // Cek kuota Jinye sebelum upload: foto yang terlanjur naik lalu ditolak
      // (429) jadi file yatim di repo images. Gagal cek = lanjut, server tetap jaga.
      if (target == TujumanShareTarget.jinye) {
        final quota = await _jinyeQuotaOrNull(ref);
        if (quota != null && !quota.isReady) {
          if (!context.mounted) return;
          final at = quota.availableAtDate?.toLocal();
          await showAppErrorSheet(
            context,
            message: at == null
                ? l10n.jinyeCreateRateLimited
                : l10n.jinyeCreateRateLimitedUntil(formatClockLocal(at)),
          );
          return;
        }
      }
      if (!context.mounted) return;
      final authUser = ref.read(authStatusProvider).value;
      final tries = puzzle.play.guesses.length;
      final daily = puzzle.mode == TujumanMode.daily;
      final shareCopy = daily
          ? l10n.tujumanShareJinyeCaptionDaily(tries)
          : l10n.tujumanShareJinyeCaptionPractice(tries);
      final displayName = () {
        final dn = authUser?.displayName?.trim();
        if (dn != null && dn.isNotEmpty) return dn;
        final un = authUser?.username?.trim();
        if (un != null && un.isNotEmpty) return un;
        return '-';
      }();
      final bytes = await captureTujumanShareGridPng(
        context: context,
        letterCount: puzzle.letterCount,
        guesses: puzzle.play.guesses,
        displayName: displayName,
        copy: shareCopy,
        avatarUrl: authUser?.avatarUrl,
      );
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/tujuman-feed-share.png');
      await file.writeAsBytes(bytes, flush: true);
      final hasCaption = caption.isNotEmpty;
      if (target == TujumanShareTarget.jinye) {
        final repo = ref.read(jinyeRepositoryProvider);
        final image = await repo.uploadImage(file);
        await repo.create(
          body: composeTujumanJinyeBody(
            template: shareCopy,
            caption: caption.isEmpty ? null : caption,
          ),
          images: [image],
        );
        ref
            .read(jinyeCreateQuotaProvider.notifier)
            .applyAfterSuccessfulCreate();
      } else {
        await ref.read(tujumanApiProvider).shareWin(
              puzzleId: puzzle.puzzleId,
              file: file,
              caption: caption.isEmpty ? null : caption,
            );
      }
      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.tujumanFeedShare,
          params: {
            'mode': daily ? 'daily' : 'practice',
            'target': target.name,
            'has_caption': hasCaption ? 1 : 0,
          },
        ),
      );
      if (!context.mounted) return;
      showFToast(
        context: context,
        title: Text(
          target == TujumanShareTarget.jinye
              ? l10n.tujumanShareJinyeDone
              : l10n.tujumanShareFeedDone,
        ),
      );
    } on TujumanApiException catch (e) {
      if (!context.mounted) return;
      await showAppErrorSheet(
        context,
        message: tujumanErrorMessage(l10n, code: e.code, message: e.message),
      );
    } on JinyeImageUploadUnavailable {
      if (!context.mounted) return;
      await showAppErrorSheet(context, message: l10n.jinyeStorageUnavailable);
    } on DioException catch (e) {
      if (!context.mounted) return;
      final code = e.response?.data is Map
          ? (e.response!.data as Map)['error_code']
          : null;
      await showAppErrorSheet(
        context,
        message: code == 'RATE_LIMITED'
            ? jinyeQuotaRateLimitedMessage(e, l10n)
            : l10n.tujumanShareJinyeFailed,
      );
    } catch (_) {
      if (!context.mounted) return;
      await showAppErrorSheet(
        context,
        message: target == TujumanShareTarget.jinye
            ? l10n.tujumanShareJinyeFailed
            : l10n.tujumanShareFeedFailed,
      );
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

class _EmptyPuzzle extends StatelessWidget {
  const _EmptyPuzzle({required this.message, required this.onRetry});

  final String message;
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
              message,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.md,
            ),
            const Gap(12),
            FButton(
              onPress: onRetry,
              child: Text(AppLocalizations.of(context).commonRetry),
            ),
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
    final daily = puzzle.mode == TujumanMode.daily;
    final winTitle = daily
        ? l10n.tujumanWinTitle
        : l10n.tujumanWinTitlePractice;
    final loseSubtitle = daily
        ? l10n.tujumanLoseSubtitle
        : l10n.tujumanLoseSubtitlePractice;
    return FTileGroup(
      children: [
        FTile(
          title: Text(won ? winTitle : l10n.tujumanLoseTitle),
          subtitle: Text(
            won ? l10n.tujumanWinSubtitle(tries) : loseSubtitle,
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
    this.shareBusy = false,
    this.onPractice,
    this.onPlayAgain,
  });

  final AppLocalizations l10n;
  final VoidCallback onLearn;
  final VoidCallback onShare;
  final bool shareBusy;
  final VoidCallback? onPractice;
  final Future<void> Function()? onPlayAgain;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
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
                label: shareBusy
                    ? l10n.tujumanShareFeedBusy
                    : l10n.tujumanShare,
                onPress: shareBusy ? null : onShare,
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
