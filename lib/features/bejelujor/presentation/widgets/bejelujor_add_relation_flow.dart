import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_repository.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_person_list_compact.dart';
import 'bejelujor_person_tile.dart';

/// Hasil sheet tambah relasi: orang baru (nama) atau orang yang sudah ada.
class _AddRelationChoice {
  const _AddRelationChoice.newPerson(this.name) : existingPersonId = null;

  const _AddRelationChoice.existing(this.existingPersonId) : name = null;

  final String? name;
  final String? existingPersonId;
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
  final sex = from.sex;
  final roles = <BejelujorRelationRole>[
    if (sex == BejelujorSex.female) ...[
      BejelujorRelationRole.husband,
      BejelujorRelationRole.spouse,
    ] else if (sex == BejelujorSex.male) ...[
      BejelujorRelationRole.wife,
      BejelujorRelationRole.spouse,
    ] else ...[
      BejelujorRelationRole.spouse,
    ],
    BejelujorRelationRole.son,
    BejelujorRelationRole.daughter,
    BejelujorRelationRole.child,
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
      graph: graphForPick,
      candidates: others,
      onSave: (name) =>
          Navigator.pop(sheetContext, _AddRelationChoice.newPerson(name)),
      onPickExisting: (personId) =>
          Navigator.pop(sheetContext, _AddRelationChoice.existing(personId)),
    ),
  );
  if (choice == null || !context.mounted) return;

  try {
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    await repo.addRelation(
      treeId: treeId,
      fromPersonId: from.id,
      role: picked,
      newPersonName: choice.name,
      existingPersonId: choice.existingPersonId,
      coParentId: coParentId,
    );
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
    final msg = switch (e.code) {
      'PARENT_CYCLE' => l10n.bejelujorErrorCycle,
      'SELF_LINK' => l10n.bejelujorErrorSelfLink,
      'NO_PARENTS_FOR_SIBLING' => l10n.bejelujorErrorNoParentsForSibling,
      'PARENT_CHILD_MARRIAGE' => l10n.bejelujorErrorParentChildMarriage,
      'CHILD_OTHER_MARRIAGE' => l10n.bejelujorErrorChildOtherMarriage,
      _ => e.toString(),
    };
    await showAppErrorSheet(context, message: msg);
  }
}

class _BejelujorNewPersonNameSheet extends StatefulWidget {
  const _BejelujorNewPersonNameSheet({
    required this.l10n,
    required this.graph,
    required this.candidates,
    required this.onSave,
    required this.onPickExisting,
  });

  final AppLocalizations l10n;
  final BejelujorGraphSnapshot graph;
  final List<BejelujorPerson> candidates;
  final void Function(String name) onSave;
  final void Function(String personId) onPickExisting;

  @override
  State<_BejelujorNewPersonNameSheet> createState() =>
      _BejelujorNewPersonNameSheetState();
}

class _BejelujorNewPersonNameSheetState
    extends State<_BejelujorNewPersonNameSheet> {
  late final FocusNode _nameFocus;
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameFocus = FocusNode();
    _nameCtrl = TextEditingController();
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
    final personId = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) => _ExistingPersonPicker(
        l10n: widget.l10n,
        graph: widget.graph,
        candidates: widget.candidates,
      ),
    );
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
                        onSubmit: (_) => widget.onSave(_nameCtrl.text),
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
                const Gap(8),
                FButton(
                  onPress: () => widget.onSave(_nameCtrl.text),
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

class _ExistingPersonPicker extends StatefulWidget {
  const _ExistingPersonPicker({
    required this.l10n,
    required this.graph,
    required this.candidates,
  });

  final AppLocalizations l10n;
  final BejelujorGraphSnapshot graph;
  final List<BejelujorPerson> candidates;

  @override
  State<_ExistingPersonPicker> createState() => _ExistingPersonPickerState();
}

class _ExistingPersonPickerState extends State<_ExistingPersonPicker> {
  final _query = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.text.trim().toLowerCase();
    final unknown = widget.l10n.bejelujorPersonUnknown;
    final filtered = [
      for (final person in widget.candidates)
        if (q.isEmpty || person.displayLabel(unknown).toLowerCase().contains(q))
          person,
    ];
    final height = MediaQuery.sizeOf(context).height * 0.7;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: Column(
            children: [
              FTextField(
                control: FTextFieldControl.managed(
                  controller: _query,
                  onChange: (_) => setState(() {}),
                ),
                hint: widget.l10n.bejelujorSearchPersonHint,
                textInputAction: TextInputAction.search,
              ),
              const Gap(8),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(widget.l10n.bejelujorSearchPersonEmpty),
                      )
                    : FTileGroup.builder(
                        scrollController: _scroll,
                        count: filtered.length,
                        tileBuilder: (context, index) {
                          final person = filtered[index];
                          return BejelujorPersonTile(
                            graph: widget.graph,
                            person: person,
                            style: BejelujorPersonListCompact
                                .searchTileStyleDelta(),
                            onPress: () => Navigator.pop(context, person.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
