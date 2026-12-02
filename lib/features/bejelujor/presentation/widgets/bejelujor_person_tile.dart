import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_person_lifespan.dart';
import 'bejelujor_person_photo.dart';

/// Satu baris orang di daftar / hasil pencarian Bejelujor (selalu dalam [FTileGroup]).
class BejelujorPersonTile extends StatelessWidget with FTileMixin {
  const BejelujorPersonTile({
    super.key,
    required this.graph,
    required this.person,
    required this.onPress,
  });

  final BejelujorGraphSnapshot graph;
  final BejelujorPerson person;
  final VoidCallback onPress;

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

    return FTile(
      title: Text(
        name,
        style: theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colors.foreground,
        ),
      ),
      subtitle: lifespan == null ? null : Text(lifespan),
      prefix: BejelujorPersonPhoto(
        size: 40,
        localPath: graph.primaryPhotoByPersonId[person.id],
        semanticsLabel: l10n.bejelujorPrimaryPhoto,
        sex: person.sex,
      ),
      suffix: const Icon(FLucideIcons.chevronRight),
      onPress: onPress,
    );
  }
}
