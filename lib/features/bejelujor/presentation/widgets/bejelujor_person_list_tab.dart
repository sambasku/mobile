import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/tile_group_list.dart';
import '../../data/bejelujor_providers.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_delete_person_flow.dart';
import 'bejelujor_person_list_compact.dart';
import 'bejelujor_person_search.dart';
import 'bejelujor_person_tile.dart';

/// Daftar orang dalam silsilah (gaya [TileGroupList] inbox notifikasi).
class BejelujorPersonListTab extends HookConsumerWidget {
  const BejelujorPersonListTab({
    super.key,
    required this.treeId,
    required this.graph,
    required this.searchController,
    required this.searchFocusNode,
    required this.onPersonPress,
    required this.onDeleted,
  });

  final String treeId;
  final BejelujorGraphSnapshot graph;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final void Function(BejelujorPerson person) onPersonPress;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final query = useListenable(searchController).text;
    final selecting = useState(false);
    final selected = useState<Set<String>>(<String>{});
    final busy = useState(false);

    final items = useMemoized(
      () => bejelujorFilterPersonsByQuery(
        graph.persons,
        query,
        l10n.bejelujorPersonUnknown,
      ),
      [graph.persons, query, l10n.bejelujorPersonUnknown],
    );

    void toggle(String id) {
      final next = {...selected.value};
      if (!next.add(id)) next.remove(id);
      selected.value = next;
    }

    void startSelecting(String id) {
      selecting.value = true;
      selected.value = {...selected.value, id};
    }

    Future<void> deleteSelected() async {
      if (busy.value || selected.value.isEmpty) return;
      final ids = selected.value.toList();
      final ok = await confirmBejelujorDeletePersons(
        context,
        count: ids.length,
      );
      if (!ok || !context.mounted) return;
      busy.value = true;
      try {
        final repo = await ref.read(bejelujorRepositoryProvider.future);
        for (final id in ids) {
          await repo.deletePerson(treeId, id);
        }
        if (!context.mounted) return;
        showFToast(
          context: context,
          title: Text(l10n.bejelujorDeletePersonsDone(ids.length)),
        );
        selecting.value = false;
        selected.value = <String>{};
        onDeleted();
      } catch (_) {
        if (!context.mounted) return;
        await showAppErrorSheet(
          context,
          message: l10n.bejelujorDeletePersonsFailed,
        );
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    final selectionBar = selecting.value
        ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: busy.value
                          ? null
                          : () {
                              selecting.value = false;
                              selected.value = <String>{};
                            },
                      child: Text(l10n.bejelujorCancel),
                    ),
                    const SizedBox(width: 8),
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: busy.value
                          ? null
                          : () {
                              selected.value = {
                                ...selected.value,
                                for (final person in items) person.id,
                              };
                            },
                      child: Text(l10n.bejelujorListSelectAll),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FButton(
                  variant: FButtonVariant.destructive,
                  onPress: busy.value || selected.value.isEmpty
                      ? null
                      : deleteSelected,
                  prefix: busy.value ? const FCircularProgress() : null,
                  child: Text(
                    busy.value
                        ? l10n.bejelujorDeletePersonsBusy
                        : l10n.bejelujorDeletePersonsAction(
                            selected.value.length,
                          ),
                  ),
                ),
              ],
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BejelujorPersonSearchField(
          controller: searchController,
          focusNode: searchFocusNode,
          hint: l10n.bejelujorSearchPersonHint,
        ),
        const SizedBox(height: BejelujorPersonListCompact.listGap),
        Expanded(
          child: IgnorePointer(
            ignoring: busy.value,
            child: items.isEmpty
                ? Center(
                    child: Text(
                      l10n.bejelujorSearchPersonEmpty,
                      textAlign: TextAlign.center,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  )
                : TileGroupList<BejelujorPerson>(
                    items: items,
                    hasMore: false,
                    onLoadMore: () async {},
                    tileBuilder: (context, person) => BejelujorPersonTile(
                      graph: graph,
                      person: person,
                      style: person.id == items.first.id
                          ? BejelujorPersonListCompact.firstTileStyleDelta()
                          : null,
                      selected: selecting.value
                          ? selected.value.contains(person.id)
                          : null,
                      onLongPress: busy.value
                          ? null
                          : () => startSelecting(person.id),
                      onPress: () {
                        if (selecting.value) {
                          toggle(person.id);
                          return;
                        }
                        onPersonPress(person);
                      },
                    ),
                  ),
          ),
        ),
        ?selectionBar,
      ],
    );
  }
}
