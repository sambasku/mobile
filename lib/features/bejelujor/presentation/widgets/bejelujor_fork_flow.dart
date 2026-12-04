import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../bejelujor_router.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_storage_mode.dart';

/// Gandakan silsilah: lokal = salin SQLite; cloud = POST fork + pull.
Future<void> startForkTreeFlow(
  BuildContext context,
  WidgetRef ref,
  BejelujorTree tree,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bejelujorForkTitle,
              style: context.theme.typography.body.lg.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Gap(8),
            Text(l10n.bejelujorForkBody),
            const Gap(12),
            FButton(
              onPress: () => Navigator.pop(sheetContext, true),
              child: Text(l10n.bejelujorForkConfirm),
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
  if (ok != true || !context.mounted) return;

  final outcome = await showModalBottomSheet<({String? newId, String? error})>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (_) => _ForkBusySheet(
      run: () => _fork(ref, tree),
    ),
  );
  if (outcome == null || !context.mounted) return;
  if (outcome.error != null) {
    await showAppErrorSheet(context, message: outcome.error!);
    return;
  }
  final newId = outcome.newId;
  if (newId == null) return;
  ref.invalidate(bejelujorTreesProvider);
  showFToast(context: context, title: Text(l10n.bejelujorForkDone));
  if (context.mounted) {
    context.push(BejelujorRouter.treePath(newId));
  }
}

Future<String> _fork(WidgetRef ref, BejelujorTree tree) async {
  final auth = await ref.read(authStatusProvider.future);
  final ownerUserId = bejelujorOwnerUserId(auth);
  final repo = await ref.read(bejelujorRepositoryProvider.future);

  if (tree.storageMode == BejelujorStorageMode.online) {
    final api = ref.read(bejelujorSyncApiProvider);
    final forked = await api.forkTree(tree.id);
    await repo.ensureOnlineStub(
      treeId: forked.id,
      ownerUserId: ownerUserId,
      myRole: 'owner',
      title: '${tree.title} (salinan)',
    );
    final engine = await ref.read(bejelujorSyncEngineProvider.future);
    try {
      await engine.pull(forked.id);
    } on BejelujorSyncException {
      // Stub sudah ada; pull berikutnya bisa mengisi.
    }
    return forked.id;
  }

  final copy = await repo.forkTree(tree.id, ownerUserId: ownerUserId);
  return copy.id;
}

class _ForkBusySheet extends StatefulWidget {
  const _ForkBusySheet({required this.run});

  final Future<String> Function() run;

  @override
  State<_ForkBusySheet> createState() => _ForkBusySheetState();
}

class _ForkBusySheetState extends State<_ForkBusySheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    try {
      final id = await widget.run();
      if (!mounted) return;
      Navigator.pop(context, (newId: id, error: null));
    } on BejelujorSyncException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'NETWORK' => l10n.bejelujorForkErrorNetwork,
        _ => l10n.bejelujorForkErrorGeneric,
      };
      Navigator.pop(context, (newId: null, error: msg));
    } catch (_) {
      if (!mounted) return;
      Navigator.pop(
        context,
        (newId: null, error: l10n.bejelujorForkErrorGeneric),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PopScope(
      canPop: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 24, 12, 24 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FCircularProgress(),
            const Gap(12),
            Text(l10n.bejelujorForkBusy),
          ],
        ),
      ),
    );
  }
}
