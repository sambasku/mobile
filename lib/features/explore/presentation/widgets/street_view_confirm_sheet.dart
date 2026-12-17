import 'package:flutter_svg/flutter_svg.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/scroll_hint.dart';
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
                Text(
                  l10n.exploreStreetViewMapsLabel,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                _ChipRow(
                  items: [
                    _Chip(
                      icon: FLucideIcons.personStanding,
                      label: l10n.exploreStreetViewOpen,
                      onPress: () => pick(StreetViewAction.streetView),
                    ),
                    _Chip(
                      icon: FLucideIcons.map,
                      label: l10n.exploreStreetViewOpenMap,
                      onPress: () => pick(StreetViewAction.map),
                    ),
                    _Chip(
                      icon: FLucideIcons.navigation,
                      label: l10n.exploreStreetViewOpenRoute,
                      onPress: () => pick(StreetViewAction.route),
                    ),
                  ],
                ),
                const Gap(8),
                Text(
                  l10n.exploreStreetViewProposeLabel,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                _ChipRow(
                  items: [
                    _Chip(
                      icon: FLucideIcons.mapPin,
                      iconAsset: 'assets/images/explore_icons/wisata.svg',
                      label: l10n.exploreStreetViewProposePlace,
                      onPress: () => pick(StreetViewAction.proposePlace),
                    ),
                    _Chip(
                      icon: FLucideIcons.store,
                      iconAsset: 'assets/images/explore_icons/usaha.svg',
                      label: l10n.exploreStreetViewProposeUsaha,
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

class _Chip {
  const _Chip({
    required this.icon,
    required this.label,
    required this.onPress,
    this.iconAsset,
  });

  final IconData icon;
  final String? iconAsset;
  final String label;
  final VoidCallback onPress;
}

/// Satu baris tombol ikon. Geser horizontal bila tidak muat.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.items});

  final List<_Chip> items;

  @override
  Widget build(BuildContext context) {
    final line = MediaQuery.textScalerOf(context).scale(10) * 1.1;
    final height = _ChipButton.iconBox + 6 + line * 2 + 4;
    return SizedBox(
      height: height,
      child: ScrollHint(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, _) => const Gap(8),
          itemBuilder: (context, i) => _ChipButton(item: items[i]),
        ),
      ),
    );
  }
}

Widget _fallbackIcon(IconData icon, Color color) {
  return Center(
    child: Icon(icon, size: 18, color: color),
  );
}

class _ChipButton extends StatelessWidget {
  const _ChipButton({required this.item});

  final _Chip item;

  /// Sama chip Home: kolom selebar kotak ikon, jarak antar kotak = separator 8.
  static const double width = 48;
  static const double iconBox = 48;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      label: item.label,
      child: FTappable(
        onPress: item.onPress,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.secondary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.colors.border),
                ),
                child: SizedBox(
                  width: iconBox,
                  height: iconBox,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: item.iconAsset != null
                          ? SvgPicture.asset(
                              item.iconAsset!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => _fallbackIcon(
                                item.icon,
                                theme.colors.foreground,
                              ),
                            )
                          : _fallbackIcon(
                              item.icon,
                              theme.colors.foreground,
                            ),
                    ),
                  ),
                ),
              ),
              const Gap(6),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: theme.colors.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
