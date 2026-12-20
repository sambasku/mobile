import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/merangkai_models.dart';
import '../../merangkai_router.dart';

class MerangkaiModePage extends StatelessWidget {
  const MerangkaiModePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.merangkaiTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/entertainment'),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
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
            ],
          ),
        ],
      ),
    );
  }
}