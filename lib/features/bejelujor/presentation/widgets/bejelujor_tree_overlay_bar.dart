import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/floating_overlay_icon_button.dart';

/// Bar transparan + tombol melayang (bukan [FHeader]) supaya kanvas/list full-bleed.
///
/// Aksi sekunder digabung di tombol "Lainnya" supaya Row tidak overflow di
/// layar sempit (banyak IconButton = ~72px overflow).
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
    this.onSyncNow,
    this.onGoOnline,
    this.onGoOffline,
    this.onFork,
    this.onTransferOwnership,
    this.onGallery,
    this.onMembers,
    this.onPressTitle,
    this.healthScore,
    this.onPressHealth,
  });

  final String title;
  final bool showTitle;
  final String? focalPersonLabel;
  final VoidCallback? onPressFocal;
  final VoidCallback onBack;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final VoidCallback? onImport;

  /// Pull + push manual. Null kalau silsilah lokal.
  final VoidCallback? onSyncNow;

  /// Null untuk silsilah yang sudah online atau tamu.
  final VoidCallback? onGoOnline;

  /// Null kecuali owner + Mode Cloud.
  final VoidCallback? onGoOffline;

  /// Gandakan silsilah (anggota aktif / pemilik lokal).
  final VoidCallback? onFork;

  /// Serah pemilik (owner + Mode Cloud).
  final VoidCallback? onTransferOwnership;

  /// Buka galeri foto tree. Null saat loading/error tanpa tree.
  final VoidCallback? onGallery;

  /// Anggota + undangan. Null kalau silsilah lokal.
  final VoidCallback? onMembers;

  /// Tap judul untuk ganti nama. Null = judul tidak bisa ditekan.
  final VoidCallback? onPressTitle;

  /// Skor kesehatan data 0–100 (Phase 7D). Null = sembunyikan chip.
  final int? healthScore;
  final VoidCallback? onPressHealth;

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

  ButtonStyle _compactBtn(BuildContext context) {
    return floatingOverlayIconButtonStyle(context, fill: 0.3).copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(36, 36)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
    );
  }

  Future<void> _showMoreActions(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    // Pop dulu, baru jalankan aksi setelah sheet tertutup. Pop+show sheet/
    // push berurutan di root navigator = barrier desync (UI seperti hang).
    var handled = false;
    final action = await showModalBottomSheet<_OverlayMoreAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        void choose(_OverlayMoreAction next) {
          if (handled) return;
          handled = true;
          Navigator.pop(sheetContext, next);
        }

        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  if (onSyncNow != null)
                    FTile(
                      title: Text(l10n.bejelujorSyncNowAction),
                      prefix: const Icon(FLucideIcons.refreshCw, size: 18),
                      onPress: () => choose(_OverlayMoreAction.syncNow),
                    ),
                  if (onGallery != null)
                    FTile(
                      title: Text(l10n.bejelujorGalleryTitle),
                      prefix: const Icon(FLucideIcons.images, size: 18),
                      onPress: () => choose(_OverlayMoreAction.gallery),
                    ),
                  if (onMembers != null)
                    FTile(
                      title: Text(l10n.bejelujorMembersTitle),
                      prefix: const Icon(FLucideIcons.users, size: 18),
                      onPress: () => choose(_OverlayMoreAction.members),
                    ),
                  if (onImport != null)
                    FTile(
                      title: Text(l10n.bejelujorImportGedcom),
                      prefix: const Icon(FLucideIcons.download, size: 18),
                      onPress: () => choose(_OverlayMoreAction.importGedcom),
                    ),
                  if (onGoOnline != null)
                    FTile(
                      title: Text(l10n.bejelujorGoOnlineTooltip),
                      prefix: const Icon(FLucideIcons.cloudUpload, size: 18),
                      onPress: () => choose(_OverlayMoreAction.goOnline),
                    ),
                  if (onGoOffline != null)
                    FTile(
                      title: Text(l10n.bejelujorGoOfflineTooltip),
                      prefix: const Icon(FLucideIcons.cloudOff, size: 18),
                      onPress: () => choose(_OverlayMoreAction.goOffline),
                    ),
                  if (onFork != null)
                    FTile(
                      title: Text(l10n.bejelujorForkTooltip),
                      prefix: const Icon(FLucideIcons.copy, size: 18),
                      onPress: () => choose(_OverlayMoreAction.fork),
                    ),
                  if (onTransferOwnership != null)
                    FTile(
                      title: Text(l10n.bejelujorTransferOwnershipAction),
                      prefix: const Icon(FLucideIcons.userCog, size: 18),
                      onPress: () => choose(_OverlayMoreAction.transferOwnership),
                    ),
                  FTile(
                    title: Text(l10n.bejelujorExportGedcom),
                    prefix: const Icon(FLucideIcons.share2, size: 18),
                    onPress: () => choose(_OverlayMoreAction.share),
                  ),
                  FTile(
                    title: Text(l10n.bejelujorDeleteTreeConfirm),
                    prefix: Icon(
                      FLucideIcons.trash2,
                      size: 18,
                      color: theme.colors.destructive,
                    ),
                    onPress: () => choose(_OverlayMoreAction.delete),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case _OverlayMoreAction.syncNow:
        onSyncNow?.call();
      case _OverlayMoreAction.gallery:
        onGallery?.call();
      case _OverlayMoreAction.members:
        onMembers?.call();
      case _OverlayMoreAction.importGedcom:
        onImport?.call();
      case _OverlayMoreAction.goOnline:
        onGoOnline?.call();
      case _OverlayMoreAction.goOffline:
        onGoOffline?.call();
      case _OverlayMoreAction.fork:
        onFork?.call();
      case _OverlayMoreAction.transferOwnership:
        onTransferOwnership?.call();
      case _OverlayMoreAction.share:
        onShare();
      case _OverlayMoreAction.delete:
        onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final top = MediaQuery.paddingOf(context).top;
    final btnStyle = _compactBtn(context);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.fromLTRB(8, top + 4, 8, 4),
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
            if (healthScore != null && onPressHealth != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: TextButton(
                  onPressed: onPressHealth,
                  style: btnStyle,
                  child: Text(
                    l10n.bejelujorDataHealthChip(healthScore!),
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            IconButton(
              tooltip: l10n.bejelujorTreeMoreActions,
              onPressed: () => _showMoreActions(context),
              style: btnStyle,
              icon: const Icon(FLucideIcons.ellipsis, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OverlayMoreAction {
  syncNow,
  gallery,
  members,
  importGedcom,
  goOnline,
  goOffline,
  fork,
  transferOwnership,
  share,
  delete,
}
