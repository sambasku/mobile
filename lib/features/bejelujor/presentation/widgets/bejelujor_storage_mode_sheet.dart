import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_storage_mode.dart';

/// Bottom sheet pilih tempat simpan saat membuat silsilah.
/// Online hanya untuk akun yang login (server butuh pemilik).
Future<BejelujorStorageMode?> showBejelujorStorageModeSheet(
  BuildContext context, {
  required bool loggedIn,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<BejelujorStorageMode>(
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
                l10n.bejelujorStorageModeTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(12),
              FTileGroup(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  FTile(
                    prefix: const Icon(FLucideIcons.smartphone),
                    title: Text(l10n.bejelujorStorageModeLocal),
                    subtitle: Text(l10n.bejelujorStorageModeLocalDesc),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () =>
                        Navigator.pop(sheetContext, BejelujorStorageMode.local),
                  ),
                  FTile(
                    enabled: loggedIn,
                    prefix: const Icon(FLucideIcons.cloud),
                    title: Text(l10n.bejelujorStorageModeOnline),
                    subtitle: Text(
                      loggedIn
                          ? l10n.bejelujorStorageModeOnlineDesc
                          : l10n.bejelujorStorageModeLoginRequired,
                    ),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: loggedIn
                        ? () => Navigator.pop(
                            sheetContext,
                            BejelujorStorageMode.online,
                          )
                        : null,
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
