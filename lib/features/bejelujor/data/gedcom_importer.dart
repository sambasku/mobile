import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:ulid/ulid.dart';

import '../domain/bejelujor_graph_rules.dart';
import '../domain/bejelujor_models.dart';
import 'gedcom_parser.dart';

/// Menulis hasil [GedcomParser] ke satu silsilah.
///
/// Duplikat (nama + tanggal lahir sama) dipakai ulang. Relasi yang membuat
/// siklus, menikahkan orang tua dengan anak, atau menaruh anak di dua
/// pasangan yang saling bentrok dilewati dan dihitung di [GedcomImportResult].
class GedcomImporter {
  GedcomImporter(this._db);

  final Database _db;

  Future<GedcomImportResult> import({
    required String gedcom,
    required String? ownerUserId,
    String? intoTreeId,
    String? title,
    void Function(int done, int total)? onPersonProgress,
  }) async {
    final draft = GedcomParser().parse(gedcom);
    final now = DateTime.now().toUtc().toIso8601String();

    final outcome = await _db.transaction((txn) async {
      var personsAdded = 0;
      var personsMerged = 0;
      var linksSkipped = 0;
      final id = intoTreeId ?? _newId();
      if (intoTreeId == null) {
        final treeTitle = _treeTitle(title);
        await txn.insert('trees', {
          'id': id,
          'title': treeTitle,
          'created_at': now,
          'updated_at': now,
          'sync_opt_in': 0,
          'owner_user_id': ownerUserId,
        });
      } else {
        await txn.update(
          'trees',
          {'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
      }

      final xrefToId = <String, String>{};
      final mergeToId = <String, String>{};
      final families = <BejelujorFamily>[];
      final childLinks = <BejelujorFamilyChild>[];

      if (intoTreeId != null) {
        await _seedExisting(
          txn,
          treeId: id,
          mergeToId: mergeToId,
          families: families,
          childLinks: childLinks,
        );
      }

      final totalPersons = draft.persons.length;
      var seenPersons = 0;
      onPersonProgress?.call(0, totalPersons);
      for (final person in draft.persons) {
        final key = gedcomPersonMergeKey(person.name, person.birthDate);
        final existingId = key == null ? null : mergeToId[key];
        if (existingId != null) {
          xrefToId[person.xref] = existingId;
          personsMerged++;
          await _fillExisting(txn, person, existingId, now);
        } else {
          final personId = _newId();
          xrefToId[person.xref] = personId;
          if (key != null) mergeToId[key] = personId;
          await txn.insert('persons', {
            'id': personId,
            'tree_id': id,
            'name': person.name,
            'sex': person.sex.wire,
            'is_living': person.hasDeath ? 0 : null,
            'notes': person.notes,
            'updated_at': now,
          });
          personsAdded++;
          await _insertPersonFacts(txn, id, personId, person, now);
        }
        final resolvedPersonId = xrefToId[person.xref]!;
        await _insertPersonExtensions(
          txn,
          treeId: id,
          personId: resolvedPersonId,
          person: person,
          now: now,
          fillOnly: existingId != null,
        );
        seenPersons++;
        if (onPersonProgress != null &&
            (seenPersons == totalPersons || seenPersons % 40 == 0)) {
          onPersonProgress(seenPersons, totalPersons);
          await Future<void>.delayed(const Duration(milliseconds: 16));
        }
      }

      for (final family in draft.families) {
        linksSkipped += await _applyFamily(
          txn,
          treeId: id,
          family: family,
          xrefToId: xrefToId,
          families: families,
          childLinks: childLinks,
          now: now,
        );
      }

      final focal = await txn.query(
        'trees',
        columns: ['focal_person_id'],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      final currentFocal = focal.isEmpty
          ? null
          : focal.first['focal_person_id']?.toString();
      if (currentFocal == null && xrefToId.isNotEmpty) {
        await txn.update(
          'trees',
          {'focal_person_id': xrefToId.values.first, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
      }
      return (
        treeId: id,
        personsAdded: personsAdded,
        personsMerged: personsMerged,
        linksSkipped: linksSkipped,
      );
    });

    return GedcomImportResult(
      treeId: outcome.treeId,
      personsAdded: outcome.personsAdded,
      personsMerged: outcome.personsMerged,
      linksSkipped: outcome.linksSkipped,
    );
  }

  Future<void> _seedExisting(
    Transaction txn, {
    required String treeId,
    required Map<String, String> mergeToId,
    required List<BejelujorFamily> families,
    required List<BejelujorFamilyChild> childLinks,
  }) async {
    final people = await txn.rawQuery(
      '''
      SELECT p.id, p.name, e.date_text
      FROM persons p
      LEFT JOIN events e ON e.person_id = p.id AND e.type = 'birt' AND e.deleted_at IS NULL
      WHERE p.tree_id = ? AND p.deleted_at IS NULL
      ''',
      [treeId],
    );
    for (final row in people) {
      final key = gedcomPersonMergeKey(
        row['name']?.toString(),
        row['date_text']?.toString(),
      );
      if (key != null) mergeToId.putIfAbsent(key, () => row['id']!.toString());
    }
    final famRows = await txn.query(
      'families',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    for (final row in famRows) {
      families.add(
        BejelujorFamily(
          id: row['id']!.toString(),
          treeId: treeId,
          partner1Id: row['partner1_id']?.toString(),
          partner2Id: row['partner2_id']?.toString(),
          relationStatus: row['relation_status']?.toString(),
          updatedAt: row['updated_at']!.toString(),
        ),
      );
    }
    if (families.isEmpty) return;
    final links = await txn.rawQuery(
      '''
      SELECT fc.family_id, fc.person_id, fc.pedigree, fc.sort_order
      FROM family_children fc
      INNER JOIN families f ON f.id = fc.family_id
      WHERE f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
      ''',
      [treeId],
    );
    for (final row in links) {
      childLinks.add(
        BejelujorFamilyChild(
          familyId: row['family_id']!.toString(),
          personId: row['person_id']!.toString(),
          pedigree: BejelujorPedigreeWire.parse(row['pedigree']?.toString()),
          sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
        ),
      );
    }
  }

  Future<void> _fillExisting(
    Transaction txn,
    GedcomDraftPerson person,
    String personId,
    String now,
  ) async {
    if (person.sex != BejelujorSex.unknown) {
      await txn.update(
        'persons',
        {'sex': person.sex.wire, 'updated_at': now},
        where: "id = ? AND sex = 'U'",
        whereArgs: [personId],
      );
    }
    if (person.hasDeath) {
      await txn.update(
        'persons',
        {'is_living': 0, 'updated_at': now},
        where: 'id = ? AND is_living IS NULL',
        whereArgs: [personId],
      );
    }
    final notes = person.notes;
    if (notes != null) {
      await txn.update(
        'persons',
        {'notes': notes, 'updated_at': now},
        where: 'id = ? AND notes IS NULL',
        whereArgs: [personId],
      );
    }
    await _insertPersonFacts(txn, null, personId, person, now, fillOnly: true);
  }

  Future<void> _insertPersonFacts(
    Transaction txn,
    String? treeId,
    String personId,
    GedcomDraftPerson person,
    String now, {
    bool fillOnly = false,
  }) async {
    final resolvedTree = treeId ?? await _treeIdOf(txn, personId);
    Future<void> event(
      BejelujorEventType type,
      String? date,
      String? place,
    ) async {
      if (date == null && place == null) return;
      if (fillOnly && await _hasPersonEvent(txn, personId, type)) return;
      await txn.insert('events', {
        'id': _newId(),
        'tree_id': resolvedTree,
        'person_id': personId,
        'type': type.wire,
        'date_text': date,
        'place': place,
        'updated_at': now,
      });
    }

    await event(BejelujorEventType.birth, person.birthDate, person.birthPlace);
    await event(BejelujorEventType.death, person.deathDate, person.deathPlace);

    final existingValues = fillOnly
        ? await _contactValues(txn, personId)
        : <String>{};
    var order = existingValues.length;
    for (final contact in person.contacts) {
      final fingerprint = '${contact.kind.wire}|${contact.value}';
      if (!existingValues.add(fingerprint)) continue;
      await txn.insert('person_contacts', {
        'id': _newId(),
        'tree_id': resolvedTree,
        'person_id': personId,
        'kind': contact.kind.wire,
        'value': contact.value,
        'sort_order': order,
        'updated_at': now,
      });
      order++;
    }
  }

  /// Gelar / marga / media metadata dari tag `_SAMBASKU_*` (Phase 7B).
  Future<void> _insertPersonExtensions(
    Transaction txn, {
    required String treeId,
    required String personId,
    required GedcomDraftPerson person,
    required String now,
    required bool fillOnly,
  }) async {
    var titleOrder = 0;
    if (fillOnly) {
      final existing = await txn.query(
        'person_titles',
        columns: ['title'],
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [personId],
      );
      titleOrder = existing.length;
      final have = {
        for (final row in existing) row['title']!.toString().toLowerCase(),
      };
      for (final title in person.titles) {
        if (!have.add(title.title.toLowerCase())) continue;
        await txn.insert('person_titles', {
          'id': _newId(),
          'tree_id': treeId,
          'person_id': personId,
          'title': title.title,
          'granted_by': title.grantedBy,
          'note': title.note,
          'date_text': title.dateText,
          'sort_order': titleOrder,
          'updated_at': now,
        });
        titleOrder++;
      }
    } else {
      for (final title in person.titles) {
        await txn.insert('person_titles', {
          'id': _newId(),
          'tree_id': treeId,
          'person_id': personId,
          'title': title.title,
          'granted_by': title.grantedBy,
          'note': title.note,
          'date_text': title.dateText,
          'sort_order': titleOrder,
          'updated_at': now,
        });
        titleOrder++;
      }
    }

    final clanNameToId = <String, String>{};
    final clanRows = await txn.query(
      'clans',
      columns: ['id', 'name'],
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    for (final row in clanRows) {
      clanNameToId[row['name']!.toString().toLowerCase()] = row['id']!
          .toString();
    }

    final existingClanLinks = fillOnly
        ? await txn.query(
            'person_clans',
            columns: ['clan_id'],
            where: 'person_id = ? AND deleted_at IS NULL',
            whereArgs: [personId],
          )
        : const <Map<String, Object?>>[];
    final haveClan = {
      for (final row in existingClanLinks) row['clan_id']!.toString(),
    };
    var clanOrder = haveClan.length;
    for (final link in person.clans) {
      final key = link.name.toLowerCase();
      var clanId = clanNameToId[key];
      if (clanId == null) {
        clanId = _newId();
        await txn.insert('clans', {
          'id': clanId,
          'tree_id': treeId,
          'name': link.name,
          'updated_at': now,
        });
        clanNameToId[key] = clanId;
      }
      if (!haveClan.add(clanId)) continue;
      await txn.insert('person_clans', {
        'id': _newId(),
        'tree_id': treeId,
        'person_id': personId,
        'clan_id': clanId,
        'acquired_kind': link.acquiredKind.wire,
        'sort_order': clanOrder,
        'updated_at': now,
      });
      clanOrder++;
    }

    final existingRemote = fillOnly
        ? {
            for (final row in await txn.query(
              'media',
              columns: ['remote_url'],
              where:
                  'person_id = ? AND deleted_at IS NULL AND remote_url IS NOT NULL',
              whereArgs: [personId],
            ))
              row['remote_url']!.toString(),
          }
        : <String>{};
    var mediaOrder = existingRemote.length;
    for (final ref in person.media) {
      if (!existingRemote.add(ref.remoteUrl)) continue;
      final mediaId = _newId();
      await txn.insert('media', {
        'id': mediaId,
        'tree_id': treeId,
        'person_id': personId,
        // ponytail: sentinel non-file; gallery skips missing paths.
        'local_path': '__gedcom_remote__/$mediaId',
        'mime': ref.mime,
        'sort_order': mediaOrder,
        'is_primary': mediaOrder == 0 ? 1 : 0,
        'kind': BejelujorMediaKind.image.wire,
        'upload_state': BejelujorMediaUploadState.uploaded.wire,
        'remote_url': ref.remoteUrl,
        'created_at': now,
        'updated_at': now,
      });
      mediaOrder++;
    }
  }

  Future<int> _applyFamily(
    Transaction txn, {
    required String treeId,
    required GedcomDraftFamily family,
    required Map<String, String> xrefToId,
    required List<BejelujorFamily> families,
    required List<BejelujorFamilyChild> childLinks,
    required String now,
  }) async {
    var skipped = 0;
    final husband = _resolve(family.husbandXref, xrefToId);
    final wife = _resolve(family.wifeXref, xrefToId);
    if (family.husbandXref != null && husband == null) skipped++;
    if (family.wifeXref != null && wife == null) skipped++;

    String? partner1 = husband;
    String? partner2 = wife;
    if (partner1 != null &&
        partner2 != null &&
        _spouseIllegal(partner1, partner2, families, childLinks)) {
      skipped++;
      partner2 = null;
    }
    if (partner1 == null && partner2 != null) {
      partner1 = partner2;
      partner2 = null;
    }

    String? familyId;
    if (partner1 != null) {
      familyId = _coupleId(families, partner1, partner2);
      if (familyId == null && partner2 != null) {
        familyId = _newId();
        await txn.insert('families', {
          'id': familyId,
          'tree_id': treeId,
          'partner1_id': partner1,
          'partner2_id': partner2,
          'relation_status': family.divorced ? 'divorced' : null,
          'marriage_kind': family.marriageKind?.wire,
          'updated_at': now,
        });
        families.add(
          BejelujorFamily(
            id: familyId,
            treeId: treeId,
            partner1Id: partner1,
            partner2Id: partner2,
            relationStatus: family.divorced ? 'divorced' : null,
            marriageKind: family.marriageKind,
            updatedAt: now,
          ),
        );
      } else if (familyId == null) {
        familyId = _newId();
        await txn.insert('families', {
          'id': familyId,
          'tree_id': treeId,
          'partner1_id': partner1,
          'marriage_kind': family.marriageKind?.wire,
          'updated_at': now,
        });
        families.add(
          BejelujorFamily(
            id: familyId,
            treeId: treeId,
            partner1Id: partner1,
            marriageKind: family.marriageKind,
            updatedAt: now,
          ),
        );
      } else {
        final patch = <String, Object?>{'updated_at': now};
        if (family.divorced) patch['relation_status'] = 'divorced';
        if (family.marriageKind != null) {
          patch['marriage_kind'] = family.marriageKind!.wire;
        }
        if (patch.length > 1) {
          await txn.update(
            'families',
            patch,
            where: 'id = ?',
            whereArgs: [familyId],
          );
        }
      }
      if (partner2 != null &&
          (family.marriageDate != null || family.marriagePlace != null) &&
          !await _hasFamilyEvent(txn, familyId, BejelujorEventType.marriage)) {
        await txn.insert('events', {
          'id': _newId(),
          'tree_id': treeId,
          'family_id': familyId,
          'type': BejelujorEventType.marriage.wire,
          'date_text': family.marriageDate,
          'place': family.marriagePlace,
          'updated_at': now,
        });
      }
    }

    var sort = 0;
    for (final child in family.children) {
      final childId = _resolve(child.xref, xrefToId);
      if (childId == null || familyId == null) {
        skipped++;
        continue;
      }
      if (childId == partner1 || childId == partner2) {
        skipped++;
        continue;
      }
      if (childLinks.any(
        (link) => link.familyId == familyId && link.personId == childId,
      )) {
        continue;
      }
      if (_childMarriageConflict(
        childId: childId,
        partner1: partner1,
        partner2: partner2,
        families: families,
        links: childLinks,
      )) {
        skipped++;
        continue;
      }
      final parents = [partner1, partner2].whereType<String>();
      final cycles = parents.any(
        (parentId) => bejelujorWouldCreateParentCycle(
          childId: childId,
          proposedParentId: parentId,
          families: families,
          childrenLinks: childLinks,
        ),
      );
      if (cycles) {
        skipped++;
        continue;
      }
      await txn.insert('family_children', {
        'family_id': familyId,
        'person_id': childId,
        'pedigree': child.pedigree.wire,
        'sort_order': sort,
      });
      childLinks.add(
        BejelujorFamilyChild(
          familyId: familyId,
          personId: childId,
          pedigree: child.pedigree,
          sortOrder: sort,
        ),
      );
      sort++;
    }
    return skipped;
  }

  bool _spouseIllegal(
    String a,
    String b,
    List<BejelujorFamily> families,
    List<BejelujorFamilyChild> links,
  ) {
    if (a == b) return true;
    return bejelujorWouldCreateParentCycle(
          childId: a,
          proposedParentId: b,
          families: families,
          childrenLinks: links,
        ) ||
        bejelujorWouldCreateParentCycle(
          childId: b,
          proposedParentId: a,
          families: families,
          childrenLinks: links,
        );
  }

  bool _childMarriageConflict({
    required String childId,
    required String? partner1,
    required String? partner2,
    required List<BejelujorFamily> families,
    required List<BejelujorFamilyChild> links,
  }) {
    final incoming = <String>{?partner1, ?partner2};
    if (incoming.length < 2) return false;
    for (final link in links) {
      if (link.personId != childId) continue;
      BejelujorFamily? fam;
      for (final candidate in families) {
        if (candidate.id == link.familyId) {
          fam = candidate;
          break;
        }
      }
      if (fam == null) continue;
      final existing = <String>{
        if (fam.partner1Id != null) fam.partner1Id!,
        if (fam.partner2Id != null) fam.partner2Id!,
      };
      if (existing.length < 2) continue;
      if (existing.containsAll(incoming)) continue;
      if (existing.intersection(incoming).length == 1) return true;
    }
    return false;
  }

  String? _coupleId(List<BejelujorFamily> families, String a, String? b) {
    for (final fam in families) {
      final p1 = fam.partner1Id;
      final p2 = fam.partner2Id;
      if (b == null) {
        if ((p1 == a && p2 == null) || (p2 == a && p1 == null)) return fam.id;
        continue;
      }
      if ((p1 == a && p2 == b) || (p1 == b && p2 == a)) return fam.id;
    }
    return null;
  }

  String? _resolve(String? xref, Map<String, String> xrefToId) {
    if (xref == null) return null;
    return xrefToId[xref];
  }

  Future<bool> _hasPersonEvent(
    Transaction txn,
    String personId,
    BejelujorEventType type,
  ) async {
    final rows = await txn.query(
      'events',
      columns: ['id'],
      where: 'person_id = ? AND type = ? AND deleted_at IS NULL',
      whereArgs: [personId, type.wire],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<bool> _hasFamilyEvent(
    Transaction txn,
    String familyId,
    BejelujorEventType type,
  ) async {
    final rows = await txn.query(
      'events',
      columns: ['id'],
      where: 'family_id = ? AND type = ? AND deleted_at IS NULL',
      whereArgs: [familyId, type.wire],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<Set<String>> _contactValues(Transaction txn, String personId) async {
    final rows = await txn.query(
      'person_contacts',
      columns: ['kind', 'value'],
      where: 'person_id = ?',
      whereArgs: [personId],
    );
    return {for (final row in rows) '${row['kind']}|${row['value']}'};
  }

  Future<String> _treeIdOf(Transaction txn, String personId) async {
    final rows = await txn.query(
      'persons',
      columns: ['tree_id'],
      where: 'id = ?',
      whereArgs: [personId],
      limit: 1,
    );
    return rows.first['tree_id']!.toString();
  }

  String _treeTitle(String? title) {
    final text = (title ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) return 'Silsilah';
    return text.length <= 80 ? text : text.substring(0, 80);
  }

  String _newId() => Ulid().toString();
}
