import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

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

/// Drawer kanan full-height: pilih jenis hasil pencarian hub.
/// Pola sama `showDictFilterDrawer` (pencarian kosakata).
Future<void> showSearchHubKindDrawer(
  BuildContext context, {
  required SearchHubChip selected,
  required ValueChanged<SearchHubChip> onSelect,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppSideDrawer<void>(
    context,
    barrierLabel: l10n.searchHubFilterDrawerTitle,
    builder: (_) =>
        _SearchHubKindDrawerPanel(selected: selected, onSelect: onSelect),
  );
}

class _SearchHubKindDrawerPanel extends StatelessWidget {
  const _SearchHubKindDrawerPanel({
    required this.selected,
    required this.onSelect,
  });

  final SearchHubChip selected;
  final ValueChanged<SearchHubChip> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return AppSideDrawerPanel(
      title: l10n.searchHubFilterDrawerTitle,
      content: [
        Text(
          l10n.searchHubFilterKindSection,
          style: theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const Gap(8),
        FTileGroup(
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
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ],
    );
  }
}
