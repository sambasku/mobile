import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics/app_haptics.dart';
import '../../l10n/app_localizations.dart';

/// Konfirmasi berhenti mengikuti. true = user menekan aksi.
Future<bool> showUnfollowConfirmSheet(
  BuildContext context, {
  required String displayName,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      return SafeArea(
        top: false,
        child: Padding(
          padding: MediaQuery.viewInsetsOf(sheetContext),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.profileUnfollowConfirmTitle),
                  subtitle: Text(l10n.profileUnfollowConfirmBody(displayName)),
                ),
                FTile(
                  title: Text(l10n.profileUnfollowConfirmAction),
                  onPress: () {
                    AppHaptics.selection();
                    Navigator.of(sheetContext).pop(true);
                  },
                ),
                FTile(
                  title: Text(l10n.commonCancel),
                  onPress: () => Navigator.of(sheetContext).pop(false),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return ok ?? false;
}
