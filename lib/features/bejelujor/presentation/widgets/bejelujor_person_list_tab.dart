import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/tile_group_list.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_person_list_compact.dart';
import 'bejelujor_person_search.dart';
import 'bejelujor_person_tile.dart';

/// Daftar orang dalam silsilah (gaya [TileGroupList] inbox notifikasi).
class BejelujorPersonListTab extends HookWidget {
  const BejelujorPersonListTab({
    super.key,
    required this.graph,
    required this.searchController,
    required this.searchFocusNode,
    required this.onPersonPress,
  });

  final BejelujorGraphSnapshot graph;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final void Function(BejelujorPerson person) onPersonPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final query = useListenable(searchController).text;

    final items = useMemoized(
      () => bejelujorFilterPersonsByQuery(
        graph.persons,
        query,
        l10n.bejelujorPersonUnknown,
      ),
      [graph.persons, query, l10n.bejelujorPersonUnknown],
    );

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
                    onPress: () => onPersonPress(person),
                  ),
                ),
        ),
      ],
    );
  }
}
