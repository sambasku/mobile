import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_person_lifespan.dart';
import '../../../../shared/widgets/simple_list.dart';
import 'bejelujor_person_list_compact.dart';
import 'bejelujor_person_photo.dart';

/// Satu baris orang di daftar / hasil pencarian Bejelujor (selalu dalam [FTileGroup]).
class BejelujorPersonTile extends StatelessWidget with FTileMixin {
  const BejelujorPersonTile({
    super.key,
    required this.graph,
    required this.person,
    required this.onPress,
    this.onLongPress,
    this.selected,
    this.style,
  });

  final BejelujorGraphSnapshot graph;
  final BejelujorPerson person;
  final VoidCallback onPress;
  final VoidCallback? onLongPress;

  /// `null` = mode biasa. `true`/`false` = mode pilih, centang ikut nilai ini.
  final bool? selected;

  /// Gaya baris. Kosong = daftar rapat.
  final FItemStyleDelta? style;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final name = person.displayLabel(l10n.bejelujorPersonUnknown);
    final lifespan = bejelujorCanvasLifespanLine(
      l10n,
      person,
      graph.personEvent(person.id, BejelujorEventType.birth),
      graph.personEvent(person.id, BejelujorEventType.death),
    );
    final metaStyle = theme.typography.body.xs.copyWith(
      color: theme.colors.mutedForeground,
      height: 1.15,
    );

    return FTile(
      style: style ?? BejelujorPersonListCompact.tileStyleDelta(),
      title: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.typography.body.xs.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colors.foreground,
          height: 1.15,
        ),
      ),
      subtitle: lifespan == null
          ? null
          : Text(
              lifespan,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: metaStyle,
            ),
      prefix: BejelujorPersonPhoto(
        size: BejelujorPersonListCompact.avatarSize,
        localPath: graph.primaryPhotoByPersonId[person.id],
        semanticsLabel: l10n.bejelujorPrimaryPhoto,
        sex: person.sex,
      ),
      suffix: selected == null
          ? null
          : IgnorePointer(
              child: FCheckbox(value: selected!, onChange: (_) {}),
            ),
      onPress: onPress,
      onLongPress: onLongPress,
    );
  }
}

/// Baris orang di [SimpleList] (daftar / pencarian). Sheet pilih pakai [BejelujorPersonTile].
class BejelujorPersonListRow extends StatelessWidget {
  const BejelujorPersonListRow({
    super.key,
    required this.graph,
    required this.person,
    required this.onTap,
    this.selected,
  });

  final BejelujorGraphSnapshot graph;
  final BejelujorPerson person;
  final VoidCallback onTap;

  /// `null` = mode biasa. `true`/`false` = mode pilih, centang ikut nilai ini.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = person.displayLabel(l10n.bejelujorPersonUnknown);
    final lifespan = bejelujorCanvasLifespanLine(
      l10n,
      person,
      graph.personEvent(person.id, BejelujorEventType.birth),
      graph.personEvent(person.id, BejelujorEventType.death),
    );

    return SimpleListRow(
      leading: BejelujorPersonPhoto(
        size: BejelujorPersonListCompact.avatarSize,
        localPath: graph.primaryPhotoByPersonId[person.id],
        semanticsLabel: l10n.bejelujorPrimaryPhoto,
        sex: person.sex,
      ),
      title: name,
      subtitle: lifespan == null
          ? null
          : Text(
              lifespan,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
      trailing: selected == null
          ? null
          : IgnorePointer(
              child: FCheckbox(value: selected!, onChange: (_) {}),
            ),
      onTap: onTap,
    );
  }
}
