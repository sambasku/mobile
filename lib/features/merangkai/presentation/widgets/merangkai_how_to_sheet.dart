import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

Future<void> showMerangkaiHowToSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _MerangkaiHowToSheet(),
  );
}

class _MerangkaiHowToSheet extends StatelessWidget {
  const _MerangkaiHowToSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final heading = theme.typography.body.md.copyWith(
      fontWeight: FontWeight.w600,
    );
    final steps = [
      l10n.merangkaiHowToStepDrag,
      l10n.merangkaiHowToStepMin,
      l10n.merangkaiHowToStepDict,
      l10n.merangkaiHowToStepChallenge,
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.merangkaiHowToTitle,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(8),
            for (var i = 0; i < steps.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}.', style: heading),
                  const Gap(6),
                  Expanded(
                    child: Text(steps[i], style: theme.typography.body.sm),
                  ),
                ],
              ),
              const Gap(4),
            ],
          ],
        ),
      ),
    );
  }
}