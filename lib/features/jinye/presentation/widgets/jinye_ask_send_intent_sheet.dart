import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Teks polos di Jinye tanya (bukan balasan, stiker, atau foto) perlu dipilih
/// dulu: makna kata, atau komentar biasa. Suara tidak lewat jalur ini.
bool jinyeAskSendNeedsIntent({
  required bool isAsk,
  required bool isReply,
  required bool hasSticker,
  required bool hasImage,
}) {
  return isAsk && !isReply && !hasSticker && !hasImage;
}

/// `true` = makna, `false` = komentar biasa, `null` = batal.
Future<bool?> showJinyeAskSendIntentSheet(
  BuildContext context, {
  required String lemma,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      return Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(title: Text(l10n.jinyeAskSendIntentTitle(lemma))),
                  FTile(
                    title: const Text(''),
                    suffix: FButton(
                      onPress: () => Navigator.of(sheetContext).pop(true),
                      child: Text(l10n.jinyeAskSendIntentMeaning),
                    ),
                  ),
                  FTile(
                    title: const Text(''),
                    suffix: FButton(
                      variant: FButtonVariant.outline,
                      onPress: () => Navigator.of(sheetContext).pop(false),
                      child: Text(l10n.jinyeAskSendIntentComment),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
