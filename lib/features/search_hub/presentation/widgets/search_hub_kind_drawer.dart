import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/search_hub_models.dart';

/// Label chip filter hub (header aktif + drawer).
String searchHubChipLabel(AppLocalizations l10n, SearchHubChip chip) {
  return switch (chip) {
    SearchHubChip.all => l10n.searchHubChipAll,
    SearchHubChip.hashtag => l10n.searchHubChipHashtag,
    SearchHubChip.user => l10n.searchHubChipPeople,
    SearchHubChip.word => l10n.searchHubChipWord,
    SearchHubChip.content => l10n.searchHubChipContent,
    SearchHubChip.explore => l10n.searchHubChipExplore,
  };
}

/// Drawer kanan: pilih jenis hasil pencarian hub.
Future<void> showSearchHubKindDrawer(
  BuildContext context, {
  required SearchHubChip selected,
  required ValueChanged<SearchHubChip> onSelect,
}) {
  final l10n = AppLocalizations.of(context);
  return showFSheet<void>(
    context: context,
    useRootNavigator: true,
    side: FLayout.rtl,
    mainAxisMaxRatio: 0.72,
    useSafeArea: true,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      return ColoredBox(
        color: theme.colors.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.searchHubFilterDrawerTitle,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FButton(
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.pop(sheetContext),
                    child: const Icon(FLucideIcons.x, size: 18),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
                children: [
                  FTileGroup(
                    label: Text(l10n.searchHubFilterKindSection),
                    children: [
                      for (final chip in SearchHubChip.values)
                        FTile(
                          title: Text(searchHubChipLabel(l10n, chip)),
                          suffix: chip == selected
                              ? Icon(
                                  FLucideIcons.check,
                                  size: 18,
                                  color: theme.colors.primary,
                                )
                              : null,
                          onPress: () {
                            onSelect(chip);
                            Navigator.pop(sheetContext);
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
