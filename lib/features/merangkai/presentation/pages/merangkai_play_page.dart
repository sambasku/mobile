import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/widgets/shell_orientation.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../domain/hex_grid.dart';
import '../../domain/merangkai_models.dart';
import '../providers/merangkai_session_provider.dart';
import '../widgets/merangkai_hex_board.dart';
import '../widgets/merangkai_how_to_sheet.dart';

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
      syncedAtZero.value = false;
      if (session?.mode != MerangkaiPlayMode.challenge ||
          session?.endsAt == null) {
        secondsLeft.value = session?.secondsRemaining;
        return null;
      }
      final ends = session!.endsAt!;
      void tick() {
        final left = ends.difference(DateTime.now()).inSeconds;
        secondsLeft.value = left < 0 ? 0 : left;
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

    ref.listen(merangkaiSessionProvider(mode).select((s) => s.errorMessage), (
      _,
      msg,
    ) {
      if (msg == null || !context.mounted) return;
      showAppErrorSheet(context, message: msg).whenComplete(() {});
    });

    Future<void> onPathCompleted(List<HexCoord> path) async {
      if (path.length < 3) {
        showFToast(context: context, title: Text(l10n.merangkaiToastTooShort));
        notifier.setActivePath([]);
        return;
      }
      final result = await notifier.submitPath(path);
      if (!context.mounted || result == null) return;
      if (!result.ok) {
        final toast = switch (result.code) {
          'NOT_IN_DICT' => l10n.merangkaiToastNotInDict,
          'TOO_SHORT' => l10n.merangkaiToastTooShort,
          'ALREADY_FOUND' => l10n.merangkaiToastAlreadyFound,
          'VARIANT_OF' => result.hint != null
              ? l10n.merangkaiToastVariant(result.hint!)
              : l10n.merangkaiToastNotInDict,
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
    }

    final title = mode == MerangkaiPlayMode.challenge
        ? l10n.merangkaiPlayTitleChallenge
        : l10n.merangkaiPlayTitleFree;

    final preview = _previewText(state.activePath, session?.grid ?? []);

    Widget metaPanel() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mode == MerangkaiPlayMode.challenge && secondsLeft.value != null)
            Text(
              '${secondsLeft.value}s',
              style: context.theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          if (session != null) ...[
            const Gap(6),
            Text(
              mode == MerangkaiPlayMode.challenge
                  ? l10n.merangkaiProgressChallenge(
                      session.foundCount,
                      session.target ?? 5,
                    )
                  : l10n.merangkaiProgressFree(session.foundCount),
              style: context.theme.typography.body.sm,
            ),
          ],
          const Gap(8),
          Text(
            preview.isEmpty ? l10n.merangkaiPreviewEmpty : preview,
            style: context.theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(8),
          if (session != null && session.found.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final word in session.found)
                  GestureDetector(
                    onTap: () => unawaited(
                      context.push(
                        '/words/${Uri.encodeComponent(word.lemma)}',
                      ),
                    ),
                    child: FBadge(child: Text(word.lemma)),
                  ),
              ],
            ),
          if (session?.status == 'won') ...[
            const Gap(12),
            Text(
              l10n.merangkaiWinTitle,
              style: context.theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (session?.status == 'lost') ...[
            const Gap(12),
            Text(
              l10n.merangkaiLoseTitle,
              style: context.theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      );
    }

    final grid = session == null
        ? const Center(child: FCircularProgress())
        : MerangkaiHexBoard(
            letters: session.grid,
            selectedPath: state.activePath,
            flashPath: state.flashPath,
            enabled: !state.submitting && !session.isFinished,
            onPathChanged: notifier.setActivePath,
            onPathCompleted: onPathCompleted,
          );

    final split = isLandscapeOf(context);
    final body = state.loading
        ? const Center(child: FCircularProgress())
        : session == null
        ? Center(child: Text(l10n.merangkaiLoadFailed))
        : split
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: grid),
              const Gap(12),
              Expanded(child: SingleChildScrollView(child: metaPanel())),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (mode == MerangkaiPlayMode.challenge &&
                  secondsLeft.value != null)
                Text(
                  '${secondsLeft.value}s',
                  style: context.theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const Gap(6),
              metaPanel(),
              const Gap(8),
              Expanded(child: grid),
            ],
          );

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/entertainment/merangkai'),
          ),
        ],
        suffixes: [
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