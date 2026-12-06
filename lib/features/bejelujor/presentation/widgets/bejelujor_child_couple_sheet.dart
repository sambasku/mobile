import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_repository.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_parent_couple.dart';
/// Bottom sheet pilih pasangan ortu (poligami). Null = batal.
Future<BejelujorParentCoupleOption?> showBejelujorPickParentCoupleSheet({
  required BuildContext context,
  required AppLocalizations l10n,
  required BejelujorGraphSnapshot graph,
  required String childId,
  String? title,
  String? subtitle,
}) async {
  final options = bejelujorParentCoupleOptionsForChild(
    childId,
    graph.families,
    graph.children,
  );
  if (options.isEmpty) return null;

  return showModalBottomSheet<BejelujorParentCoupleOption>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 8 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title ?? l10n.bejelujorParentCoupleSectionTitle,
                style: context.theme.typography.body.md.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null) ...[
                const Gap(4),
                Text(
                  subtitle,
                  style: context.theme.typography.body.sm.copyWith(
                    color: context.theme.colors.mutedForeground,
                  ),
                ),
              ],
              const Gap(8),
              FTileGroup(
                children: [
                  for (final opt in options)
                    FTile(
                      title: Text(
                        _coupleLabel(
                          l10n,
                          graph,
                          opt.anchorParentId,
                          opt.coParentId,
                        ),
                      ),
                      suffix: opt.isCurrent
                          ? FBadge(
                              variant: FBadgeVariant.primary,
                              child: Text(l10n.bejelujorParentCoupleCurrent),
                            )
                          : null,
                      onPress: () => Navigator.pop(sheetContext, opt),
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

String _coupleLabel(
  AppLocalizations l10n,
  BejelujorGraphSnapshot graph,
  String anchorId,
  String coParentId,
) {
  final unknown = l10n.bejelujorPersonUnknown;
  final anchor =
      graph.personById(anchorId)?.displayLabel(unknown) ?? unknown;
  final co = graph.personById(coParentId)?.displayLabel(unknown) ?? unknown;
  return l10n.bejelujorParentCoupleLabel(anchor, co);
}

/// Section di person sheet: pilih pasangan ortu bila poligami.
class BejelujorParentCoupleSection extends ConsumerWidget {
  const BejelujorParentCoupleSection({
    super.key,
    required this.treeId,
    required this.person,
    required this.graph,
    required this.enabled,
    required this.onChanged,
  });

  final String treeId;
  final BejelujorPerson person;
  final BejelujorGraphSnapshot graph;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final options = bejelujorParentCoupleOptionsForChild(
      person.id,
      graph.families,
      graph.children,
    );
    if (options.isEmpty) return const SizedBox.shrink();

    BejelujorParentCoupleOption? currentOpt;
    for (final o in options) {
      if (o.isCurrent) {
        currentOpt = o;
        break;
      }
    }
    final current = currentOpt ?? options.first;
    final currentLabel = _coupleLabel(
      l10n,
      graph,
      current.anchorParentId,
      current.coParentId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.bejelujorParentCoupleSectionTitle,
          style: context.theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const Gap(4),
        FTileGroup(
          children: [
            FTile(
              title: Text(currentLabel),
              subtitle: Text(l10n.bejelujorParentCoupleSectionHint),
              suffix: enabled
                  ? FButton(
                      style: context.theme.buttonStyles.outline.sm,
                      onPress: () => _pickAnother(
                        context,
                        ref,
                        l10n,
                      ),
                      child: Text(l10n.bejelujorParentCoupleChange),
                    )
                  : null,
            ),
          ],
        ),
        const Gap(8),
      ],
    );
  }

  Future<void> _pickAnother(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final picked = await showBejelujorPickParentCoupleSheet(
      context: context,
      l10n: l10n,
      graph: graph,
      childId: person.id,
    );
    if (picked == null || !context.mounted || picked.isCurrent) return;

    final label = _coupleLabel(
      l10n,
      graph,
      picked.anchorParentId,
      picked.coParentId,
    );
    final ok = await confirmBejelujorReassignChildCouple(
      context,
      l10n,
      coupleLabel: label,
    );
    if (!context.mounted || ok != true) return;

    try {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      await repo.reassignChildToParentCouple(
        treeId: treeId,
        childId: person.id,
        anchorParentId: picked.anchorParentId,
        coParentId: picked.coParentId,
      );
      unawaited(
        AnalyticsService.instance.logBejelujorChildReassignCouple(
          treeId: treeId,
        ),
      );
      onChanged();
    } on BejelujorGraphException catch (e) {
      if (!context.mounted) return;
      final msg = switch (e.code) {
        'PARENT_CYCLE' => l10n.bejelujorErrorCycle,
        'SELF_LINK' => l10n.bejelujorErrorSelfLink,
        _ => e.code,
      };
      await showAppErrorSheet(context, message: msg);
    }
  }
}

/// Konfirmasi pindah anak ke pasangan ini. True = pindah.
Future<bool?> confirmBejelujorReassignChildCouple(
  BuildContext context,
  AppLocalizations l10n, {
  required String coupleLabel,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) {
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.bejelujorReassignChildCoupleTitle),
                  subtitle: Text(
                    l10n.bejelujorReassignChildCoupleBody(coupleLabel),
                  ),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    onPress: () => Navigator.pop(sheetContext, true),
                    child: Text(l10n.bejelujorReassignChildCoupleConfirm),
                  ),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    variant: FButtonVariant.ghost,
                    onPress: () => Navigator.pop(sheetContext, false),
                    child: Text(l10n.bejelujorCancel),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}