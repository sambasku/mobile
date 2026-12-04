import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/floating_overlay_icon_button.dart';

/// Bar transparan + tombol melayang (bukan [FHeader]) supaya kanvas/list full-bleed.
class BejelujorTreeOverlayBar extends StatelessWidget {
  const BejelujorTreeOverlayBar({
    super.key,
    required this.title,
    required this.showTitle,
    this.focalPersonLabel,
    this.onPressFocal,
    required this.onBack,
    required this.onDelete,
    required this.onShare,
    this.onImport,
    this.onGoOnline,
    this.onGoOffline,
    this.onFork,
    this.onGallery,
    this.onMembers,
    this.onPressTitle,
  });

  final String title;
  final bool showTitle;
  final String? focalPersonLabel;
  final VoidCallback? onPressFocal;
  final VoidCallback onBack;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final VoidCallback? onImport;

  /// Null untuk silsilah yang sudah online atau tamu.
  final VoidCallback? onGoOnline;

  /// Null kecuali owner + Mode Cloud.
  final VoidCallback? onGoOffline;

  /// Gandakan silsilah (anggota aktif / pemilik lokal).
  final VoidCallback? onFork;

  /// Buka galeri foto tree. Null saat loading/error tanpa tree.
  final VoidCallback? onGallery;

  /// Anggota + undangan. Null kalau silsilah lokal.
  final VoidCallback? onMembers;

  /// Tap judul untuk ganti nama. Null = judul tidak bisa ditekan.
  final VoidCallback? onPressTitle;

  static const barBodyHeight = 44.0;

  static double totalHeight(BuildContext context) {
    return MediaQuery.paddingOf(context).top + barBodyHeight;
  }

  Widget _titleText(BuildContext context, FThemeData theme) {
    final text = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w600),
    );
    final onPress = onPressTitle;
    if (onPress == null) return text;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: title,
      hint: l10n.bejelujorRenameTreeTitle,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPress,
          borderRadius: BorderRadius.circular(10),
          child: text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final top = MediaQuery.paddingOf(context).top;
    final btnStyle = floatingOverlayIconButtonStyle(context, fill: 0.3);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, top + 4, 12, 4),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.commonBack,
              onPressed: onBack,
              style: btnStyle,
              icon: const Icon(FLucideIcons.arrowLeft, size: 20),
            ),
            Expanded(
              child: showTitle
                  ? _titleText(context, theme)
                  : focalPersonLabel != null && onPressFocal != null
                  ? Semantics(
                      button: true,
                      label: focalPersonLabel,
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: onPressFocal,
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Text(
                              focalPersonLabel!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.typography.body.sm.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            if (onImport != null)
              IconButton(
                tooltip: l10n.bejelujorImportGedcom,
                onPressed: onImport,
                style: btnStyle,
                icon: const Icon(FLucideIcons.download, size: 20),
              ),
            if (onImport != null) const SizedBox(width: 4),
            if (onGoOnline != null)
              IconButton(
                tooltip: l10n.bejelujorGoOnlineTooltip,
                onPressed: onGoOnline,
                style: btnStyle,
                icon: const Icon(FLucideIcons.cloudUpload, size: 20),
              ),
            if (onGoOnline != null) const SizedBox(width: 4),
            if (onGoOffline != null)
              IconButton(
                tooltip: l10n.bejelujorGoOfflineTooltip,
                onPressed: onGoOffline,
                style: btnStyle,
                icon: const Icon(FLucideIcons.cloudOff, size: 20),
              ),
            if (onGoOffline != null) const SizedBox(width: 4),
            if (onFork != null)
              IconButton(
                tooltip: l10n.bejelujorForkTooltip,
                onPressed: onFork,
                style: btnStyle,
                icon: const Icon(FLucideIcons.copy, size: 20),
              ),
            if (onFork != null) const SizedBox(width: 4),
            if (onGallery != null)
              IconButton(
                tooltip: l10n.bejelujorGalleryTitle,
                onPressed: onGallery,
                style: btnStyle,
                icon: const Icon(FLucideIcons.images, size: 20),
              ),
            if (onGallery != null) const SizedBox(width: 4),
            if (onMembers != null)
              IconButton(
                tooltip: l10n.bejelujorMembersTitle,
                onPressed: onMembers,
                style: btnStyle,
                icon: const Icon(FLucideIcons.users, size: 20),
              ),
            if (onMembers != null) const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.bejelujorExportGedcom,
              onPressed: onShare,
              style: btnStyle,
              icon: const Icon(FLucideIcons.share2, size: 20),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: l10n.bejelujorDeleteTreeTitle,
              onPressed: onDelete,
              style: btnStyle,
              icon: Icon(
                FLucideIcons.trash2,
                size: 20,
                color: theme.colors.destructive,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
