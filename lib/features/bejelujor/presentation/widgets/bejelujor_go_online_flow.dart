import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';

/// Alur "Jadikan online" untuk satu silsilah lokal: konfirmasi, unggah, lalu
/// toast sukses atau error sheet. Gagal = silsilah tetap lokal dan utuh.
Future<void> startGoOnlineFlow(
  BuildContext context,
  WidgetRef ref,
  String treeId, {
  String entry = 'tree',
}) async {
  final goOnline = await ref.read(bejelujorGoOnlineProvider.future);
  if (!context.mounted) return;
  final outcome = await showModalBottomSheet<({String? errorCode})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _GoOnlineSheet(upload: () => goOnline.run(treeId)),
  );
  if (outcome == null || !context.mounted) return;

  ref.invalidate(bejelujorTreesProvider);
  ref.invalidate(bejelujorGraphProvider(treeId));
  final l10n = AppLocalizations.of(context);
  final code = outcome.errorCode;
  if (code == null) {
    unawaited(AnalyticsService.instance.logBejelujorGoOnline(entry: entry));
    showFToast(context: context, title: Text(l10n.bejelujorGoOnlineDone));
    return;
  }
  await showAppErrorSheet(context, message: _messageFor(l10n, code));
}

String _messageFor(AppLocalizations l10n, String code) => switch (code) {
  'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
  'TREE_TOO_LARGE' => l10n.bejelujorGoOnlineErrorTooLarge,
  _ => l10n.bejelujorGoOnlineErrorGeneric,
};

/// Konfirmasi + spinner saat unggah. Saat unggah, sheet tidak bisa ditutup
/// (PopScope), jadi edit tidak bisa berjalan di belakangnya.
class _GoOnlineSheet extends StatefulWidget {
  const _GoOnlineSheet({required this.upload});

  final Future<void> Function() upload;

  @override
  State<_GoOnlineSheet> createState() => _GoOnlineSheetState();
}

class _GoOnlineSheetState extends State<_GoOnlineSheet> {
  bool _busy = false;

  Future<void> _go() async {
    setState(() => _busy = true);
    String? code;
    try {
      await widget.upload();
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
                l10n.bejelujorGoOnlineTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              Text(l10n.bejelujorGoOnlineBody),
              const Gap(12),
              FButton(
                onPress: _busy ? null : _go,
                prefix: _busy ? const FCircularProgress(size: .sm) : null,
                child: Text(l10n.bejelujorGoOnlineConfirm),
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
