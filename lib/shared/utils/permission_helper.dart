import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../l10n/app_localizations.dart';

/// Izin tambah ke galeri (foto atau video). False jika user menolak.
Future<bool> requestGalleryWriteAccess() async {
  if (await Gal.hasPermission()) return true;
  if (await Gal.requestPermission()) return true;
  final perm = Platform.isIOS ? Permission.photosAddOnly : Permission.photos;
  final status = await perm.request();
  if (status.isGranted || status.isLimited) return true;
  return Gal.hasPermission();
}

void showPermissionDeniedDialog(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: Colors.black54,
    builder: (sheetContext) => Padding(
      padding: MediaQuery.of(sheetContext).viewInsets,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(
                    AppLocalizations.of(context).permissionDeniedTitle,
                  ),
                  subtitle: Text(
                    AppLocalizations.of(context).permissionGalleryDeniedBody,
                  ),
                ),
                FTile(
                  title: const Text(''),
                  suffix: FButton(
                    onPress: () {
                      openAppSettings();
                      Navigator.of(sheetContext).pop();
                    },
                    child: Text(AppLocalizations.of(context).commonSettings),
                  ),
                ),
                FTile(
                  title: const Text(''),
                  suffix: FButton(
                    onPress: () => Navigator.of(sheetContext).pop(),
                    child: Text(AppLocalizations.of(context).commonOk),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Dialog khusus saat izin mikrofon ditolak permanen (buka Pengaturan).
Future<void> showMicrophonePermissionDeniedDialog(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: Colors.black54,
    builder: (sheetContext) => Padding(
      padding: MediaQuery.of(sheetContext).viewInsets,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(
                    AppLocalizations.of(context).permissionMicRequiredTitle,
                  ),
                  subtitle: Text(
                    AppLocalizations.of(context).permissionMicRequiredBody,
                  ),
                ),
                FTile(
                  title: const Text(''),
                  suffix: FButton(
                    onPress: () {
                      openAppSettings();
                      Navigator.of(sheetContext).pop();
                    },
                    child: Text(AppLocalizations.of(context).commonSettings),
                  ),
                ),
                FTile(
                  title: const Text(''),
                  suffix: FButton(
                    onPress: () => Navigator.of(sheetContext).pop(),
                    child: Text(AppLocalizations.of(context).commonOk),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
