import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';

/// Alur "Jadikan lokal": konfirmasi, hard-delete server, lalu mode lokal di HP.
Future<void> startGoOfflineFlow(
  BuildContext context,
  WidgetRef ref,
  String treeId,
) async {
  final goOffline = await ref.read(bejelujorGoOfflineProvider.future);
  if (!context.mounted) return;
  final outcome = await showModalBottomSheet<({String? errorCode})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _GoOfflineSheet(run: () => goOffline.run(treeId)),
  );
  if (outcome == null || !context.mounted) return;

  ref.invalidate(bejelujorTreesProvider);
  ref.invalidate(bejelujorGraphProvider(treeId));
  final l10n = AppLocalizations.of(context);
  final code = outcome.errorCode;
  if (code == null) {
    showFToast(context: context, title: Text(l10n.bejelujorGoOfflineDone));
    return;
  }
  await showAppErrorSheet(context, message: _messageFor(l10n, code));
}

String _messageFor(AppLocalizations l10n, String code) => switch (code) {
  'NETWORK' => l10n.bejelujorGoOfflineErrorNetwork,
  'FORBIDDEN_ROLE' => l10n.bejelujorGoOfflineErrorForbidden,
  _ => l10n.bejelujorGoOfflineErrorGeneric,
};

class _GoOfflineSheet extends StatefulWidget {
  const _GoOfflineSheet({required this.run});

  final Future<void> Function() run;

  @override
  State<_GoOfflineSheet> createState() => _GoOfflineSheetState();
}

class _GoOfflineSheetState extends State<_GoOfflineSheet> {
  bool _busy = false;

  Future<void> _go() async {
    setState(() => _busy = true);
    String? code;
    try {
      await widget.run();
    } on BejelujorSyncException catch (e) {
      code = e.code;
    } catch (_) {
      code = 'UNKNOWN';
    }
    if (!mounted) return;
    Navigator.pop(context, (errorCode: code));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return PopScope(
      canPop: !_busy,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bejelujorGoOfflineTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              Text(l10n.bejelujorGoOfflineBody),
              const Gap(12),
              FButton(
                variant: FButtonVariant.destructive,
                onPress: _busy ? null : _go,
                prefix: _busy ? const FCircularProgress(size: .sm) : null,
                child: Text(l10n.bejelujorGoOfflineConfirm),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: _busy ? null : () => Navigator.pop(context),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
