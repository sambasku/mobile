import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../core/constants/env.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/sambas_map_config.dart';
import '../culinary_labels.dart';

/// Bottomsheet pilih basemap peta (Jalan/Satelit). Ganti tap-cycle:
/// user memilih langsung dari daftar, tak perlu menekan berulang.
/// Kembali `MapBasemap` terpilih, atau null bila ditutup tanpa pilih.
Future<MapBasemap?> showBasemapPickerSheet(
  BuildContext context, {
  required MapBasemap selected,
}) {
  return showModalBottomSheet<MapBasemap>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = sheetContext.theme;
      // Satelit butuh API key Esri; tanpa key opsinya disembunyikan.
      final hasEsriKey = (Env.esriMapsApiKey ?? '').isNotEmpty;
      final options = MapBasemap.values.where(
        (b) => b != MapBasemap.satellite || hasEsriKey,
      );
      return Material(
        color: Theme.of(sheetContext).colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.exploreMapStyleTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(12),
                FTileGroup(
                  children: [
                    for (final b in options)
                      FTile(
                        title: Text(mapBasemapLabel(l10n, b)),
                        subtitle: Text(
                          b.attribution.isEmpty
                              ? l10n.exploreMapStyleFree
                              : b.attribution.replaceAll('&copy;', '(c)'),
                        ),
                        prefix: Icon(switch (b) {
                          MapBasemap.street => FLucideIcons.map,
                          MapBasemap.satellite => FLucideIcons.satellite,
                        }, size: 18),
                        suffix: b == selected
                            ? const Icon(FLucideIcons.check, size: 18)
                            : null,
                        onPress: () =>
                            Navigator.of(sheetContext).pop<MapBasemap>(b),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
