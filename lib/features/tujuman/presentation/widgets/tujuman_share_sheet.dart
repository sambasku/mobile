import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Tujuan share kemenangan Tujuman (#488).
enum TujumanShareTarget { linimasa, jinye, system }

/// Sheet pilihan tujuan share. Null = ditutup tanpa memilih.
Future<TujumanShareTarget?> showTujumanShareSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<TujumanShareTarget>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Text(
                l10n.tujumanShareSheetTitle,
                style: sheetContext.theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            FTileGroup(
              children: [
                FTile(
                  prefix: const Icon(FLucideIcons.send),
                  title: Text(l10n.tujumanShareFeed),
                  subtitle: Text(l10n.tujumanShareTargetLinimasaSubtitle),
                  onPress: () =>
                      Navigator.pop(sheetContext, TujumanShareTarget.linimasa),
                ),
                FTile(
                  prefix: const Icon(FLucideIcons.messageCircle),
                  title: Text(l10n.tujumanShareTargetJinye),
                  subtitle: Text(l10n.tujumanShareTargetJinyeSubtitle),
                  onPress: () =>
                      Navigator.pop(sheetContext, TujumanShareTarget.jinye),
                ),
                FTile(
                  prefix: const Icon(FLucideIcons.share2),
                  title: Text(l10n.tujumanShareTargetSystem),
                  subtitle: Text(l10n.tujumanShareTargetSystemSubtitle),
                  onPress: () =>
                      Navigator.pop(sheetContext, TujumanShareTarget.system),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Konfirmasi sebelum kirim publik (antisipasi salah tap).
Future<bool> showTujumanShareConfirmSheet(
  BuildContext context, {
  required TujumanShareTarget target,
}) async {
  final l10n = AppLocalizations.of(context);
  final isJinye = target == TujumanShareTarget.jinye;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isJinye
                  ? l10n.tujumanShareConfirmJinyeTitle
                  : l10n.tujumanShareConfirmLinimasaTitle,
              style: sheetContext.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(8),
            Text(
              isJinye
                  ? l10n.tujumanShareConfirmJinyeBody
                  : l10n.tujumanShareConfirmLinimasaBody,
              style: sheetContext.theme.typography.body.sm,
            ),
            const Gap(16),
            FButton(
              onPress: () => Navigator.pop(sheetContext, true),
              child: Text(l10n.tujumanShareConfirmSend),
            ),
            const Gap(8),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => Navigator.pop(sheetContext, false),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    ),
  );
  return ok ?? false;
}
