import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_repository.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_parent_couple.dart';
import '../../domain/bejelujor_relation_infer.dart';
import 'bejelujor_child_couple_sheet.dart';
import 'bejelujor_person_pick_sheet.dart';
import 'bejelujor_select_chips.dart';

/// Hasil sheet tambah relasi: orang baru (nama) atau orang yang sudah ada.
class _AddRelationChoice {
  const _AddRelationChoice.newPerson(this.name, this.sex)
      : existingPersonId = null;

  const _AddRelationChoice.existing(this.existingPersonId) : name = null, sex = null;

  final String? name;
  final String? existingPersonId;
  final BejelujorSex? sex;
}

Future<void> openBejelujorAddRelation(
  BuildContext context,
  WidgetRef ref, {
  required String treeId,
  required BejelujorPerson from,
  required List<BejelujorPerson> allPersons,
  required VoidCallback onChanged,
  String? focalPersonId,
  Future<void> Function(BejelujorPerson person)? onShiftFocal,
}) async {
  final l10n = AppLocalizations.of(context);
  final repoEarly = await ref.read(bejelujorRepositoryProvider.future);
  final graphEarly = await repoEarly.loadGraph(treeId);
  if (!context.mounted) return;
  final effectiveSex = effectiveSexForSpousePicker(
    from.sex,
    graphEarly.spousesOf(from.id).map((s) => s.person.sex),
  );
  final roles = <BejelujorRelationRole>[
    ...spouseRelationRolesForPicker(effectiveSex),
    BejelujorRelationRole.son,
    BejelujorRelationRole.daughter,
    BejelujorRelationRole.brother,
    BejelujorRelationRole.sister,
    BejelujorRelationRole.father,
    BejelujorRelationRole.mother,
  ];

  final picked = await showModalBottomSheet<BejelujorRelationRole>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) {
      return FTileGroup(
        children: [
          for (final role in roles)
            FTile(
              title: Text(_roleLabel(l10n, role)),
              onPress: () => Navigator.pop(ctx, role),
            ),
        ],
      );
    },
  );

  if (picked == null || !context.mounted) return;

  String? coParentId;
  final isChildRole =
      picked == BejelujorRelationRole.son ||
      picked == BejelujorRelationRole.daughter ||
      picked == BejelujorRelationRole.child;
  if (isChildRole) {
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    final graph = await repo.loadGraph(treeId);
    final partners = <BejelujorPerson>[];
    final seen = <String>{};
    for (final family in graph.families) {
      final String? other;
      if (family.partner1Id == from.id) {
        other = family.partner2Id;
      } else if (family.partner2Id == from.id) {
        other = family.partner1Id;
      } else {
        other = null;
      }
      if (other == null || !seen.add(other)) continue;
      final person = graph.personById(other);
      if (person != null) partners.add(person);
    }
    if (partners.length >= 2) {
      if (!context.mounted) return;
      coParentId = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (sheetContext) {
          return SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.bejelujorChildPickPartner),
                  const Gap(8),
                  FTileGroup(
                    children: [
                      for (final partner in partners)
                        FTile(
                          title: Text(
                            partner.displayLabel(l10n.bejelujorPersonUnknown),
                          ),
                          onPress: () =>
                              Navigator.pop(sheetContext, partner.id),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
      if (coParentId == null || !context.mounted) return;
    }
  }

  if (!context.mounted) return;

  final others = allPersons
      .where((p) => p.id != from.id)
      .toList(growable: false);
  final repoForPick = await ref.read(bejelujorRepositoryProvider.future);
  final graphForPick = await repoForPick.loadGraph(treeId);
  if (!context.mounted) return;
  final choice = await showModalBottomSheet<_AddRelationChoice>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => _BejelujorNewPersonNameSheet(
      l10n: l10n,
      role: picked,
      graph: graphForPick,
      candidates: others,
      onSave: (name, sex) => Navigator.pop(
        sheetContext,
        _AddRelationChoice.newPerson(name, sex),
      ),
      onPickExisting: (personId) =>
          Navigator.pop(sheetContext, _AddRelationChoice.existing(personId)),
    ),
  );
  if (choice == null || !context.mounted) return;

  try {
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    final graph = await repo.loadGraph(treeId);
    if (!context.mounted) return;

  final existingChildId = choice.existingPersonId;
  if (existingChildId != null &&
      isChildRole &&
      coParentId != null &&
      bejelujorChildOnWrongCouple(
        childId: existingChildId,
        anchorParentId: from.id,
        targetCoParentId: coParentId,
        families: graph.families,
        children: graph.children,
      )) {
      final coLabel = graph
              .personById(coParentId)
              ?.displayLabel(l10n.bejelujorPersonUnknown) ??
          l10n.bejelujorPersonUnknown;
      final anchorLabel = from.displayLabel(l10n.bejelujorPersonUnknown);
      final coupleLabel = l10n.bejelujorParentCoupleLabel(
        anchorLabel,
        coLabel,
      );
      final move = await confirmBejelujorReassignChildCouple(
        context,
        l10n,
        coupleLabel: coupleLabel,
      );
      if (!context.mounted || move != true) return;
      await repo.reassignChildToParentCouple(
        treeId: treeId,
        childId: existingChildId,
        anchorParentId: from.id,
        coParentId: coParentId,
      );
      unawaited(
        AnalyticsService.instance.logBejelujorChildReassignCouple(
          treeId: treeId,
        ),
      );
      onChanged();
      return;
    }

    final added = await repo.addRelation(
      treeId: treeId,
      fromPersonId: from.id,
      role: picked,
      newPersonName: choice.name,
      newPersonSex: choice.sex,
      existingPersonId: choice.existingPersonId,
      coParentId: coParentId,
    );
    if (added.createdUnknownParent) {
      unawaited(
        AnalyticsService.instance.logBejelujorSiblingAutoParent(
          treeId: treeId,
        ),
      );
    }
    onChanged();

    final isParentRole =
        picked == BejelujorRelationRole.father ||
        picked == BejelujorRelationRole.mother ||
        picked == BejelujorRelationRole.parent;
    final focal = focalPersonId;
    if (!context.mounted ||
        onShiftFocal == null ||
        focal == null ||
        focal == from.id ||
        !isParentRole) {
      return;
    }

    final shift = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final personLabel = from.displayLabel(l10n.bejelujorPersonUnknown);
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
                      title: Text(l10n.bejelujorShiftFocalAfterParentTitle),
                      subtitle: Text(
                        l10n.bejelujorShiftFocalAfterParentBody(personLabel),
                      ),
                    ),
                    FTile(
                      title: const SizedBox.shrink(),
                      suffix: FButton(
                        onPress: () => Navigator.pop(sheetContext, true),
                        child: Text(l10n.bejelujorShiftFocalConfirm),
                      ),
                    ),
                    FTile(
                      title: const SizedBox.shrink(),
                      suffix: FButton(
                        onPress: () => Navigator.pop(sheetContext, false),
                        child: Text(l10n.bejelujorKeepCurrentFocal),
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
    if (shift == true && context.mounted) {
      await onShiftFocal(from);
    }
  } on BejelujorGraphException catch (e) {
    if (!context.mounted) return;
    if (e.code == 'CHILD_OTHER_MARRIAGE' &&
        choice.existingPersonId != null &&
        coParentId != null &&
        isChildRole) {
      final repo = await ref.read(bejelujorRepositoryProvider.future);
      final graph = await repo.loadGraph(treeId);
      if (!context.mounted) return;
      final coLabel = graph
              .personById(coParentId)
              ?.displayLabel(l10n.bejelujorPersonUnknown) ??
          l10n.bejelujorPersonUnknown;
      final coupleLabel = l10n.bejelujorParentCoupleLabel(
        from.displayLabel(l10n.bejelujorPersonUnknown),
        coLabel,
      );
      final move = await confirmBejelujorReassignChildCouple(
        context,
        l10n,
        coupleLabel: coupleLabel,
      );
      if (!context.mounted || move != true) return;
      try {
        await repo.reassignChildToParentCouple(
          treeId: treeId,
          childId: choice.existingPersonId!,
          anchorParentId: from.id,
          coParentId: coParentId,
        );
        unawaited(
          AnalyticsService.instance.logBejelujorChildReassignCouple(
            treeId: treeId,
          ),
        );
        onChanged();
      } on BejelujorGraphException catch (inner) {
        if (!context.mounted) return;
        await showAppErrorSheet(
          context,
          message: _graphErrorMessage(l10n, inner.code),
        );
      }
      return;
    }
    await showAppErrorSheet(
      context,
      message: _graphErrorMessage(l10n, e.code),
    );
  }
}

String _graphErrorMessage(AppLocalizations l10n, String code) => switch (code) {
      'PARENT_CYCLE' => l10n.bejelujorErrorCycle,
      'SELF_LINK' => l10n.bejelujorErrorSelfLink,
      'NO_PARENTS_FOR_SIBLING' => l10n.bejelujorErrorNoParentsForSibling,
      'PARENT_CHILD_MARRIAGE' => l10n.bejelujorErrorParentChildMarriage,
      'CHILD_OTHER_MARRIAGE' => l10n.bejelujorErrorChildOtherMarriage,
      'SEX_ROLE_MISMATCH' => l10n.bejelujorErrorSexRoleMismatch,
      _ => code,
    };

class _BejelujorNewPersonNameSheet extends StatefulWidget {
  const _BejelujorNewPersonNameSheet({
    required this.l10n,
    required this.role,
    required this.graph,
    required this.candidates,
    required this.onSave,
    required this.onPickExisting,
  });

  final AppLocalizations l10n;
  final BejelujorRelationRole role;
  final BejelujorGraphSnapshot graph;
  final List<BejelujorPerson> candidates;
  final void Function(String name, BejelujorSex sex) onSave;
  final void Function(String personId) onPickExisting;

  @override
  State<_BejelujorNewPersonNameSheet> createState() =>
      _BejelujorNewPersonNameSheetState();
}

class _BejelujorNewPersonNameSheetState
    extends State<_BejelujorNewPersonNameSheet> {
  late final FocusNode _nameFocus;
  late final TextEditingController _nameCtrl;
  late BejelujorSex _sex;

  @override
  void initState() {
    super.initState();
    _nameFocus = FocusNode();
    _nameCtrl = TextEditingController();
    _sex = inferSexForRelationRole(widget.role) ??
        resolveSexForNewRelation(role: widget.role);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nameFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _openSearch() async {
    final picked = await showBejelujorPersonPickSheet(
      context,
      l10n: widget.l10n,
      graph: widget.graph,
      candidates: widget.candidates,
      title: widget.l10n.bejelujorSearchPersonTitle,
    );
    final personId = picked?.id;
    if (personId != null && mounted) widget.onPickExisting(personId);
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    return KeyboardDismissExclusion(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + viewInsets + bottomPad),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: FTextField(
                        focusNode: _nameFocus,
                        control: FTextFieldControl.managed(
                          controller: _nameCtrl,
                          onChange: (_) {},
                        ),
                        hint: widget.l10n.bejelujorPersonNameHint,
                        textInputAction: TextInputAction.done,
                        onSubmit: (_) => widget.onSave(_nameCtrl.text, _sex),
                      ),
                    ),
                    const Gap(8),
                    Semantics(
                      button: true,
                      label: widget.l10n.bejelujorSearchPersonTitle,
                      child: FButton(
                        style: context.theme.buttonStyles.outline.md,
                        onPress: _openSearch,
                        child: const Icon(FLucideIcons.search, size: 18),
                      ),
                    ),
                  ],
                ),
                if (inferSexForRelationRole(widget.role) == null) ...[
                  const Gap(8),
                  Text(
                    widget.l10n.bejelujorSexLabel,
                    style: context.theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Gap(4),
                  BejelujorSelectChips<BejelujorSex>(
                    options: BejelujorSex.values,
                    selected: _sex,
                    labelOf: (option) => _sexChipLabel(widget.l10n, option),
                    onChanged: (option) => setState(() => _sex = option),
                  ),
                ],
                const Gap(8),
                FButton(
                  onPress: () => widget.onSave(_nameCtrl.text, _sex),
                  child: Text(widget.l10n.bejelujorSave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _sexChipLabel(AppLocalizations l10n, BejelujorSex sex) => switch (sex) {
      BejelujorSex.male => l10n.bejelujorSexMale,
      BejelujorSex.female => l10n.bejelujorSexFemale,
      BejelujorSex.unknown => l10n.bejelujorSexUnknown,
    };

String _roleLabel(AppLocalizations l10n, BejelujorRelationRole role) {
  return switch (role) {
    BejelujorRelationRole.spouse => l10n.bejelujorRelationSpouse,
    BejelujorRelationRole.husband => l10n.bejelujorRelationHusband,
    BejelujorRelationRole.wife => l10n.bejelujorRelationWife,
    BejelujorRelationRole.son => l10n.bejelujorRelationSon,
    BejelujorRelationRole.daughter => l10n.bejelujorRelationDaughter,
    BejelujorRelationRole.child => l10n.bejelujorRelationChild,
    BejelujorRelationRole.brother => l10n.bejelujorRelationBrother,
    BejelujorRelationRole.sister => l10n.bejelujorRelationSister,
    BejelujorRelationRole.father => l10n.bejelujorRelationFather,
    BejelujorRelationRole.mother => l10n.bejelujorRelationMother,
    BejelujorRelationRole.parent => l10n.bejelujorRelationParent,
  };
}
