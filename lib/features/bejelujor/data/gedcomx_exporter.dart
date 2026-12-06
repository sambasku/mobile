import 'dart:convert';

import '../domain/bejelujor_models.dart';

/// Subset GEDCOM-X JSON + ekstensi SambasKu (Phase 7A).
///
/// Bukan full FamilySearch schema - cukup persons / relationships / facts
/// plus blok `sambasku` untuk gelar, marga, marriage_kind, media public_id.
class GedcomXExporter {
  String export(
    BejelujorGraphSnapshot snapshot, {
    List<BejelujorMedia> media = const [],
  }) {
    final persons = <Map<String, Object?>>[];
    for (final p in snapshot.persons) {
      final names = <Map<String, Object?>>[
        {
          'nameForms': [
            {
              'fullText': p.structuredName.formatDisplay(unknown: 'Unknown'),
            },
          ],
        },
      ];
      final facts = <Map<String, Object?>>[];
      for (final ev in snapshot.events.where((e) => e.personId == p.id)) {
        final type = _factType(ev.type);
        if (type == null) continue;
        final fact = <String, Object?>{'type': type};
        final date = ev.structuredDate.toGedcom();
        if (date.isNotEmpty) {
          fact['date'] = {'original': date};
        }
        final place = ev.place?.trim();
        if (place != null && place.isNotEmpty) {
          fact['place'] = {'original': place};
        }
        final title = ev.title?.trim();
        if (title != null && title.isNotEmpty) {
          fact['value'] = title;
        }
        facts.add(fact);
      }
      final gender = switch (p.sex) {
        BejelujorSex.male => 'http://gedcomx.org/Male',
        BejelujorSex.female => 'http://gedcomx.org/Female',
        BejelujorSex.unknown => 'http://gedcomx.org/Unknown',
      };
      persons.add({
        'id': p.id,
        'names': names,
        'gender': {'type': gender},
        if (facts.isNotEmpty) 'facts': facts,
      });
    }

    final relationships = <Map<String, Object?>>[];
    for (final f in snapshot.families) {
      if (f.partner1Id != null && f.partner2Id != null) {
        relationships.add({
          'id': 'rel-${f.id}',
          'type': 'http://gedcomx.org/Couple',
          'person1': {'resource': '#${f.partner1Id}'},
          'person2': {'resource': '#${f.partner2Id}'},
        });
      }
      for (final link in snapshot.children.where((c) => c.familyId == f.id)) {
        final parentId = f.partner1Id ?? f.partner2Id;
        if (parentId == null) continue;
        relationships.add({
          'id': 'rel-child-${f.id}-${link.personId}',
          'type': 'http://gedcomx.org/ParentChild',
          'person1': {'resource': '#$parentId'},
          'person2': {'resource': '#${link.personId}'},
        });
      }
    }

    final titles = <Map<String, Object?>>[
      for (final t in snapshot.personTitles)
        {
          'id': t.id,
          'personId': t.personId,
          'title': t.title,
          if (t.grantedBy != null && t.grantedBy!.trim().isNotEmpty)
            'grantedBy': t.grantedBy!.trim(),
          if (t.note != null && t.note!.trim().isNotEmpty)
            'note': t.note!.trim(),
          if (t.structuredDate.toGedcom().isNotEmpty)
            'date': t.structuredDate.toGedcom(),
        },
    ];

    final clans = <Map<String, Object?>>[
      for (final c in snapshot.clans) {'id': c.id, 'name': c.name},
    ];
    final personClans = <Map<String, Object?>>[
      for (final link in snapshot.personClans)
        {
          'id': link.id,
          'personId': link.personId,
          'clanId': link.clanId,
          'acquiredKind': link.acquiredKind.wire,
        },
    ];
    final marriageKinds = <Map<String, Object?>>[
      for (final f in snapshot.families)
        if (f.marriageKind != null)
          {'familyId': f.id, 'marriageKind': f.marriageKind!.wire},
    ];

    final mediaOut = <Map<String, Object?>>[];
    for (final m in media) {
      if (m.uploadState != BejelujorMediaUploadState.uploaded) continue;
      final remote = m.remoteUrl?.trim() ?? '';
      if (remote.isEmpty) continue;
      final pid = m.personId;
      if (pid == null) continue;
      final entry = <String, Object?>{
        'id': m.id,
        'personId': pid,
        if (_isHttpUrl(remote))
          'url': remote
        else
          'publicId': remote,
        if (m.mime != null) 'mime': m.mime,
      };
      mediaOut.add(entry);
    }

    final root = <String, Object?>{
      'description': snapshot.tree.title,
      'persons': persons,
      'relationships': relationships,
      'sambasku': {
        'titles': titles,
        'clans': clans,
        'personClans': personClans,
        'marriageKinds': marriageKinds,
        'media': mediaOut,
      },
    };
    return jsonEncode(root);
  }

  static String? _factType(BejelujorEventType type) => switch (type) {
    BejelujorEventType.birth => 'http://gedcomx.org/Birth',
    BejelujorEventType.death => 'http://gedcomx.org/Death',
    BejelujorEventType.marriage => 'http://gedcomx.org/Marriage',
    BejelujorEventType.occupation => 'http://gedcomx.org/Occupation',
    BejelujorEventType.graduation => 'http://gedcomx.org/Education',
    BejelujorEventType.even => 'http://gedcomx.org/Fact',
  };

  static bool _isHttpUrl(String value) {
    final lower = value.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }
}
