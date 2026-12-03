import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Konfirmasi logout saat masih ada perubahan silsilah yang belum terkirim.
/// Mengembalikan true kalau user tetap logout. Perubahan tidak dihapus;
/// data tetap di HP dan terkirim saat akun yang sama login lagi.
Future<bool> confirmBejelujorLogoutPending(
  BuildContext context, {
  required int pending,
}) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      top: false,
      child: Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.bejelujorLogoutPendingTitle),
                  subtitle: Text(l10n.bejelujorLogoutPendingBody(pending)),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    onPress: () => Navigator.pop(sheetContext, true),
                    child: Text(l10n.bejelujorLogoutPendingConfirm),
                  ),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.pop(sheetContext, false),
                    child: Text(l10n.bejelujorCancel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return ok ?? false;
}
