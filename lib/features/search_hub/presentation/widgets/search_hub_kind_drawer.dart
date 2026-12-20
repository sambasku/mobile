import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/search_hub_models.dart';

const _kDrawerAnim = Duration(milliseconds: 250);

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
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.searchHubFilterDrawerTitle,
    transitionDuration: _kDrawerAnim,
    pageBuilder: (context, animation, secondaryAnimation) {
      final width = MediaQuery.sizeOf(context).width;
      final panelWidth = width < 360 ? width * 0.88 : 320.0;
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: context.theme.colors.background,
          elevation: 12,
          child: SafeArea(
            child: SizedBox(
              width: panelWidth,
              height: double.infinity,
              child: _SearchHubKindDrawerPanel(
                selected: selected,
                onSelect: onSelect,
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: FHeader.nested(
            title: Text(l10n.searchHubFilterDrawerTitle),
            suffixes: [
              FHeaderAction(
                icon: const Icon(FLucideIcons.x),
                onPress: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Gap(8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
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
          ),
        ),
      ],
    );
  }
}
