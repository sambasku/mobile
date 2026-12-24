import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/haptics/game_sfx.dart';
import '../../../../core/services/analytics_service.dart';
import '../merangkai_error_messages.dart';
import '../../domain/merangkai_constants.dart';
import '../../../../core/widgets/game_header.dart';
import '../../../../core/widgets/shell_orientation.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../domain/hex_grid.dart';
import '../../domain/merangkai_models.dart';
import '../providers/merangkai_session_provider.dart';
import '../widgets/merangkai_hex_board.dart';
import '../../merangkai_router.dart';
import '../widgets/merangkai_how_to_sheet.dart';
import '../widgets/merangkai_result_panel.dart';

class MerangkaiPlayPage extends HookConsumerWidget {
  const MerangkaiPlayPage({super.key, required this.mode});

  final MerangkaiPlayMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(merangkaiSessionProvider(mode));
    final notifier = ref.read(merangkaiSessionProvider(mode).notifier);
    final session = state.session;
    final secondsLeft = useState<int?>(session?.secondsRemaining);
    final syncedAtZero = useRef(false);

    useEffect(() {
      unawaited(GameSfx.acquire());
      return GameSfx.release;
    }, const []);

    useEffect(() {
      syncedAtZero.value = false;
      if (!merangkaiIsTimedChallenge(mode) ||
          session?.endsAt == null ||
          session!.isFinished) {
        secondsLeft.value = session?.secondsRemaining;
        return null;
      }
      final ends = session.endsAt!;
      void tick() {
        final left = ends.difference(DateTime.now()).inSeconds;
        secondsLeft.value = left < 0 ? 0 : left;
        if (left > 0 && left <= 5 && session.status == 'in_progress') {
          AppHaptics.selection();
        }
        if (left <= 0 &&
            !syncedAtZero.value &&
            session.status == 'in_progress') {
          syncedAtZero.value = true;
          unawaited(notifier.syncFromServer());
        }
      }

      tick();
      final timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
      return timer.cancel;
    }, [session?.sessionId, session?.endsAt, session?.status]);

    ref.listen(merangkaiSessionProvider(mode).select((s) => s.apiErrorCode), (
      _,
      code,
    ) {
      if (code == null || !context.mounted) return;
      // Gagal membuka sesi tampil di halaman beserta tombol coba lagi.
      if (ref.read(merangkaiSessionProvider(mode)).session == null) return;
      showAppErrorSheet(
        context,
        message: merangkaiApiErrorMessage(l10n, code),
      ).whenComplete(() {
        if (context.mounted) {
          ref.read(merangkaiSessionProvider(mode).notifier).clearApiError();
        }
      });
    });

    Future<void> onPathCompleted(List<HexCoord> path) async {
      if (path.isEmpty) return;
      if (path.length < merangkaiMinWordLen) {
        unawaited(GameSfx.miss());
        AppHaptics.light();
        showFToast(context: context, title: Text(l10n.merangkaiToastTooShort));
        notifier.flashPathError(path);
        return;
      }
      if (path.length > merangkaiMaxWordLen) {
        unawaited(GameSfx.miss());
        AppHaptics.light();
        showFToast(context: context, title: Text(l10n.merangkaiToastTooLong));
        notifier.flashPathError(path);
        return;
      }
      unawaited(GameSfx.submitRelease());
      AppHaptics.medium();
      final result = await notifier.submitPath(path);
      if (!context.mounted || result == null) return;
      if (!result.ok) {
        final code = result.code ?? '';
        final toast = switch (code) {
          'VARIANT_OF' when result.hint != null =>
            l10n.merangkaiToastVariant(result.hint!),
          'NOT_IN_DICT' ||
          'TOO_SHORT' ||
          'TOO_LONG' ||
          'ALREADY_FOUND' ||
          'BAD_PATH' ||
          'SESSION_GONE' ||
          'SUBMIT_THROTTLED' =>
            merangkaiSubmitCodeMessage(l10n, code),
          _ => null,
        };
        if (toast != null) {
          showFToast(context: context, title: Text(toast));
        }
        return;
      }
      if (result.secondsRemaining != null) {
        secondsLeft.value = result.secondsRemaining;
      }
      final comboBonus = result.comboBonusSeconds ?? 0;
      if (comboBonus > 0) {
        AppHaptics.medium();
        showFToast(
          context: context,
          title: Text(l10n.merangkaiToastCombo(comboBonus)),
        );
      }
    }

    final title = switch (mode) {
      MerangkaiPlayMode.challengeDaily => l10n.merangkaiPlayTitleChallengeDaily,
      MerangkaiPlayMode.challenge => l10n.merangkaiPlayTitleChallenge,
      MerangkaiPlayMode.free => l10n.merangkaiPlayTitleFree,
    };

    final previewPath = state.submitting && state.checkingPath.isNotEmpty
        ? state.checkingPath
        : state.activePath;
    final preview = _previewText(previewPath, session?.grid ?? []);

