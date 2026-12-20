import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/merangkai_constants.dart';
import '../../domain/merangkai_models.dart';
import '../../merangkai_router.dart';

class MerangkaiModePage extends StatelessWidget {
  const MerangkaiModePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      childPad: false,
      header: FHeader.nested(
        titleAlignment: Alignment.centerLeft,
        title: Text(l10n.merangkaiTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/entertainment'),
          ),
        ],
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          12,
          0,
          12,
          MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            l10n.merangkaiTagline,
            style: context.theme.typography.body.sm.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
          const Gap(12),
          FTileGroup(
            children: [
              FTile(
                title: Text(l10n.merangkaiModeFree),
                subtitle: Text(l10n.merangkaiModeFreeSubtitle),
                onPress: () => unawaited(
                  context.push(MerangkaiRouter.playPath(MerangkaiPlayMode.free)),
                ),
              ),
              FTile(
                title: Text(l10n.merangkaiModeChallenge),
                subtitle: Text(l10n.merangkaiModeChallengeSubtitle),
                onPress: () => unawaited(
                  context.push(
                    MerangkaiRouter.playPath(MerangkaiPlayMode.challenge),
                  ),
                ),
              ),
              if (merangkaiDailyFeaturesEnabled)
                FTile(
                  title: Text(l10n.merangkaiModeChallengeDaily),
                  subtitle: Text(l10n.merangkaiModeChallengeDailySubtitle),
                  onPress: () {
                    unawaited(AnalyticsService.instance.logMerangkaiDailyOpen());
                    unawaited(
                      context.push(
                        MerangkaiRouter.playPath(
                          MerangkaiPlayMode.challengeDaily,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          if (merangkaiDailyFeaturesEnabled) ...[
            const Gap(12),
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.merangkaiDailyLeaderboardTitle),
                  subtitle: Text(l10n.merangkaiDailyLeaderboardHubSubtitle),
                  onPress: () => unawaited(
                    context.push(MerangkaiRouter.dailyLeaderboardPath()),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}