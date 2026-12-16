import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Pilihan user di sheet titik pegman.
enum StreetViewAction { streetView, map, route, proposePlace, proposeUsaha }

/// Sheet aksi untuk titik yang dilepas: lihat (Street View / peta / rute)
/// atau usulkan wisata/usaha dengan koordinat terisi. [far] = titik jauh
/// dari jalan (Street View mungkin tak ada). Null bila ditutup/dibatalkan.
Future<StreetViewAction?> showStreetViewConfirmSheet(
  BuildContext context, {
  required int meters,
  bool far = false,
}) {
  return showModalBottomSheet<StreetViewAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = sheetContext.theme;
      void pick(StreetViewAction a) => Navigator.of(sheetContext).pop(a);
      return Material(
        color: Theme.of(sheetContext).colorScheme.surface,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.exploreStreetViewSheetTitle,
                  style: theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                Text(
                  far
                      ? l10n.exploreStreetViewSheetFarBody(meters)
                      : l10n.exploreStreetViewSheetBody(meters),
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(8),
                FTileGroup(
                  children: [
                    FTile(
                      prefix: const Icon(FLucideIcons.personStanding, size: 18),
                      title: Text(l10n.exploreStreetViewOpen),
                      onPress: () => pick(StreetViewAction.streetView),
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.map, size: 18),
                      title: Text(l10n.exploreStreetViewOpenMap),
                      onPress: () => pick(StreetViewAction.map),
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.navigation, size: 18),
                      title: Text(l10n.exploreStreetViewOpenRoute),
                      onPress: () => pick(StreetViewAction.route),
                    ),
                  ],
                ),
                const Gap(8),
                FTileGroup(
                  label: Text(l10n.exploreStreetViewProposeLabel),
                  children: [
                    FTile(
                      prefix: const Icon(FLucideIcons.mapPinPlus, size: 18),
                      title: Text(l10n.exploreStreetViewProposePlace),
                      onPress: () => pick(StreetViewAction.proposePlace),
                    ),
                    FTile(
                      prefix: const Icon(FLucideIcons.store, size: 18),
                      title: Text(l10n.exploreStreetViewProposeUsaha),
                      onPress: () => pick(StreetViewAction.proposeUsaha),
                    ),
                  ],
                ),
                const Gap(8),
                FButton(
                  variant: .outline,
                  onPress: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.commonCancel),
                ),
                const Gap(6),
                Text(
                  l10n.exploreStreetViewOsmCredit,
                  textAlign: TextAlign.center,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
