import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Format transfer silsilah (ekspor dan impor).
enum BejelujorTransferFormat { gedcom551, gedcom7, gedjson }

/// Bottom sheet pilih format impor/ekspor.
/// Saat ini hanya [BejelujorTransferFormat.gedcom551] yang aktif; format lain
/// ditampilkan sebagai segera hadir agar alur siap saat format baru masuk.
Future<BejelujorTransferFormat?> showBejelujorTransferFormatSheet({
  required BuildContext context,
  required bool isImport,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<BejelujorTransferFormat>(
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
                isImport
                    ? l10n.bejelujorTransferFormatImportTitle
                    : l10n.bejelujorTransferFormatExportTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(4),
              Text(
                l10n.bejelujorTransferFormatNote,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FTileGroup(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  FTile(
                    title: Text(l10n.bejelujorTransferFormatGedcom551),
                    subtitle: Text(l10n.bejelujorTransferFormatGedcom551Desc),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () => Navigator.pop(
                      sheetContext,
                      BejelujorTransferFormat.gedcom551,
                    ),
                  ),
                  FTile(
                    enabled: false,
                    title: Text(l10n.bejelujorTransferFormatGedcom7),
                    subtitle: Text(l10n.bejelujorTransferFormatSoon),
                  ),
                  FTile(
                    enabled: false,
                    title: Text(l10n.bejelujorTransferFormatGedjson),
                    subtitle: Text(l10n.bejelujorTransferFormatSoon),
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
