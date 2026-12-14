import 'package:material_ui/material_ui.dart' show showModalBottomSheet;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../l10n/app_localizations.dart';

/// Bottom sheet pilihan visibilitas sebelum mengunggah foto profil (mobile#402).
/// Mengembalikan `'public'`, `'owner_only'`, atau `null` jika dibatalkan.
Future<String?> showAvatarUploadVisibilitySheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetCtx) => const _AvatarUploadVisibilitySheet(),
  );
}

class _AvatarUploadVisibilitySheet extends StatefulWidget {
  const _AvatarUploadVisibilitySheet();

  @override
  State<_AvatarUploadVisibilitySheet> createState() =>
      _AvatarUploadVisibilitySheetState();
}

class _AvatarUploadVisibilitySheetState
    extends State<_AvatarUploadVisibilitySheet> {
  bool _isPublic = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return ColoredBox(
      color: theme.colors.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.profileAvatarVisibilitySheetTitle,
                style: theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(4),
              Text(
                l10n.profileAvatarVisibilitySheetSubtitle,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.profileAvatarVisibilityPublicSwitch),
                    suffix: FSwitch(
                      value: _isPublic,
                      onChange: (value) {
                        AppHaptics.selection();
                        setState(() => _isPublic = value);
                      },
                    ),
                  ),
                ],
              ),
              const Gap(16),
              FButton(
                onPress: () => Navigator.of(
                  context,
                ).pop(_isPublic ? 'public' : 'owner_only'),
                child: Text(l10n.profileAvatarVisibilitySaveCta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet ubah visibilitas per item riwayat foto profil (mobile#402).
/// Mengembalikan target visibilitas baru (`'public'` atau `'owner_only'`),
/// atau `null` jika dibatalkan.
Future<String?> showAvatarItemVisibilitySheet(
  BuildContext context, {
  required bool isOwnerOnly,
}) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetCtx) {
      final l10n = AppLocalizations.of(sheetCtx);
      final theme = sheetCtx.theme;
      final nextVisibility = isOwnerOnly ? 'public' : 'owner_only';
      final actionLabel = isOwnerOnly
          ? l10n.profileAvatarVisibilityShowAction
          : l10n.profileAvatarVisibilityHideAction;
      final actionIcon = isOwnerOnly ? FLucideIcons.eye : FLucideIcons.eyeOff;

      return ColoredBox(
        color: theme.colors.background,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.profileAvatarVisibilityActionTitle,
                  style: theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(12),
                FTileGroup(
                  children: [
                    FTile(
                      prefix: Icon(actionIcon, size: 18),
                      title: Text(actionLabel),
                      onPress: () => Navigator.of(sheetCtx).pop(nextVisibility),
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
