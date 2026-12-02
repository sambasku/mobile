import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../../../shared/widgets/tile_group_list.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_person_list_compact.dart';
import 'bejelujor_person_tile.dart';

List<BejelujorPerson> bejelujorFilterPersonsByQuery(
  List<BejelujorPerson> persons,
  String query,
  String unknownLabel,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return persons;

  return persons.where((p) {
    final label = p.displayLabel(unknownLabel).toLowerCase();
    return label.contains(q);
  }).toList();
}

class BejelujorPersonSearchField extends HookWidget {
  const BejelujorPersonSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hint,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return FTextField(
      style: BejelujorPersonListCompact.searchFieldStyleDelta(),
      control: FTextFieldControl.managed(
        controller: controller,
        onChange: (_) {},
      ),
      focusNode: focusNode,
      hint: hint,
      textInputAction: TextInputAction.search,
      clearable: (value) => value.text.isNotEmpty,
      prefixBuilder: (context, style, variants) {
        return Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Icon(
            FLucideIcons.search,
            size: 16,
            color: context.theme.colors.mutedForeground,
          ),
        );
      },
    );
  }
}

Future<void> showBejelujorPersonSearchSheet({
  required BuildContext context,
  required BejelujorGraphSnapshot graph,
  required void Function(BejelujorPerson person) onPersonChosen,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return KeyboardDismissExclusion(
        child: _BejelujorPersonSearchSheet(
          graph: graph,
          onPersonChosen: (person) {
            Navigator.pop(sheetContext);
            onPersonChosen(person);
          },
        ),
      );
    },
  );
}

class _BejelujorPersonSearchSheet extends HookWidget {
  const _BejelujorPersonSearchSheet({
    required this.graph,
    required this.onPersonChosen,
  });

  final BejelujorGraphSnapshot graph;
  final void Function(BejelujorPerson person) onPersonChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final queryController = useTextEditingController();
    final query = useListenable(queryController).text;

    final filtered = useMemoized(
      () => bejelujorFilterPersonsByQuery(
        graph.persons,
        query,
        l10n.bejelujorPersonUnknown,
      ),
      [graph.persons, query, l10n.bejelujorPersonUnknown],
    );

    final theme = context.theme;
    final listMaxHeight = MediaQuery.sizeOf(context).height * 0.45;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12 +
              MediaQuery.paddingOf(context).bottom +
              MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bejelujorSearchPersonTitle,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: BejelujorPersonListCompact.listGap),
            BejelujorPersonSearchField(
              controller: queryController,
              hint: l10n.bejelujorSearchPersonHint,
            ),
            const SizedBox(height: BejelujorPersonListCompact.listGap),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: listMaxHeight),
              child: filtered.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        l10n.bejelujorSearchPersonEmpty,
                        textAlign: TextAlign.center,
                        style: theme.typography.body.xs.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    )
                  : TileGroupList<BejelujorPerson>(
                      items: filtered,
                      hasMore: false,
                      onLoadMore: () async {},
                      tileBuilder: (context, person) => BejelujorPersonTile(
                        graph: graph,
                        person: person,
                        onPress: () => onPersonChosen(person),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
