import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/bejelujor_data_health.dart';

Future<void> showBejelujorDataHealthSheet({
  required BuildContext context,
  required BejelujorDataHealthReport report,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      final bottomPad = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bejelujorDataHealthTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(4),
              Text(
                l10n.bejelujorDataHealthTotal(report.total),
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FTileGroup(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final dim in report.dims)
                    FTile(
                      title: Text(_dimTitle(l10n, dim.id)),
                      subtitle: Text(_dimHint(l10n, dim.id)),
                      suffix: Text(
                        '${dim.score}',
                        style: theme.typography.body.md.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.pop(sheetContext),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        ),
      );
    },
  );
}

String _dimTitle(AppLocalizations l10n, BejelujorDataHealthDim id) =>
    switch (id) {
      BejelujorDataHealthDim.name => l10n.bejelujorDataHealthDimName,
      BejelujorDataHealthDim.dates => l10n.bejelujorDataHealthDimDates,
      BejelujorDataHealthDim.age => l10n.bejelujorDataHealthDimAge,
      BejelujorDataHealthDim.connectivity =>
        l10n.bejelujorDataHealthDimConnectivity,
      BejelujorDataHealthDim.privacy => l10n.bejelujorDataHealthDimPrivacy,
    };

String _dimHint(AppLocalizations l10n, BejelujorDataHealthDim id) =>
    switch (id) {
      BejelujorDataHealthDim.name => l10n.bejelujorDataHealthDimNameHint,
      BejelujorDataHealthDim.dates => l10n.bejelujorDataHealthDimDatesHint,
      BejelujorDataHealthDim.age => l10n.bejelujorDataHealthDimAgeHint,
      BejelujorDataHealthDim.connectivity =>
        l10n.bejelujorDataHealthDimConnectivityHint,
      BejelujorDataHealthDim.privacy => l10n.bejelujorDataHealthDimPrivacyHint,
    };
