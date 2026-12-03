import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_graph_rules.dart';
import '../../domain/bejelujor_models.dart';

Future<bool> confirmBejelujorDeletePerson(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorGraphSnapshot graph,
  required BejelujorPerson person,
}) async {
  final l10n = AppLocalizations.of(context);
  final descendantCount = graph.descendantCount(person.id);

  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final body = descendantCount == 0
          ? l10n.bejelujorDeletePersonBody
          : l10n.bejelujorDeletePersonWithDescendantsBody(descendantCount);
      return SafeArea(
        top: false,
        child: Padding(
          padding: MediaQuery.of(sheetContext).viewInsets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.bejelujorDeletePersonTitle),
                    subtitle: Text(body),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: () => Navigator.pop(sheetContext, true),
                      child: Text(l10n.bejelujorDeleteTreeConfirm),
                    ),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      onPress: () => Navigator.pop(sheetContext, false),
                      child: Text(l10n.bejelujorCancel),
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

  if (ok != true || !context.mounted) return false;

  final repo = await ref.read(bejelujorRepositoryProvider.future);
  if (descendantCount == 0) {
    await repo.deletePerson(treeId, person.id);
  } else {
    await repo.deletePersonWithDescendants(treeId, person.id);
  }
  return true;
}

/// Konfirmasi hapus banyak orang yang dicentang di daftar.
/// Penghapusan dan loader ada di pemanggil, bukan di sheet ini.
Future<bool> confirmBejelujorDeletePersons(
  BuildContext context, {
  required int count,
}) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: MediaQuery.of(sheetContext).viewInsets,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.bejelujorDeletePersonsTitle(count)),
                    subtitle: Text(l10n.bejelujorDeletePersonsBody),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: () => Navigator.pop(sheetContext, true),
                      child: Text(l10n.bejelujorDeleteTreeConfirm),
                    ),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      onPress: () => Navigator.pop(sheetContext, false),
                      child: Text(l10n.bejelujorCancel),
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
  return ok == true && context.mounted;
}
