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

/// Alur "Jadikan lokal": konfirmasi (ack wajib), hard-delete server, mode lokal.
Future<void> startGoOfflineFlow(
  BuildContext context,
  WidgetRef ref,
  String treeId, {
  String entry = 'tree',
}) async {
  final goOffline = await ref.read(bejelujorGoOfflineProvider.future);
  final api = ref.read(bejelujorSyncApiProvider);
  if (!context.mounted) return;
  final outcome = await showModalBottomSheet<({String? errorCode})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => BejelujorGoOfflineSheet(
      run: () => goOffline.run(treeId),
      loadOtherMemberCount: () async {
        final members = await api.listMembers(treeId);
        return members.where((m) => m.role != 'owner').length;
      },
    ),
  );
  if (outcome == null || !context.mounted) return;

  ref.invalidate(bejelujorTreesProvider);
  ref.invalidate(bejelujorGraphProvider(treeId));
  final l10n = AppLocalizations.of(context);
  final code = outcome.errorCode;
  if (code == null) {
    unawaited(AnalyticsService.instance.logBejelujorGoOffline(entry: entry));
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

/// Sheet konfirmasi Cloud → Lokal. CTA destructive butuh checkbox ack.
@visibleForTesting
class BejelujorGoOfflineSheet extends StatefulWidget {
  const BejelujorGoOfflineSheet({
    required this.run,
    required this.loadOtherMemberCount,
    super.key,
  });

  final Future<void> Function() run;

  /// Jumlah anggota non-owner. Null = gagal muat (pakai copy generik).
  final Future<int?> Function() loadOtherMemberCount;

  @override
  State<BejelujorGoOfflineSheet> createState() =>
      _BejelujorGoOfflineSheetState();
}

class _BejelujorGoOfflineSheetState extends State<BejelujorGoOfflineSheet> {
  bool _busy = false;
  bool _ack = false;
  bool _loadingCount = true;
  int? _otherMemberCount;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCount());
  }

  Future<void> _loadCount() async {
    int? count;
    try {
      count = await widget.loadOtherMemberCount();
    } catch (_) {
      count = null;
    }
    if (!mounted) return;
    setState(() {
      _otherMemberCount = count;
      _loadingCount = false;
    });
  }

  Future<void> _go() async {
    if (!_ack || _busy) return;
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
    final canConfirm = _ack && !_busy && !_loadingCount;
    final body = _loadingCount
        ? null
        : _otherMemberCount == null
        ? l10n.bejelujorGoOfflineBody
        : l10n.bejelujorGoOfflineBodyWithCount(_otherMemberCount!);

    return PopScope(
      canPop: !_busy,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomPad),
          child: SingleChildScrollView(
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
                if (_loadingCount)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: FCircularProgress(size: .sm)),
                  )
                else
                  Text(body!),
                const Gap(12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FCheckbox(
                      value: _ack,
                      enabled: !_busy && !_loadingCount,
                      onChange: (v) => setState(() => _ack = v),
                    ),
                    const Gap(8),
                    Expanded(
                      child: GestureDetector(
                        onTap: _busy || _loadingCount
                            ? null
                            : () => setState(() => _ack = !_ack),
                        child: Text(
                          l10n.bejelujorGoOfflineAck,
                          style: theme.typography.body.sm,
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(12),
                FButton(
                  variant: FButtonVariant.destructive,
                  onPress: canConfirm ? _go : null,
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
      ),
    );
  }
}
