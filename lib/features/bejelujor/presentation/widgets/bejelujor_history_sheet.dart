import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../domain/bejelujor_history.dart';

/// Riwayat edit entity online + aksi kembalikan (push reverse op).
Future<void> showBejelujorHistorySheet({
  required BuildContext context,
  required WidgetRef ref,
  required String treeId,
  required String entity,
  required String entityId,
  required VoidCallback onRestored,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _HistorySheet(
      treeId: treeId,
      entity: entity,
      entityId: entityId,
      onRestored: onRestored,
    ),
  );
}

class _HistorySheet extends ConsumerStatefulWidget {
  const _HistorySheet({
    required this.treeId,
    required this.entity,
    required this.entityId,
    required this.onRestored,
  });

  final String treeId;
  final String entity;
  final String entityId;
  final VoidCallback onRestored;

  @override
  ConsumerState<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends ConsumerState<_HistorySheet> {
  bool _loading = true;
  String? _error;
  List<BejelujorHistoryItem> _items = const [];
  String? _busyId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final raw = await api.listHistory(
        widget.treeId,
        entity: widget.entity,
        entityId: widget.entityId,
      );
      if (!mounted) return;
      setState(() {
        _items = [for (final m in raw) BejelujorHistoryItem.fromJson(m)];
        _loading = false;
      });
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.code;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'UNKNOWN';
      });
    }
  }

  Future<void> _restore(BejelujorHistoryItem item) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (sheetContext) {
        final bottom = MediaQuery.paddingOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.bejelujorHistoryRestoreTitle),
              const Gap(8),
              Text(l10n.bejelujorHistoryRestoreBody),
              const Gap(12),
              FButton(
                onPress: () => Navigator.pop(sheetContext, true),
                child: Text(l10n.bejelujorHistoryRestoreConfirm),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.pop(sheetContext, false),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        );
      },
    );
    if (ok != true || !mounted) return;

    setState(() => _busyId = item.id);
    try {
      final api = ref.read(bejelujorSyncApiProvider);
      final engine = await ref.read(bejelujorSyncEngineProvider.future);
      final reverse = reverseOpFromHistory(item, baseRev: item.rev);
      if (reverse == null) {
        throw BejelujorSyncException('INVALID_HISTORY');
      }
      await api.push(widget.treeId, [reverse]);
      try {
        await engine.pull(widget.treeId);
      } on BejelujorSyncException {
        // Pull gagal: push sudah masuk; sync berikutnya menutup.
      }
      if (!mounted) return;
      widget.onRestored();
      showFToast(
        context: context,
        title: Text(l10n.bejelujorHistoryRestoreDone),
      );
      await _load();
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: switch (e.code) {
          'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
          _ => l10n.bejelujorHistoryRestoreFailed,
        },
      );
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  String _opLabel(AppLocalizations l10n, String op) => switch (op) {
    'create' => l10n.bejelujorHistoryOpCreate,
    'update' => l10n.bejelujorHistoryOpUpdate,
    'delete' => l10n.bejelujorHistoryOpDelete,
    _ => op,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.7;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bejelujorHistoryTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              Expanded(
                child: _loading
                    ? const Center(child: FCircularProgress())
                    : _error != null
                    ? Center(child: Text(l10n.bejelujorHistoryLoadFailed))
                    : _items.isEmpty
                    ? Center(child: Text(l10n.bejelujorHistoryEmpty))
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, _) => const Gap(8),
                        itemBuilder: (context, i) {
                          final item = _items[i];
                          final when = formatDateTimeIso(item.at);
                          final busy = _busyId == item.id;
                          return FTile(
                            title: Text(_opLabel(l10n, item.op)),
                            subtitle: Text(
                              '${when.isEmpty ? '-' : when}\nrev ${item.rev}',
                            ),
                            suffix: FButton(
                              variant: FButtonVariant.ghost,
                              onPress: busy ? null : () => _restore(item),
                              prefix: busy
                                  ? const FCircularProgress(size: .sm)
                                  : null,
                              child: Text(l10n.bejelujorHistoryRestoreAction),
                            ),
                          );
                        },
                      ),
              ),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.pop(context),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
