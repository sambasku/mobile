import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_merge.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_field_diff_sheet.dart';

/// Sheet daftar kandidat merge (score ≥ 70) untuk seluruh tree.
Future<void> showBejelujorMergeCandidatesSheet(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorGraphSnapshot graph,
  required VoidCallback onMerged,
  String? focusPersonId,
}) async {
  final all = findMergeCandidates(graph);
  final candidates = focusPersonId == null
      ? all
      : all
            .where(
              (c) => c.a.id == focusPersonId || c.b.id == focusPersonId,
            )
            .toList();

  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = sheetContext.theme;
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      final height = MediaQuery.sizeOf(sheetContext).height * 0.7;
      final unknown = l10n.bejelujorPersonUnknown;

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
                  l10n.bejelujorMergeCandidatesTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(4),
                Text(
                  l10n.bejelujorMergeCandidatesHint,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(12),
                Expanded(
                  child: candidates.isEmpty
                      ? Center(
                          child: Text(
                            l10n.bejelujorMergeCandidatesEmpty,
                            textAlign: TextAlign.center,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: candidates.length,
                          separatorBuilder: (_, _) => const Gap(8),
                          itemBuilder: (context, i) {
                            final c = candidates[i];
                            final keep =
                                focusPersonId == c.b.id ? c.b : c.a;
                            final discard =
                                keep.id == c.a.id ? c.b : c.a;
                            return FTile(
                              title: Text(
                                '${keep.displayLabel(unknown)} ↔ ${discard.displayLabel(unknown)}',
                              ),
                              subtitle: Text(
                                l10n.bejelujorMergeScore(c.score),
                              ),
                              onPress: () async {
                                Navigator.pop(sheetContext);
                                if (!context.mounted) return;
                                final ok = await runBejelujorMerge(
                                  context,
                                  ref,
                                  treeId: treeId,
                                  keep: keep,
                                  discard: discard,
                                );
                                if (ok) onMerged();
                              },
                            );
                          },
                        ),
                ),
                FButton(
                  variant: FButtonVariant.ghost,
                  onPress: () => Navigator.pop(sheetContext),
                  child: Text(l10n.bejelujorCancel),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Diff field → merge keep←discard. Return true kalau berhasil digabung.
Future<bool> runBejelujorMerge(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorPerson keep,
  required BejelujorPerson discard,
}) async {
  final l10n = AppLocalizations.of(context);
  final unknown = l10n.bejelujorPersonUnknown;
  final picked = await showBejelujorFieldDiffSheet(
    context: context,
    title: l10n.bejelujorMergeDiffTitle,
    mine: personFieldsMap(keep),
    theirs: personFieldsMap(discard),
    mineLabel: keep.displayLabel(unknown),
    theirsLabel: discard.displayLabel(unknown),
  );
  if (picked == null || !context.mounted) return false;

  final confirm = await showModalBottomSheet<bool>(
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
                    title: Text(l10n.bejelujorMergeConfirmTitle),
                    subtitle: Text(
                      l10n.bejelujorMergeConfirmBody(
                        keep.displayLabel(unknown),
                        discard.displayLabel(unknown),
                      ),
                    ),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: () => Navigator.pop(sheetContext, true),
                      child: Text(l10n.bejelujorMergeConfirmAction),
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
  if (confirm != true || !context.mounted) return false;

  try {
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    await repo.mergePersons(
      treeId: treeId,
      keepId: keep.id,
      discardId: discard.id,
      fields: picked,
    );
    if (!context.mounted) return true;
    showFToast(
      context: context,
      title: Text(l10n.bejelujorMergeDone),
    );
    return true;
  } catch (_) {
    if (!context.mounted) return false;
    await showAppErrorSheet(
      context,
      message: l10n.bejelujorMergeFailed,
    );
    return false;
  }
}
