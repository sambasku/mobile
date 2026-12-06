import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Bottom sheet privasi ekspor.
/// Return: `false` = jangan sertakan living (default), `true` = sertakan,
/// `null` = batal.
Future<bool?> showBejelujorExportLivingSheet({
  required BuildContext context,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<bool>(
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
                l10n.bejelujorExportLivingTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(4),
              Text(
                l10n.bejelujorExportLivingHint,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FTileGroup(
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  FTile(
                    title: Text(l10n.bejelujorExportLivingSkip),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () => Navigator.pop(sheetContext, false),
                  ),
                  FTile(
                    title: Text(l10n.bejelujorExportLivingInclude),
                    suffix: const Icon(FLucideIcons.chevronRight),
                    onPress: () => Navigator.pop(sheetContext, true),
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