    Widget metaPanel() {
      final typography = context.theme.typography;
      final muted = context.theme.colors.mutedForeground;
      final finished = session?.isFinished ?? false;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (session != null && finished)
            MerangkaiResultPanel(session: session),
          if (!finished) ...[
            if (merangkaiIsTimedChallenge(mode) && secondsLeft.value != null) ...[
              Text(
                '${secondsLeft.value}s',
                style: typography.body.lg.copyWith(
                  fontWeight: FontWeight.w800,
                  color: secondsLeft.value! <= 10
                      ? context.theme.colors.destructive
                      : null,
                ),
              ),
              const Gap(6),
            ],
            if (session != null)
              _PopIn(
                key: ValueKey(session.foundCount),
                child: Text(
                  merangkaiIsTimedChallenge(mode)
                      ? l10n.merangkaiProgressChallenge(
                          session.foundCount,
                          session.target ?? 5,
                        )
                      : l10n.merangkaiProgressFree(session.foundCount),
                  textAlign: TextAlign.center,
                  style: typography.body.sm,
                ),
              ),
            const Gap(8),
            Text(
              preview.isEmpty ? l10n.merangkaiPreviewEmpty : preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: typography.body.lg.copyWith(
                fontWeight: preview.isEmpty ? FontWeight.w600 : FontWeight.w800,
                letterSpacing: preview.isEmpty ? null : 0.5,
                color: state.submitting ? muted : null,
              ),
            ),
            const Gap(4),
            // Status cek memakai baris petunjuk supaya blok tidak melompat.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (state.submitting) ...[
                  const FCircularProgress(size: .sm),
                  const Gap(8),
                ],
                Flexible(
                  child: Text(
                    state.submitting
                        ? l10n.merangkaiCheckingWord
                        : l10n.merangkaiPreviewHint,
                    textAlign: TextAlign.center,
                    style: typography.body.sm.copyWith(color: muted),
                  ),
                ),
              ],
            ),
          ],
          if (session != null && session.found.isNotEmpty) ...[
            const Gap(12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final word in session.found)
                  _PopIn(
                    key: ValueKey(word.normalized),
                    child: GestureDetector(
                      onTap: () => unawaited(
                        context.push(
                          '/words/${Uri.encodeComponent(word.lemma)}',
                        ),
                      ),
                      child: FBadge(child: Text(word.lemma)),
                    ),
                  ),
              ],
            ),
          ],
        ],
      );
    }

    // Di tengah ruang kosong; tetap bisa digulir saat kata sudah banyak.
    Widget centeredMetaPanel() => LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight,
            minWidth: constraints.maxWidth,
          ),
          child: Center(child: metaPanel()),
        ),
      ),
    );

    final split = isLandscapeOf(context);

    final grid = session == null
        ? const Center(child: FCircularProgress())
        : MerangkaiHexBoard(
            letters: session.grid,
            selectedPath: state.activePath,
            flashPath: state.flashPath,
            pathFlashKind: state.pathFlashKind,
            checkingPath: state.checkingPath,
            checking: state.submitting,
            pinToBottom: !split,
            enabled: !state.submitting && !session.isFinished,
            onPathChanged: notifier.setActivePath,
            onPathCompleted: onPathCompleted,
          );

    final body = state.loading
        ? const Center(child: FCircularProgress())
        : session == null
        ? _LoadFailed(
            message: state.apiErrorCode == null
                ? l10n.merangkaiLoadFailed
                : merangkaiApiErrorMessage(l10n, state.apiErrorCode),
            onRetry: () => unawaited(notifier.retryStart()),
          )
        : split
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: grid),
              const Gap(12),
              Expanded(child: centeredMetaPanel()),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 9,
                child: centeredMetaPanel(),
              ),
              const Gap(8),
              Expanded(
                flex: 13,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom +
                        merangkaiPortraitGridBottomGap,
                  ),
                  child: grid,
                ),
              ),
            ],
          );

    final showResultFooter = merangkaiIsTimedChallenge(mode) &&
        session != null &&
        session.isFinished &&
        !state.loading;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: GameHeaderTitle(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/entertainment/merangkai'),
          ),
        ],
        suffixes: [
          const GameSoundAction(game: 'merangkai'),
          FHeaderAction(
            icon: Icon(
              FLucideIcons.circleHelp,
              color: context.theme.colors.foreground,
            ),
            onPress: () {
              unawaited(AnalyticsService.instance.logMerangkaiHowtoOpen());
              unawaited(showMerangkaiHowToSheet(context));
            },
          ),
        ],
      ),
      footer: showResultFooter
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FButton(
                      onPress: state.loading
                          ? null
                          : () => unawaited(notifier.restartSession()),
                      child: Text(l10n.merangkaiPlayAgainCta),
                    ),
                    const Gap(8),
                    if (merangkaiDailyFeaturesEnabled &&
                        mode == MerangkaiPlayMode.challengeDaily)
                      FButton(
                        variant: FButtonVariant.outline,
                        onPress: () => unawaited(
                          context.push(
                            MerangkaiRouter.dailyLeaderboardPath(
                              date: session.dailyDate,
                            ),
                          ),
                        ),
                        child: Text(l10n.merangkaiDailyLeaderboardTitle),
                      ),
                    if (merangkaiDailyFeaturesEnabled &&
                        mode == MerangkaiPlayMode.challengeDaily)
                      const Gap(8),
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/entertainment/merangkai');
                        }
                      },
                      child: Text(l10n.merangkaiBackToModesCta),
                    ),
                  ],
                ),
              ),
            )
          : null,
      child: body,
    );
  }

  String _previewText(List<HexCoord> path, List<String> grid) {
    if (path.isEmpty) return '';
    final buf = StringBuffer();
    for (final cell in path) {
      final idx = cellIndex(cell.r, cell.c);
      if (idx < grid.length) buf.write(grid[idx]);
    }
    return buf.toString();
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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

/// Membal sekali saat pertama muncul (kata baru, hitungan naik).
class _PopIn extends StatelessWidget {
  const _PopIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.7, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
