import 'package:pedigree_view/pedigree_view.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import '../../domain/bejelujor_pedigree_graph.dart';
import '../../domain/bejelujor_person_lifespan.dart';
import '../widgets/bejelujor_person_photo.dart';

/// Konversi snapshot Bejelujor ke graph generik [PedigreeGraphData].
PedigreeGraphData bejelujorToPedigreeGraphData(
  BejelujorGraphSnapshot snapshot,
  AppLocalizations l10n,
) {
  final birthByPerson = <String, BejelujorEvent>{};
  final deathByPerson = <String, BejelujorEvent>{};
  for (final ev in snapshot.events) {
    final pid = ev.personId;
    if (pid == null) continue;
    if (ev.type == BejelujorEventType.birth) {
      birthByPerson.putIfAbsent(pid, () => ev);
    } else if (ev.type == BejelujorEventType.death) {
      deathByPerson.putIfAbsent(pid, () => ev);
    }
  }

  final nodes = <String, PedigreeNodeData>{};
  for (final person in snapshot.persons) {
    final birth = birthByPerson[person.id];
    final death = deathByPerson[person.id];
    final bornRaw = bejelujorBirthRawForCanvas(birth);
    nodes[person.id] = PedigreeNodeData(
      id: person.id,
      primaryLabel: person.displayLabel(l10n.bejelujorPersonUnknown),
      // Sibling se-orangtua: tua di kiri; tanpa tanggal lahir di kanan.
      sortKey: bejelujorCanvasSiblingSortKey(
        personId: person.id,
        name: person.name,
        birth: birth,
      ),
      ageLabel: _canvasAgeLabel(l10n, person, birth, death),
      birthDateLabel: bornRaw == null || bornRaw.isEmpty
          ? null
          : bejelujorFormatCanvasDob(bornRaw),
      accentColor: switch (person.sex) {
        BejelujorSex.male => kBejelujorSexMaleAccent,
        BejelujorSex.female => kBejelujorSexFemaleAccent,
        _ => null,
      },
    );
  }

  return bejelujorPedigreeGraphData(snapshot, nodes);
}

String? _canvasAgeLabel(
  AppLocalizations l10n,
  BejelujorPerson person,
  BejelujorEvent? birth,
  BejelujorEvent? death,
) {
  final dob = bejelujorBirthRawForCanvas(birth);
  if (dob == null || dob.isEmpty) return null;
  final birthDate = bejelujorParseIsoDate(dob);
  int? age;
  if (birthDate != null && person.isLiving != false) {
    age = bejelujorCompletedAge(birthDate, DateTime.now());
  }
  if (age == null) {
    final year = bejelujorExtractYear(dob);
    if (year != null) {
      age = bejelujorAgeFromBirthYear(
        birthYear: year,
        deathYear: bejelujorExtractYear(bejelujorBirthRawForCanvas(death)),
        isLiving: person.isLiving,
      );
    }
  }
  if (age == null) return null;
  return l10n.bejelujorCanvasAgeShort(age);
}

/// Re-export untuk test.
List<PedigreeChildLinkData> bejelujorPedigreeChildLinksForLayout(
  BejelujorGraphSnapshot snapshot,
) => bejelujorCanonicalPedigreeChildLinks(snapshot);
