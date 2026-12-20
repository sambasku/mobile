import 'dart:convert';
import 'dart:io';

import 'package:sqflite_sqlcipher/sqflite.dart';
import 'package:ulid/ulid.dart';

import '../../../shared/utils/compress_image_for_upload.dart';
import '../domain/bejelujor_graph_rules.dart';
import '../domain/bejelujor_relation_infer.dart';
import '../domain/bejelujor_living.dart';
import '../domain/bejelujor_models.dart';
import '../domain/bejelujor_storage_mode.dart';
import '../domain/bejelujor_transfer_format.dart';
import 'bejelujor_database.dart';
import 'bejelujor_export_file.dart';
import 'bejelujor_media_storage.dart';
import 'bejelujor_nominatim.dart';
import 'bejelujor_sync_api.dart';
import 'gedcom_exporter.dart';
import 'gedcom7_exporter.dart';
import 'gedcom_importer.dart';
import 'gedcom_parser.dart';
import 'gedcomx_exporter.dart';

class BejelujorRepository {
  BejelujorRepository(this._db);

  final BejelujorDatabase _db;

  Database get _raw => _db.raw;

  String _nowIso() => DateTime.now().toUtc().toIso8601String();

  String _newId() => Ulid().toString();

  /// Catat op untuk sinkronisasi. Hanya silsilah online yang menulis outbox.
  /// `entityKey` = id entity; untuk family_child = `familyId|personId`.
  Future<void> _enqueue(
    DatabaseExecutor txn, {
    required String treeId,
    required String entity,
    required String entityKey,
    required String action,
    Map<String, Object?>? fields,
  }) async {
    final rows = await txn.query(
      'trees',
      columns: ['storage_mode'],
      where: 'id = ?',
      whereArgs: [treeId],
    );
    if (rows.isEmpty || rows.first['storage_mode'] != 'online') return;
    await txn.insert('sync_outbox', {
      'op_id': _newId(),
      'tree_id': treeId,
      'entity': entity,
      'entity_key': entityKey,
      'action': action,
      'fields_json': fields == null ? null : jsonEncode(fields),
      'created_at': _nowIso(),
    });
  }

  Future<List<BejelujorTreeSummary>> listTrees({
    required String? ownerUserId,
  }) async {
    if (ownerUserId != null) await _claimLegacyTrees(ownerUserId);
    final rows = await _raw.rawQuery('''
SELECT t.id, t.title, t.created_at, t.updated_at, t.sync_opt_in,
       t.viewport_scale, t.viewport_dx, t.viewport_dy, t.focal_person_id,
       t.owner_user_id, t.storage_mode, t.my_role,
       COUNT(p.id) AS person_count
FROM trees t
LEFT JOIN persons p ON p.tree_id = t.id AND p.deleted_at IS NULL
WHERE ${ownerUserId == null ? 't.owner_user_id IS NULL' : 't.owner_user_id = ?'}
GROUP BY t.id
ORDER BY t.updated_at DESC
''', ownerUserId == null ? const <Object?>[] : [ownerUserId]);
    return [
      for (final row in rows)
        BejelujorTreeSummary(
          tree: _treeFromRow(row),
          personCount: (row['person_count'] as num?)?.toInt() ?? 0,
        ),
    ];
  }

  Future<BejelujorTree> createTree({
    required String title,
    required String? ownerUserId,
    String? firstPersonName,
    BejelujorSex firstPersonSex = BejelujorSex.unknown,
    BejelujorStorageMode storageMode = BejelujorStorageMode.local,
  }) async {
    final treeId = _newId();
    final now = _nowIso();
    await _raw.transaction((txn) async {
      await txn.insert('trees', {
        'id': treeId,
        'title': title.trim().isEmpty ? 'Silsilah' : title.trim(),
        'created_at': now,
        'updated_at': now,
        'sync_opt_in': 0,
        'owner_user_id': ownerUserId,
        'storage_mode': storageMode.name,
      });
      final personId = _newId();
      await txn.insert('persons', {
        'id': personId,
        'tree_id': treeId,
        'name': firstPersonName?.trim(),
        'sex': firstPersonSex.wire,
        'updated_at': now,
      });
      await txn.update(
        'trees',
        {'focal_person_id': personId, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [treeId],
      );
    });
    return (await getTree(treeId))!;
  }

  /// Jumlah perubahan yang belum terkirim ke server. [treeId] null = semua tree.
  Future<int> countPendingOps({String? treeId}) async {
    final rows = await _raw.rawQuery(
      treeId == null
          ? 'SELECT COUNT(*) AS n FROM sync_outbox'
          : 'SELECT COUNT(*) AS n FROM sync_outbox WHERE tree_id = ?',
      treeId == null ? const <Object?>[] : [treeId],
    );
    return (rows.single['n'] as int?) ?? 0;
  }

  Future<void> deleteTree(String treeId, {required String? ownerUserId}) async {
    await _requireOwner(treeId, ownerUserId);
    await _raw.delete('trees', where: 'id = ?', whereArgs: [treeId]);
    await BejelujorMediaStorage.deleteTreeMediaDir(treeId);
  }

  /// Salinan mandiri lokal: ID baru, [ownerUserId] jadi pemilik, tanpa outbox/media.
  Future<BejelujorTree> forkTree(
    String sourceTreeId, {
    required String? ownerUserId,
  }) async {
    final source = await getTree(sourceTreeId);
    if (source == null) {
      throw StateError('silsilah sumber tidak ada');
    }
    final newTreeId = _newId();
    final now = _nowIso();
    final personMap = <String, String>{};
    final familyMap = <String, String>{};
    final placeMap = <String, String>{};

    await _raw.transaction((txn) async {
      final persons = await txn.query(
        'persons',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in persons) {
        personMap[row['id']!.toString()] = _newId();
      }
      final families = await txn.query(
        'families',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in families) {
        familyMap[row['id']!.toString()] = _newId();
      }
      final places = await txn.query(
        'places',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in places) {
        placeMap[row['id']!.toString()] = _newId();
      }

      String? mapPerson(Object? id) {
        if (id == null) return null;
        return personMap[id.toString()];
      }

      String? mapFamily(Object? id) {
        if (id == null) return null;
        return familyMap[id.toString()];
      }

      String? mapPlace(Object? id) {
        if (id == null) return null;
        return placeMap[id.toString()];
      }

      final title = source.title.trim().isEmpty
          ? 'Silsilah'
          : '${source.title.trim()} (salinan)';
      await txn.insert('trees', {
        'id': newTreeId,
        'title': title,
        'created_at': now,
        'updated_at': now,
        'sync_opt_in': 0,
        'owner_user_id': ownerUserId,
        'storage_mode': 'local',
        'my_role': null,
        'remote_rev': null,
        'focal_person_id': mapPerson(source.focalPersonId),
      });

      for (final row in persons) {
        final oldId = row['id']!.toString();
        await txn.insert('persons', {
          'id': personMap[oldId],
          'tree_id': newTreeId,
          'name': row['name'],
          'given': row['given'],
          'surname': row['surname'],
          'prefix': row['prefix'],
          'suffix': row['suffix'],
          'nickname': row['nickname'],
          'sex': row['sex'] ?? 'U',
          'is_living': row['is_living'],
          'notes': row['notes'],
          'layout_dx': row['layout_dx'],
          'layout_dy': row['layout_dy'],
          'updated_at': now,
        });
      }

      for (final row in families) {
        final oldId = row['id']!.toString();
        await txn.insert('families', {
          'id': familyMap[oldId],
          'tree_id': newTreeId,
          'partner1_id': mapPerson(row['partner1_id']),
          'partner2_id': mapPerson(row['partner2_id']),
          'relation_status': row['relation_status'],
          'marriage_kind': row['marriage_kind'],
          'updated_at': now,
        });
      }

      final links = await txn.query(
        'family_children',
        where:
            'family_id IN (SELECT id FROM families WHERE tree_id = ?) '
            'AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in links) {
        final familyId = mapFamily(row['family_id']);
        final personId = mapPerson(row['person_id']);
        if (familyId == null || personId == null) continue;
        await txn.insert('family_children', {
          'family_id': familyId,
          'person_id': personId,
          'pedigree': row['pedigree'] ?? 'birth',
          'sort_order': row['sort_order'] ?? 0,
        });
      }

      for (final row in places) {
        final oldId = row['id']!.toString();
        await txn.insert('places', {
          'id': placeMap[oldId],
          'tree_id': newTreeId,
          'display_name': row['display_name'],
          'short_label': row['short_label'],
          'lat': row['lat'],
          'lng': row['lng'],
          'country_code': row['country_code'],
          'admin1': row['admin1'],
          'admin2': row['admin2'],
          'osm_type': row['osm_type'],
          'osm_id': row['osm_id'],
          'created_at': now,
          'updated_at': now,
        });
      }

      final events = await txn.query(
        'events',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in events) {
        await txn.insert('events', {
          'id': _newId(),
          'tree_id': newTreeId,
          'person_id': mapPerson(row['person_id']),
          'family_id': mapFamily(row['family_id']),
          'type': row['type'],
          'title': row['title'],
          'date_text': row['date_text'],
          'date_kind': row['date_kind'],
          'date_from': row['date_from'],
          'date_to': row['date_to'],
          'place': row['place'],
          'place_id': mapPlace(row['place_id']),
          'updated_at': now,
        });
      }

      final appellations = await txn.query(
        'person_appellations',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in appellations) {
        final personId = mapPerson(row['person_id']);
        if (personId == null) continue;
        await txn.insert('person_appellations', {
          'id': _newId(),
          'tree_id': newTreeId,
          'person_id': personId,
          'value': row['value'],
          'sort_order': row['sort_order'] ?? 0,
          'updated_at': now,
        });
      }

      final titles = await txn.query(
        'person_titles',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in titles) {
        final personId = mapPerson(row['person_id']);
        if (personId == null) continue;
        await txn.insert('person_titles', {
          'id': _newId(),
          'tree_id': newTreeId,
          'person_id': personId,
          'title': row['title'],
          'granted_by': row['granted_by'],
          'note': row['note'],
          'sort_order': row['sort_order'] ?? 0,
          'date_text': row['date_text'],
          'date_kind': row['date_kind'],
          'date_from': row['date_from'],
          'date_to': row['date_to'],
          'updated_at': now,
        });
      }

      final clanIdMap = <String, String>{};
      final clans = await txn.query(
        'clans',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in clans) {
        final newId = _newId();
        clanIdMap[row['id']!.toString()] = newId;
        await txn.insert('clans', {
          'id': newId,
          'tree_id': newTreeId,
          'name': row['name'],
          'updated_at': now,
        });
      }

      final personClans = await txn.query(
        'person_clans',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [sourceTreeId],
      );
      for (final row in personClans) {
        final personId = mapPerson(row['person_id']);
        final clanId = clanIdMap[row['clan_id']?.toString()];
        if (personId == null || clanId == null) continue;
        await txn.insert('person_clans', {
          'id': _newId(),
          'tree_id': newTreeId,
          'person_id': personId,
          'clan_id': clanId,
          'acquired_kind': row['acquired_kind'],
          'sort_order': row['sort_order'] ?? 0,
          'updated_at': now,
        });
      }
    });

    return (await getTree(newTreeId))!;
  }

  Future<BejelujorTree?> getTree(String treeId) async {
    final rows = await _raw.query(
      'trees',
      where: 'id = ?',
      whereArgs: [treeId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _treeFromRow(rows.first);
  }

  /// Setelah serah pemilik online: perbarui [my_role] lokal tanpa purge tree.
  Future<void> updateLocalMyRole(String treeId, String myRole) async {
    await _raw.update(
      'trees',
      {'my_role': myRole},
      where: 'id = ?',
      whereArgs: [treeId],
    );
  }

  /// Stub lokal setelah terima undangan (belum ada baris tree di HP ini).
  /// [ownerUserId] = akun yang menyimpan cache (bukan harus owner server).
  /// Kalau tree id sudah ada milik akun lokal lain, jangan dicuri - lempar
  /// [BejelujorSyncException] `TREE_LOCAL_ACCOUNT_COLLISION`.
  Future<void> ensureOnlineStub({
    required String treeId,
    required String? ownerUserId,
    required String myRole,
    String title = 'Silsilah',
  }) async {
    final existing = await getTree(treeId);
    if (existing != null) {
      final existingOwner = existing.ownerUserId;
      if (existingOwner != null &&
          ownerUserId != null &&
          existingOwner != ownerUserId) {
        throw BejelujorSyncException('TREE_LOCAL_ACCOUNT_COLLISION');
      }
      await _raw.update(
        'trees',
        {
          'storage_mode': 'online',
          'my_role': myRole,
          'owner_user_id': ?ownerUserId,
        },
        where: 'id = ?',
        whereArgs: [treeId],
      );
      return;
    }
    final now = _nowIso();
    await _raw.insert('trees', {
      'id': treeId,
      'title': title,
      'created_at': now,
      'updated_at': now,
      'sync_opt_in': 0,
      'owner_user_id': ownerUserId,
      'storage_mode': 'online',
      'my_role': myRole,
      'remote_rev': 0,
    });
  }

  /// Ganti judul. Silsilah online juga mengirim op `tree` ke server.
  Future<void> updateTreeTitle(String treeId, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'tidak boleh kosong');
    }
    await _raw.transaction((txn) async {
      await txn.update(
        'trees',
        {'title': trimmed, 'updated_at': _nowIso()},
        where: 'id = ?',
        whereArgs: [treeId],
      );
      await _enqueue(
        txn,
        treeId: treeId,
        entity: 'tree',
        entityKey: treeId,
        action: 'upsert',
        fields: {'title': trimmed},
      );
    });
  }

  /// Tandai atau batalkan status bercerai antara [personA] dan [personB].
  Future<void> setCoupleDivorced({
    required String treeId,
    required String personA,
    required String personB,
    required bool divorced,
  }) async {
    const where =
        'tree_id = ? AND ((partner1_id = ? AND partner2_id = ?) OR (partner1_id = ? AND partner2_id = ?))';
    final whereArgs = [treeId, personA, personB, personB, personA];
    final status = divorced ? 'divorced' : null;
    await _raw.transaction((txn) async {
      final fams = await txn.query(
        'families',
        columns: ['id'],
        where: where,
        whereArgs: whereArgs,
      );
      await txn.update(
        'families',
        {'relation_status': status, 'updated_at': _nowIso()},
        where: where,
        whereArgs: whereArgs,
      );
      for (final fam in fams) {
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family',
          entityKey: fam['id']!.toString(),
          action: 'upsert',
          fields: {'relation_status': status},
        );
      }
    });
  }

  /// Set cara kawin pasangan ([kind] null = hapus / belum diisi).
  Future<void> setCoupleMarriageKind({
    required String treeId,
    required String personA,
    required String personB,
    required BejelujorMarriageKind? kind,
  }) async {
    const where =
        'tree_id = ? AND ((partner1_id = ? AND partner2_id = ?) OR (partner1_id = ? AND partner2_id = ?))';
    final whereArgs = [treeId, personA, personB, personB, personA];
    final wire = kind?.wire;
    await _raw.transaction((txn) async {
      final fams = await txn.query(
        'families',
        columns: ['id'],
        where: where,
        whereArgs: whereArgs,
      );
      await txn.update(
        'families',
        {'marriage_kind': wire, 'updated_at': _nowIso()},
        where: where,
        whereArgs: whereArgs,
      );
      for (final fam in fams) {
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family',
          entityKey: fam['id']!.toString(),
          action: 'upsert',
          fields: {'marriage_kind': wire},
        );
      }
    });
  }

  /// Tanggal dan tempat nikah satu pasangan (event `marr` di family mereka).
  /// Tanggal dan tempat sama-sama kosong = event dihapus.
  Future<void> setCoupleMarriage({
    required String treeId,
    required String personA,
    required String personB,
    String? dateText,
    String? dateKind,
    String? dateFrom,
    String? dateTo,
    String? place,
    String? placeId,
  }) async {
    final famRows = await _raw.query(
      'families',
      columns: ['id'],
      where: 'tree_id = ? AND ((partner1_id = ? AND partner2_id = ?) OR (partner1_id = ? AND partner2_id = ?)) AND deleted_at IS NULL',
      whereArgs: [treeId, personA, personB, personB, personA],
      limit: 1,
    );
    if (famRows.isEmpty) throw StateError('pasangan tidak ada');
    final familyId = famRows.first['id']!.toString();

    final date = dateText?.trim();
    final kind = dateKind?.trim();
    final from = dateFrom?.trim();
    final to = dateTo?.trim();
    final plac = place?.trim();
    final pid = placeId?.trim();
    final hasData =
        (date != null && date.isNotEmpty) ||
        (from != null && from.isNotEmpty) ||
        (to != null && to.isNotEmpty) ||
        (plac != null && plac.isNotEmpty) ||
        (pid != null && pid.isNotEmpty);

    final existing = await _raw.query(
      'events',
      columns: ['id'],
      where: 'family_id = ? AND type = ? AND deleted_at IS NULL',
      whereArgs: [familyId, BejelujorEventType.marriage.wire],
      limit: 1,
    );
    final now = _nowIso();
    final eventValues = <String, Object?>{
      'date_text': date,
      'date_kind': kind,
      'date_from': from,
      'date_to': to,
      'place': plac,
      'place_id': pid,
      'updated_at': now,
    };
    // Sync wire: teks `place` saja dulu; `place_id` lokal sampai bj_places live.
    final eventFields = <String, Object?>{
      'date_text': date,
      'date_kind': kind,
      'date_from': from,
      'date_to': to,
      'place': plac,
    };
    await _raw.transaction((txn) async {
      if (!hasData) {
        if (existing.isNotEmpty) {
          final id = existing.first['id']!.toString();
          await txn.delete('events', where: 'id = ?', whereArgs: [id]);
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'event',
            entityKey: id,
            action: 'delete',
          );
        }
      } else if (existing.isNotEmpty) {
        final id = existing.first['id']!.toString();
        await txn.update(
          'events',
          eventValues,
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'event',
          entityKey: id,
          action: 'upsert',
          fields: eventFields,
        );
      } else {
        final id = _newId();
        await txn.insert('events', {
          'id': id,
          'tree_id': treeId,
          'family_id': familyId,
          'type': BejelujorEventType.marriage.wire,
          ...eventValues,
        });
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'event',
          entityKey: id,
          action: 'upsert',
          fields: {
            'family_id': familyId,
            'type': BejelujorEventType.marriage.wire,
            ...eventFields,
          },
        );
      }
    });
    await _touchTree(treeId);
  }

  Future<void> setFocalPerson(String treeId, String personId) async {
    await _raw.update(
      'trees',
      {'focal_person_id': personId, 'updated_at': _nowIso()},
      where: 'id = ?',
      whereArgs: [treeId],
    );
  }

  Future<BejelujorGraphSnapshot> loadGraph(String treeId) async {
    await _repairSoloChildFamilyLinks(treeId);
    final tree = await getTree(treeId);
    if (tree == null) {
      throw StateError('tree tidak ada');
    }
    final persons = await _listPersons(treeId);
    final families = await _listFamilies(treeId);
    final children = await _listChildren(treeId);
    final events = await _listEvents(treeId);
    final contacts = await _listContacts(treeId);
    final appellations = await _listAppellations(treeId);
    final personTitles = await _listPersonTitles(treeId);
    final clans = await listClans(treeId);
    final personClans = await _listPersonClans(treeId);
    final primaryPhotos = await _loadPrimaryPhotoPaths(treeId);
    return BejelujorGraphSnapshot(
      tree: tree,
      persons: persons,
      families: families,
      children: children,
      events: events,
      contacts: contacts,
      appellations: appellations,
      personTitles: personTitles,
      clans: clans,
      personClans: personClans,
      primaryPhotoByPersonId: primaryPhotos,
    );
  }

  /// Ganti seluruh kontak satu orang. Nilai kosong dibuang.
  /// Teks diketik manual; tidak membaca buku telepon perangkat.
  Future<void> replacePersonContacts({
    required String treeId,
    required String personId,
    required List<({BejelujorContactKind kind, String value})> contacts,
  }) async {
    final now = _nowIso();
    await _raw.transaction((txn) async {
      await txn.delete(
        'person_contacts',
        where: 'tree_id = ? AND person_id = ?',
        whereArgs: [treeId, personId],
      );
      var order = 0;
      for (final contact in contacts) {
        final value = contact.value.trim();
        if (value.isEmpty) continue;
        await txn.insert('person_contacts', {
          'id': _newId(),
          'tree_id': treeId,
          'person_id': personId,
          'kind': contact.kind.wire,
          'value': value,
          'sort_order': order,
          'updated_at': now,
        });
        order++;
      }
    });
    await _touchTree(treeId);
  }

  /// Ganti seluruh petuturan panggilan satu orang. Nilai kosong dibuang.
  /// Diff lama vs baru dipakai supaya sync outbox hanya menulis yang berubah
  /// (upsert baru/berubah, delete tombstone untuk yang hilang).
  Future<void> replacePersonAppellations({
    required String treeId,
    required String personId,
    required List<String> values,
  }) async {
    final now = _nowIso();
    final trimmed = <String>[];
    for (final raw in values) {
      final v = raw.trim();
      if (v.isNotEmpty) trimmed.add(v);
    }
    await _raw.transaction((txn) async {
      final existing = await txn.query(
        'person_appellations',
        where: 'tree_id = ? AND person_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId, personId],
        orderBy: 'sort_order ASC, updated_at ASC',
      );
      // Pakai ulang baris lama (urut) supaya id stabil; surplus ditombstone,
      // defisit di-insert sebagai baris baru.
      final shared = trimmed.length < existing.length
          ? trimmed.length
          : existing.length;
      for (var i = 0; i < shared; i++) {
        final row = existing[i];
        final oldValue = row['value']?.toString() ?? '';
        final oldOrder = (row['sort_order'] as num?)?.toInt() ?? 0;
        if (oldValue == trimmed[i] && oldOrder == i) continue;
        final id = row['id']!.toString();
        await txn.update(
          'person_appellations',
          {'value': trimmed[i], 'sort_order': i, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'appellation',
          entityKey: id,
          action: 'upsert',
          fields: {
            'person_id': personId,
            'value': trimmed[i],
            'sort_order': i,
          },
        );
      }
      for (var i = shared; i < existing.length; i++) {
        final id = existing[i]['id']!.toString();
        await txn.update(
          'person_appellations',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'appellation',
          entityKey: id,
          action: 'delete',
        );
      }
      for (var i = shared; i < trimmed.length; i++) {
        final id = _newId();
        await txn.insert('person_appellations', {
          'id': id,
          'tree_id': treeId,
          'person_id': personId,
          'value': trimmed[i],
          'sort_order': i,
          'updated_at': now,
        });
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'appellation',
          entityKey: id,
          action: 'upsert',
          fields: {
            'person_id': personId,
            'value': trimmed[i],
            'sort_order': i,
          },
        );
      }
    });
    await _touchTree(treeId);
  }

  /// Ganti seluruh gelar adat satu orang. Judul kosong dibuang.
  Future<List<BejelujorClan>> listClans(String treeId) async {
    final rows = await _raw.query(
      'clans',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
      orderBy: 'name COLLATE NOCASE ASC, updated_at ASC',
    );
    return rows.map(_clanFromRow).toList();
  }

  /// Buat marga baru di katalog silsilah. Nama di-trim; kosong ditolak.
  Future<BejelujorClan> createClan({
    required String treeId,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'nama marga kosong');
    }
    final id = _newId();
    final now = _nowIso();
    await _raw.transaction((txn) async {
      await txn.insert('clans', {
        'id': id,
        'tree_id': treeId,
        'name': trimmed,
        'updated_at': now,
      });
      await _enqueue(
        txn,
        treeId: treeId,
        entity: 'clan',
        entityKey: id,
        action: 'upsert',
        fields: {'name': trimmed},
      );
    });
    await _touchTree(treeId);
    return BejelujorClan(
      id: id,
      treeId: treeId,
      name: trimmed,
      updatedAt: now,
    );
  }

  /// Id opsional di-reuse seperti titles; surplus ditombstone + outbox
  /// `person_clan`. Tidak menghapus katalog `clans`.
  Future<void> replacePersonClans({
    required String treeId,
    required String personId,
    required List<
      ({String? id, String clanId, BejelujorClanAcquiredKind acquiredKind})
    >
    links,
  }) async {
    final now = _nowIso();
    final cleaned = <
      ({String? id, String clanId, BejelujorClanAcquiredKind acquiredKind})
    >[
      for (final raw in links)
        if (raw.clanId.trim().isNotEmpty)
          (
            id: raw.id,
            clanId: raw.clanId.trim(),
            acquiredKind: raw.acquiredKind,
          ),
    ];

    await _raw.transaction((txn) async {
      final existing = await txn.query(
        'person_clans',
        where: 'tree_id = ? AND person_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId, personId],
        orderBy: 'sort_order ASC, updated_at ASC',
      );
      final byId = <String, Map<String, Object?>>{
        for (final row in existing) row['id']!.toString(): row,
      };
      final keepIds = <String>{};
      final unused = <Map<String, Object?>>[
        for (final row in existing) row,
      ];

      String? takeReuseId(String? preferred) {
        if (preferred != null &&
            preferred.isNotEmpty &&
            byId.containsKey(preferred) &&
            !keepIds.contains(preferred)) {
          unused.removeWhere((r) => r['id']!.toString() == preferred);
          return preferred;
        }
        if (unused.isEmpty) return null;
        final row = unused.removeAt(0);
        return row['id']!.toString();
      }

      for (var i = 0; i < cleaned.length; i++) {
        final item = cleaned[i];
        final kindWire = item.acquiredKind.wire;
        final values = <String, Object?>{
          'clan_id': item.clanId,
          'acquired_kind': kindWire,
          'sort_order': i,
          'updated_at': now,
        };
        final fields = <String, Object?>{
          'person_id': personId,
          'clan_id': item.clanId,
          'acquired_kind': kindWire,
          'sort_order': i,
        };

        final reuseId = takeReuseId(item.id?.trim());
        if (reuseId != null) {
          keepIds.add(reuseId);
          final old = byId[reuseId]!;
          final unchanged =
              (old['clan_id']?.toString() ?? '') == item.clanId &&
              (old['acquired_kind']?.toString() ?? '') == kindWire &&
              ((old['sort_order'] as num?)?.toInt() ?? 0) == i;
          if (unchanged) continue;
          await txn.update(
            'person_clans',
            values,
            where: 'id = ?',
            whereArgs: [reuseId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person_clan',
            entityKey: reuseId,
            action: 'upsert',
            fields: fields,
          );
        } else {
          final id = _newId();
          keepIds.add(id);
          await txn.insert('person_clans', {
            'id': id,
            'tree_id': treeId,
            'person_id': personId,
            ...values,
          });
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person_clan',
            entityKey: id,
            action: 'upsert',
            fields: fields,
          );
        }
      }

      for (final row in existing) {
        final id = row['id']!.toString();
        if (keepIds.contains(id)) continue;
        await txn.update(
          'person_clans',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person_clan',
          entityKey: id,
          action: 'delete',
        );
      }
    });
    await _touchTree(treeId);
  }

  /// Id opsional di-reuse seperti appellation (posisi) atau life-event (id
  /// eksplisit); surplus ditombstone + outbox `person_title`.
  Future<void> replacePersonTitles({
    required String treeId,
    required String personId,
    required List<
      ({
        String? id,
        String title,
        String? grantedBy,
        String? note,
        String? dateText,
        String? dateKind,
        String? dateFrom,
        String? dateTo,
      })
    >
    titles,
  }) async {
    final now = _nowIso();
    final cleaned = <
      ({
        String? id,
        String title,
        String? grantedBy,
        String? note,
        String? dateText,
        String? dateKind,
        String? dateFrom,
        String? dateTo,
      })
    >[];
    for (final raw in titles) {
      final title = raw.title.trim();
      if (title.isEmpty) continue;
      cleaned.add((
        id: raw.id,
        title: title,
        grantedBy: raw.grantedBy?.trim(),
        note: raw.note?.trim(),
        dateText: raw.dateText?.trim(),
        dateKind: raw.dateKind?.trim(),
        dateFrom: raw.dateFrom?.trim(),
        dateTo: raw.dateTo?.trim(),
      ));
    }

    await _raw.transaction((txn) async {
      final existing = await txn.query(
        'person_titles',
        where: 'tree_id = ? AND person_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId, personId],
        orderBy: 'sort_order ASC, updated_at ASC',
      );
      final byId = <String, Map<String, Object?>>{
        for (final row in existing) row['id']!.toString(): row,
      };
      final keepIds = <String>{};
      final unused = <Map<String, Object?>>[
        for (final row in existing) row,
      ];

      String? takeReuseId(String? preferred) {
        if (preferred != null &&
            preferred.isNotEmpty &&
            byId.containsKey(preferred) &&
            !keepIds.contains(preferred)) {
          unused.removeWhere((r) => r['id']!.toString() == preferred);
          return preferred;
        }
        if (unused.isEmpty) return null;
        final row = unused.removeAt(0);
        return row['id']!.toString();
      }

      for (var i = 0; i < cleaned.length; i++) {
        final item = cleaned[i];
        final granted = (item.grantedBy == null || item.grantedBy!.isEmpty)
            ? null
            : item.grantedBy;
        final note = (item.note == null || item.note!.isEmpty)
            ? null
            : item.note;
        final dateText = (item.dateText == null || item.dateText!.isEmpty)
            ? null
            : item.dateText;
        final dateKind = (item.dateKind == null || item.dateKind!.isEmpty)
            ? null
            : item.dateKind;
        final dateFrom = (item.dateFrom == null || item.dateFrom!.isEmpty)
            ? null
            : item.dateFrom;
        final dateTo = (item.dateTo == null || item.dateTo!.isEmpty)
            ? null
            : item.dateTo;
        final values = <String, Object?>{
          'title': item.title,
          'granted_by': granted,
          'note': note,
          'sort_order': i,
          'date_text': dateText,
          'date_kind': dateKind,
          'date_from': dateFrom,
          'date_to': dateTo,
          'updated_at': now,
        };
        final fields = <String, Object?>{
          'person_id': personId,
          'title': item.title,
          'granted_by': granted,
          'note': note,
          'sort_order': i,
          'date_text': dateText,
          'date_kind': dateKind,
          'date_from': dateFrom,
          'date_to': dateTo,
        };

        final reuseId = takeReuseId(item.id?.trim());
        if (reuseId != null) {
          keepIds.add(reuseId);
          final old = byId[reuseId]!;
          final unchanged =
              (old['title']?.toString() ?? '') == item.title &&
              (old['granted_by']?.toString() ?? '') == (granted ?? '') &&
              (old['note']?.toString() ?? '') == (note ?? '') &&
              ((old['sort_order'] as num?)?.toInt() ?? 0) == i &&
              (old['date_text']?.toString() ?? '') == (dateText ?? '') &&
              (old['date_kind']?.toString() ?? '') == (dateKind ?? '') &&
              (old['date_from']?.toString() ?? '') == (dateFrom ?? '') &&
              (old['date_to']?.toString() ?? '') == (dateTo ?? '');
          if (unchanged) continue;
          await txn.update(
            'person_titles',
            values,
            where: 'id = ?',
            whereArgs: [reuseId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person_title',
            entityKey: reuseId,
            action: 'upsert',
            fields: fields,
          );
        } else {
          final id = _newId();
          keepIds.add(id);
          await txn.insert('person_titles', {
            'id': id,
            'tree_id': treeId,
            'person_id': personId,
            ...values,
          });
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person_title',
            entityKey: id,
            action: 'upsert',
            fields: fields,
          );
        }
      }

      for (final row in existing) {
        final id = row['id']!.toString();
        if (keepIds.contains(id)) continue;
        await txn.update(
          'person_titles',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person_title',
          entityKey: id,
          action: 'delete',
        );
      }
    });
    await _touchTree(treeId);
  }

  Future<String?> getPrimaryPhotoPath(String personId) async {
    final rows = await _raw.query(
      'media',
      columns: ['local_path'],
      where: 'person_id = ? AND is_primary = 1 AND deleted_at IS NULL',
      whereArgs: [personId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final path = rows.first['local_path']?.toString();
    if (path == null || path.isEmpty) return null;
    if (!await File(path).exists()) return null;
    return path;
  }

  /// Tambah foto ke album orang (JPEG/WebP max 1024px q90). Foto pertama
  /// otomatis jadi utama; [setPrimary] menjadikan foto baru sebagai avatar.
  /// Mengembalikan id media (untuk unggah Cloudinary).
  Future<String> addPersonPhoto({
    required String treeId,
    required String personId,
    required File source,
    bool setPrimary = false,
  }) async {
    final person = await _getPerson(personId);
    if (person == null || person.treeId != treeId) {
      throw StateError('orang tidak ada di tree ini');
    }

    final side = BejelujorMediaStorage.primaryPhotoMaxSide.toDouble();
    final compressed = await compressImageForUpload(
      source,
      maxWidth: side,
      maxHeight: side,
      quality: BejelujorMediaStorage.uploadJpegQuality,
    );
    final ext =
        compressed.path.toLowerCase().endsWith('.jpg') ||
            compressed.path.toLowerCase().endsWith('.jpeg')
        ? 'jpg'
        : 'webp';
    final mime = ext == 'jpg' ? 'image/jpeg' : 'image/webp';
    final mediaId = _newId();
    final dest = await BejelujorMediaStorage.primaryPhotoFile(
      treeId: treeId,
      personId: personId,
      mediaId: mediaId,
      extension: ext,
    );

    await dest.parent.create(recursive: true);
    await compressed.copy(dest.path);
    final sizeBytes = await dest.length();

    final now = _nowIso();

    try {
      await _raw.transaction((txn) async {
        final primaryRows = await txn.query(
          'media',
          columns: ['id'],
          where: 'person_id = ? AND is_primary = 1 AND deleted_at IS NULL',
          whereArgs: [personId],
          limit: 1,
        );
        final makePrimary = setPrimary || primaryRows.isEmpty;
        final maxRows = await txn.rawQuery(
          'SELECT COALESCE(MAX(sort_order), -1) AS m FROM media WHERE person_id = ? AND deleted_at IS NULL',
          [personId],
        );
        final nextOrder = ((maxRows.first['m'] as num?)?.toInt() ?? -1) + 1;

        if (makePrimary) {
          await txn.update(
            'media',
            {'is_primary': 0},
            where: 'person_id = ?',
            whereArgs: [personId],
          );
        }
        await txn.insert('media', {
          'id': mediaId,
          'tree_id': treeId,
          'person_id': personId,
          'local_path': dest.path,
          'mime': mime,
          'sort_order': nextOrder,
          'is_primary': makePrimary ? 1 : 0,
          'kind': BejelujorMediaKind.image.wire,
          'upload_state': BejelujorMediaUploadState.local.wire,
          'size_bytes': sizeBytes,
          'created_at': now,
          'updated_at': now,
        });
      });
    } catch (e) {
      await BejelujorMediaStorage.deleteFileIfExists(dest.path);
      rethrow;
    }

    await _touchTree(treeId);
    return mediaId;
  }

  Future<void> markMediaUploading({
    required String treeId,
    required String mediaId,
  }) async {
    await _raw.update(
      'media',
      {
        'upload_state': BejelujorMediaUploadState.uploading.wire,
        'updated_at': _nowIso(),
      },
      where: 'id = ? AND tree_id = ?',
      whereArgs: [mediaId, treeId],
    );
  }

  Future<void> markMediaUploaded({
    required String treeId,
    required String mediaId,
    required String publicId,
    int? width,
    int? height,
    int? sizeBytes,
  }) async {
    await _raw.update(
      'media',
      {
        'upload_state': BejelujorMediaUploadState.uploaded.wire,
        'remote_url': publicId,
        'width': ?width,
        'height': ?height,
        'size_bytes': ?sizeBytes,
        'updated_at': _nowIso(),
      },
      where: 'id = ? AND tree_id = ?',
      whereArgs: [mediaId, treeId],
    );
    await _touchTree(treeId);
  }

  Future<void> markMediaUploadFailed({
    required String treeId,
    required String mediaId,
  }) async {
    await _raw.update(
      'media',
      {
        'upload_state': BejelujorMediaUploadState.failed.wire,
        'updated_at': _nowIso(),
      },
      where: 'id = ? AND tree_id = ?',
      whereArgs: [mediaId, treeId],
    );
  }

  /// Semua media tree (file lokal yang masih ada), terbaru dulu.
  Future<List<BejelujorMedia>> listTreeMedia(String treeId) async {
    final rows = await _raw.query(
      'media',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
      orderBy: 'created_at DESC, sort_order ASC',
    );
    final out = <BejelujorMedia>[];
    for (final row in rows) {
      final media = _mediaFromRow(row);
      if (await File(media.localPath).exists()) out.add(media);
    }
    return out;
  }

  Future<BejelujorMedia?> getMedia({
    required String treeId,
    required String mediaId,
  }) async {
    final rows = await _raw.query(
      'media',
      where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
      whereArgs: [mediaId, treeId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _mediaFromRow(rows.first);
  }

  /// Album foto satu orang, urut tambah. File yang hilang disembunyikan.
  Future<List<BejelujorMedia>> listPersonMedia({
    required String treeId,
    required String personId,
  }) async {
    final rows = await _raw.query(
      'media',
      where: 'tree_id = ? AND person_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId, personId],
      orderBy: 'sort_order ASC, created_at ASC',
    );
    final out = <BejelujorMedia>[];
    for (final row in rows) {
      final media = _mediaFromRow(row);
      if (await File(media.localPath).exists()) out.add(media);
    }
    return out;
  }

  /// Perbarui metadata galeri (caption, tanggal ambil, tempat, sumber).
  /// Field null = kosongkan kolom; tidak menyentuh file/local_path.
  Future<void> updateMediaMeta({
    required String treeId,
    required String mediaId,
    String? caption,
    String? takenAt,
    BejelujorDateKind? takenKind,
    String? placeText,
    String? source,
  }) async {
    final rows = await _raw.query(
      'media',
      columns: ['id'],
      where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
      whereArgs: [mediaId, treeId],
      limit: 1,
    );
    if (rows.isEmpty) throw StateError('media tidak ada');

    String? trimOrNull(String? raw) {
      final t = raw?.trim();
      if (t == null || t.isEmpty) return null;
      return t;
    }

    await _raw.update(
      'media',
      {
        'caption': trimOrNull(caption),
        'taken_at': trimOrNull(takenAt),
        'taken_kind': takenKind?.wire,
        'place_text': trimOrNull(placeText),
        'source': trimOrNull(source),
        'updated_at': _nowIso(),
      },
      where: 'id = ?',
      whereArgs: [mediaId],
    );
    await _touchTree(treeId);
  }

  Future<List<BejelujorMediaTag>> listMediaTags({
    required String treeId,
    required String mediaId,
  }) async {
    final rows = await _raw.query(
      'media_tags',
      where: 'tree_id = ? AND media_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId, mediaId],
      orderBy: 'sort_order ASC, updated_at ASC',
    );
    return rows.map(_mediaTagFromRow).toList();
  }

  /// Ganti daftar orang yang ada di foto. [personIds] unik, urut append.
  /// Bbox dipertahankan bila orang yang sama masih ada; orang baru tanpa bbox.
  Future<void> replaceMediaTags({
    required String treeId,
    required String mediaId,
    required List<String> personIds,
  }) async {
    final mediaRows = await _raw.query(
      'media',
      columns: ['id'],
      where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
      whereArgs: [mediaId, treeId],
      limit: 1,
    );
    if (mediaRows.isEmpty) throw StateError('media tidak ada');

    final seen = <String>{};
    final ordered = <String>[];
    for (final raw in personIds) {
      final id = raw.trim();
      if (id.isEmpty || !seen.add(id)) continue;
      ordered.add(id);
    }

    final now = _nowIso();
    await _raw.transaction((txn) async {
      final existing = await txn.query(
        'media_tags',
        where: 'tree_id = ? AND media_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId, mediaId],
        orderBy: 'sort_order ASC, updated_at ASC',
      );
      final byPerson = <String, Map<String, Object?>>{
        for (final row in existing) row['person_id']!.toString(): row,
      };

      for (var i = 0; i < ordered.length; i++) {
        final personId = ordered[i];
        final prev = byPerson.remove(personId);
        if (prev != null) {
          final oldOrder = (prev['sort_order'] as num?)?.toInt() ?? 0;
          if (oldOrder == i) continue;
          await txn.update(
            'media_tags',
            {'sort_order': i, 'updated_at': now},
            where: 'id = ?',
            whereArgs: [prev['id']],
          );
          continue;
        }
        await txn.insert('media_tags', {
          'id': _newId(),
          'tree_id': treeId,
          'media_id': mediaId,
          'person_id': personId,
          'sort_order': i,
          'updated_at': now,
        });
      }

      for (final leftover in byPerson.values) {
        await txn.update(
          'media_tags',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [leftover['id']],
        );
      }
    });
    await _touchTree(treeId);
  }

  /// Jadikan [mediaId] avatar kartu. Foto lain tetap di album.
  Future<void> setPersonPhotoPrimary({
    required String treeId,
    required String personId,
    required String mediaId,
  }) async {
    await _raw.transaction((txn) async {
      final rows = await txn.query(
        'media',
        columns: ['id'],
        where:
            'id = ? AND person_id = ? AND tree_id = ? AND deleted_at IS NULL',
        whereArgs: [mediaId, personId, treeId],
        limit: 1,
      );
      if (rows.isEmpty) throw StateError('foto tidak ada');
      await txn.update(
        'media',
        {'is_primary': 0},
        where: 'person_id = ?',
        whereArgs: [personId],
      );
      await txn.update(
        'media',
        {'is_primary': 1, 'updated_at': _nowIso()},
        where: 'id = ?',
        whereArgs: [mediaId],
      );
    });
    await _touchTree(treeId);
  }

  /// Hapus satu foto dari album. Jika itu avatar, foto terbaru yang tersisa
  /// naik jadi avatar.
  Future<void> deletePersonPhoto({
    required String treeId,
    required String personId,
    required String mediaId,
  }) async {
    final rows = await _raw.query(
      'media',
      where: 'id = ? AND person_id = ? AND tree_id = ? AND deleted_at IS NULL',
      whereArgs: [mediaId, personId, treeId],
      limit: 1,
    );
    if (rows.isEmpty) throw StateError('foto tidak ada');
    final removed = _mediaFromRow(rows.first);

    final now = _nowIso();
    await _raw.transaction((txn) async {
      await txn.update(
        'media_tags',
        {'deleted_at': now, 'updated_at': now},
        where: 'media_id = ? AND deleted_at IS NULL',
        whereArgs: [mediaId],
      );
      await txn.delete('media', where: 'id = ?', whereArgs: [mediaId]);
      if (!removed.isPrimary) return;
      final next = await txn.query(
        'media',
        columns: ['id'],
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [personId],
        orderBy: 'sort_order DESC, created_at DESC',
        limit: 1,
      );
      if (next.isNotEmpty) {
        await txn.update(
          'media',
          {'is_primary': 1, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [next.first['id']],
        );
      }
    });
    await BejelujorMediaStorage.deleteFileIfExists(removed.localPath);
    await _touchTree(treeId);
  }

  /// Set lokal saja (server-managed via REST). Tidak enqueue sync op.
  Future<void> setPersonLinkedUserId({
    required String treeId,
    required String personId,
    required String? linkedUserId,
  }) async {
    final now = _nowIso();
    await _raw.update(
      'persons',
      {
        'linked_user_id': linkedUserId,
        'updated_at': now,
      },
      where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
      whereArgs: [personId, treeId],
    );
    await _touchTree(treeId);
  }

  /// Ikuti bump rev dari REST link/unlink supaya pull berikutnya tidak mundur.
  Future<void> setRemoteRev(String treeId, int rev) async {
    await _raw.update(
      'trees',
      {'remote_rev': rev, 'updated_at': _nowIso()},
      where: 'id = ?',
      whereArgs: [treeId],
    );
  }

  Future<BejelujorPerson> upsertPerson(BejelujorPerson person) async {
    final now = _nowIso();
    final values = <String, Object?>{
      'name': person.name,
      'given': person.given,
      'surname': person.surname,
      'prefix': person.prefix,
      'suffix': person.suffix,
      'nickname': person.nickname,
      'sex': person.sex.wire,
      'is_living': person.isLiving == null ? null : (person.isLiving! ? 1 : 0),
      'notes': person.notes,
      'layout_dx': person.layoutDx,
      'layout_dy': person.layoutDy,
      'updated_at': now,
    };
    // Jangan INSERT OR REPLACE: itu menghapus baris lama, lalu ON DELETE
    // CASCADE ikut menghapus foto, event, dan link anak.
    await _raw.transaction((txn) async {
      final updated = await txn.update(
        'persons',
        values,
        where: 'id = ?',
        whereArgs: [person.id],
      );
      if (updated == 0) {
        await txn.insert('persons', {
          'id': person.id,
          'tree_id': person.treeId,
          ...values,
        });
      }
      await _enqueue(
        txn,
        treeId: person.treeId,
        entity: 'person',
        entityKey: person.id,
        action: 'upsert',
        fields: {
          'name': person.name,
          'given': person.given,
          'surname': person.surname,
          'prefix': person.prefix,
          'suffix': person.suffix,
          'nickname': person.nickname,
          'sex': person.sex.wire,
          'is_living': values['is_living'],
          'notes': person.notes,
        },
      );
    });
    await _touchTree(person.treeId);
    return person.copyWithUpdated(now);
  }

  Future<void> deletePerson(String treeId, String personId) async {
    final mediaPaths = await _mediaPathsForPerson(personId);
    await _raw.transaction((txn) async {
      // Server tidak cascade: setiap baris yang ikut hilang dikirim sebagai op.
      final events = await txn.query(
        'events',
        columns: ['id'],
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [personId],
      );
      for (final ev in events) {
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'event',
          entityKey: ev['id']!.toString(),
          action: 'delete',
        );
      }
      final links = await txn.query(
        'family_children',
        columns: ['family_id'],
        where: 'person_id = ?',
        whereArgs: [personId],
      );
      for (final link in links) {
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family_child',
          entityKey: '${link['family_id']}|$personId',
          action: 'delete',
        );
      }
      await txn.delete('events', where: 'person_id = ?', whereArgs: [personId]);
      await txn.delete(
        'person_contacts',
        where: 'person_id = ?',
        whereArgs: [personId],
      );
      // Gelar adat: tombstone + outbox delete (pola appellation surplus).
      final titles = await txn.query(
        'person_titles',
        columns: ['id'],
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [personId],
      );
      final titleNow = _nowIso();
      for (final row in titles) {
        final id = row['id']!.toString();
        await txn.update(
          'person_titles',
          {'deleted_at': titleNow, 'updated_at': titleNow},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person_title',
          entityKey: id,
          action: 'delete',
        );
      }
      // Marga: tombstone link saja; katalog clan tetap.
      final personClans = await txn.query(
        'person_clans',
        columns: ['id'],
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [personId],
      );
      for (final row in personClans) {
        final id = row['id']!.toString();
        await txn.update(
          'person_clans',
          {'deleted_at': titleNow, 'updated_at': titleNow},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person_clan',
          entityKey: id,
          action: 'delete',
        );
      }
      await txn.delete('media', where: 'person_id = ?', whereArgs: [personId]);
      await txn.delete(
        'family_children',
        where: 'person_id = ?',
        whereArgs: [personId],
      );
      final families = await txn.query(
        'families',
        where: 'tree_id = ? AND (partner1_id = ? OR partner2_id = ?) AND deleted_at IS NULL',
        whereArgs: [treeId, personId, personId],
      );
      for (final fam in families) {
        final famId = fam['id']!.toString();
        final p1 = fam['partner1_id']?.toString();
        final p2 = fam['partner2_id']?.toString();
        if (p1 == personId) {
          await txn.update(
            'families',
            {'partner1_id': null, 'updated_at': _nowIso()},
            where: 'id = ?',
            whereArgs: [famId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'family',
            entityKey: famId,
            action: 'upsert',
            fields: {'partner1_id': null},
          );
        }
        if (p2 == personId) {
          await txn.update(
            'families',
            {'partner2_id': null, 'updated_at': _nowIso()},
            where: 'id = ?',
            whereArgs: [famId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'family',
            entityKey: famId,
            action: 'upsert',
            fields: {'partner2_id': null},
          );
        }
      }
      await txn.delete('persons', where: 'id = ?', whereArgs: [personId]);
      await _enqueue(
        txn,
        treeId: treeId,
        entity: 'person',
        entityKey: personId,
        action: 'delete',
      );
    });
    for (final path in mediaPaths) {
      await BejelujorMediaStorage.deleteFileIfExists(path);
    }
    await BejelujorMediaStorage.deletePersonMediaDir(
      treeId: treeId,
      personId: personId,
    );
    final tree = await getTree(treeId);
    if (tree?.focalPersonId == personId) {
      final remaining = await _listPersons(treeId);
      await _raw.update(
        'trees',
        {
          'focal_person_id': remaining.isNotEmpty ? remaining.first.id : null,
          'updated_at': _nowIso(),
        },
        where: 'id = ?',
        whereArgs: [treeId],
      );
    }
    await _touchTree(treeId);
  }

  /// Hapus orang + semua keturunan (cabang di bawah) di tree ini.
  Future<void> deletePersonWithDescendants(
    String treeId,
    String personId,
  ) async {
    final snapshot = await loadGraph(treeId);
    final parentToChildren = bejelujorParentToChildren(
      snapshot.families,
      snapshot.children,
    );
    final descendants = bejelujorDescendants(personId, parentToChildren);
    final pending = {...descendants};

    while (pending.isNotEmpty) {
      final leaves = pending.where((id) {
        final kids = parentToChildren[id] ?? const <String>[];
        return !kids.any(pending.contains);
      }).toList();
      for (final id in leaves) {
        await deletePerson(treeId, id);
        pending.remove(id);
      }
    }
    await deletePerson(treeId, personId);
  }

  /// Gabung [discardId] ke [keepId]: field keep dari [fields], retarget relasi,
  /// lalu hapus discard. Outbox online ikut (reversible via history setelah push).
  Future<void> mergePersons({
    required String treeId,
    required String keepId,
    required String discardId,
    Map<String, Object?>? fields,
  }) async {
    if (keepId == discardId) {
      throw ArgumentError('keep dan discard harus beda orang');
    }
    final now = _nowIso();
    await _raw.transaction((txn) async {
      final keepRows = await txn.query(
        'persons',
        where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
        whereArgs: [keepId, treeId],
        limit: 1,
      );
      final discardRows = await txn.query(
        'persons',
        where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId, treeId],
        limit: 1,
      );
      if (keepRows.isEmpty || discardRows.isEmpty) {
        throw StateError('orang keep/discard tidak ada di tree ini');
      }

      if (fields != null && fields.isNotEmpty) {
        final allowed = <String>{
          'name',
          'given',
          'surname',
          'prefix',
          'suffix',
          'nickname',
          'sex',
          'is_living',
          'notes',
        };
        final values = <String, Object?>{
          for (final e in fields.entries)
            if (allowed.contains(e.key)) e.key: e.value,
          'updated_at': now,
        };
        if (values.length > 1) {
          await txn.update(
            'persons',
            values,
            where: 'id = ?',
            whereArgs: [keepId],
          );
          final enqueueFields = Map<String, Object?>.from(values)
            ..remove('updated_at');
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person',
            entityKey: keepId,
            action: 'upsert',
            fields: enqueueFields,
          );
        }
      }

      // family_children: pindah ke keep, skip bila keep sudah anak family itu.
      final childLinks = await txn.query(
        'family_children',
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId],
      );
      for (final link in childLinks) {
        final famId = link['family_id']!.toString();
        final pedigree = link['pedigree']?.toString() ?? 'birth';
        final sortOrder = (link['sort_order'] as num?)?.toInt() ?? 0;
        final keepLink = await txn.query(
          'family_children',
          where: 'family_id = ? AND person_id = ? AND deleted_at IS NULL',
          whereArgs: [famId, keepId],
          limit: 1,
        );
        await txn.delete(
          'family_children',
          where: 'family_id = ? AND person_id = ?',
          whereArgs: [famId, discardId],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family_child',
          entityKey: '$famId|$discardId',
          action: 'delete',
        );
        if (keepLink.isEmpty) {
          await txn.insert('family_children', {
            'family_id': famId,
            'person_id': keepId,
            'pedigree': pedigree,
            'sort_order': sortOrder,
          });
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'family_child',
            entityKey: '$famId|$keepId',
            action: 'upsert',
            fields: {'pedigree': pedigree, 'sort_order': sortOrder},
          );
        }
      }

      // families: partner slot discard → keep (hindari A menikah A).
      final families = await txn.query(
        'families',
        where:
            'tree_id = ? AND (partner1_id = ? OR partner2_id = ?) AND deleted_at IS NULL',
        whereArgs: [treeId, discardId, discardId],
      );
      for (final fam in families) {
        final famId = fam['id']!.toString();
        var p1 = fam['partner1_id']?.toString();
        var p2 = fam['partner2_id']?.toString();
        final fieldsFam = <String, Object?>{};
        if (p1 == discardId) {
          p1 = (p2 == keepId) ? null : keepId;
          fieldsFam['partner1_id'] = p1;
        }
        if (p2 == discardId) {
          p2 = (p1 == keepId) ? null : keepId;
          fieldsFam['partner2_id'] = p2;
        }
        if (fieldsFam.isEmpty) continue;
        await txn.update(
          'families',
          {...fieldsFam, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [famId],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family',
          entityKey: famId,
          action: 'upsert',
          fields: fieldsFam,
        );
      }

      // events: retarget; tipe sama di keep → hapus milik discard.
      final events = await txn.query(
        'events',
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId],
      );
      for (final ev in events) {
        final evId = ev['id']!.toString();
        final type = ev['type']?.toString() ?? '';
        final keepEv = type.isEmpty
            ? const <Map<String, Object?>>[]
            : await txn.query(
                'events',
                where:
                    'tree_id = ? AND person_id = ? AND type = ? AND deleted_at IS NULL',
                whereArgs: [treeId, keepId, type],
                limit: 1,
              );
        // Singleton GEDCOM: birt/deat/marr. Life events (grad/occu/even) multi.
        final singleton =
            type == 'birt' || type == 'deat' || type == 'marr';
        if (singleton && keepEv.isNotEmpty) {
          await txn.delete('events', where: 'id = ?', whereArgs: [evId]);
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'event',
            entityKey: evId,
            action: 'delete',
          );
        } else {
          await txn.update(
            'events',
            {'person_id': keepId, 'updated_at': now},
            where: 'id = ?',
            whereArgs: [evId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'event',
            entityKey: evId,
            action: 'upsert',
            fields: {
              'person_id': keepId,
              'type': type,
              'title': ev['title'],
              'date_text': ev['date_text'],
              'date_kind': ev['date_kind'],
              'date_from': ev['date_from'],
              'date_to': ev['date_to'],
              'place': ev['place'],
            },
          );
        }
      }

      // media + contacts: lokal (belum entity outbox).
      await txn.update(
        'media',
        {'person_id': keepId, 'updated_at': now},
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId],
      );
      await txn.update(
        'person_contacts',
        {'person_id': keepId, 'updated_at': now},
        where: 'person_id = ?',
        whereArgs: [discardId],
      );

      final appellations = await txn.query(
        'person_appellations',
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId],
      );
      for (final row in appellations) {
        final id = row['id']!.toString();
        await txn.update(
          'person_appellations',
          {'person_id': keepId, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'appellation',
          entityKey: id,
          action: 'upsert',
          fields: {
            'person_id': keepId,
            'value': row['value'],
            'sort_order': row['sort_order'],
          },
        );
      }

      final titles = await txn.query(
        'person_titles',
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId],
      );
      for (final row in titles) {
        final id = row['id']!.toString();
        await txn.update(
          'person_titles',
          {'person_id': keepId, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person_title',
          entityKey: id,
          action: 'upsert',
          fields: {
            'person_id': keepId,
            'title': row['title'],
            'granted_by': row['granted_by'],
            'note': row['note'],
            'sort_order': row['sort_order'],
            'date_text': row['date_text'],
            'date_kind': row['date_kind'],
            'date_from': row['date_from'],
            'date_to': row['date_to'],
          },
        );
      }

      final personClans = await txn.query(
        'person_clans',
        where: 'person_id = ? AND deleted_at IS NULL',
        whereArgs: [discardId],
      );
      for (final row in personClans) {
        final id = row['id']!.toString();
        await txn.update(
          'person_clans',
          {'person_id': keepId, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person_clan',
          entityKey: id,
          action: 'upsert',
          fields: {
            'person_id': keepId,
            'clan_id': row['clan_id'],
            'acquired_kind': row['acquired_kind'],
            'sort_order': row['sort_order'],
          },
        );
      }

      await txn.delete('persons', where: 'id = ?', whereArgs: [discardId]);
      await _enqueue(
        txn,
        treeId: treeId,
        entity: 'person',
        entityKey: discardId,
        action: 'delete',
      );
    });

    final tree = await getTree(treeId);
    if (tree?.focalPersonId == discardId) {
      await _raw.update(
        'trees',
        {'focal_person_id': keepId, 'updated_at': _nowIso()},
        where: 'id = ?',
        whereArgs: [treeId],
      );
    }
    await _touchTree(treeId);
  }

  /// Simpan / pakai ulang tempat dari hasil Nominatim (dedupe OSM per tree).
  Future<BejelujorPlace> upsertPlaceFromHit({
    required String treeId,
    required BejelujorNominatimHit hit,
  }) async {
    final now = _nowIso();
    final osmType = hit.osmType?.trim();
    final osmId = hit.osmId?.trim();
    if (osmType != null &&
        osmType.isNotEmpty &&
        osmId != null &&
        osmId.isNotEmpty) {
      final existing = await _raw.query(
        'places',
        where:
            'tree_id = ? AND osm_type = ? AND osm_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId, osmType, osmId],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        final id = existing.first['id']!.toString();
        await _raw.update(
          'places',
          {
            'display_name': hit.displayName,
            'short_label': hit.shortLabel,
            'lat': hit.lat,
            'lng': hit.lng,
            'country_code': hit.countryCode,
            'admin1': hit.admin1,
            'admin2': hit.admin2,
            'updated_at': now,
          },
          where: 'id = ?',
          whereArgs: [id],
        );
        await _touchTree(treeId);
        return (await getPlace(id))!;
      }
    }

    final id = _newId();
    await _raw.insert('places', {
      'id': id,
      'tree_id': treeId,
      'display_name': hit.displayName,
      'short_label': hit.shortLabel,
      'lat': hit.lat,
      'lng': hit.lng,
      'country_code': hit.countryCode,
      'admin1': hit.admin1,
      'admin2': hit.admin2,
      'osm_type': osmType,
      'osm_id': osmId,
      'created_at': now,
      'updated_at': now,
    });
    await _touchTree(treeId);
    return (await getPlace(id))!;
  }

  Future<BejelujorPlace?> getPlace(String placeId) async {
    final rows = await _raw.query(
      'places',
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [placeId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _placeFromRow(rows.first);
  }

  Future<void> upsertPersonEvent({
    required String treeId,
    required String personId,
    required BejelujorEventType type,
    String? dateText,
    String? dateKind,
    String? dateFrom,
    String? dateTo,
    String? place,
    String? placeId,
  }) async {
    final date = dateText?.trim();
    final kind = dateKind?.trim();
    final from = dateFrom?.trim();
    final to = dateTo?.trim();
    final plac = place?.trim();
    final pid = placeId?.trim();
    final hasData =
        (date != null && date.isNotEmpty) ||
        (from != null && from.isNotEmpty) ||
        (to != null && to.isNotEmpty) ||
        (plac != null && plac.isNotEmpty) ||
        (pid != null && pid.isNotEmpty);

    final existing = await _raw.query(
      'events',
      where:
          'tree_id = ? AND person_id = ? AND type = ? AND deleted_at IS NULL',
      whereArgs: [treeId, personId, type.wire],
      limit: 1,
    );

    final now = _nowIso();
    if (!hasData) {
      if (existing.isNotEmpty) {
        final id = existing.first['id']!.toString();
        await _raw.transaction((txn) async {
          await txn.delete('events', where: 'id = ?', whereArgs: [id]);
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'event',
            entityKey: id,
            action: 'delete',
          );
        });
      }
      await _touchTree(treeId);
      return;
    }

    final eventValues = <String, Object?>{
      'date_text': date,
      'date_kind': kind,
      'date_from': from,
      'date_to': to,
      'place': plac,
      'place_id': pid,
      'updated_at': now,
    };
    // Sync wire: teks `place` saja dulu; `place_id` lokal sampai bj_places live.
    final eventFields = <String, Object?>{
      'date_text': date,
      'date_kind': kind,
      'date_from': from,
      'date_to': to,
      'place': plac,
    };

    if (existing.isNotEmpty) {
      final id = existing.first['id']!.toString();
      await _raw.transaction((txn) async {
        await txn.update(
          'events',
          eventValues,
          where: 'id = ?',
          whereArgs: [id],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'event',
          entityKey: id,
          action: 'upsert',
          fields: eventFields,
        );
      });
    } else {
      final id = _newId();
      await _raw.transaction((txn) async {
        await txn.insert('events', {
          'id': id,
          'tree_id': treeId,
          'person_id': personId,
          'type': type.wire,
          ...eventValues,
        });
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'event',
          entityKey: id,
          action: 'upsert',
          fields: {
            'person_id': personId,
            'type': type.wire,
            ...eventFields,
          },
        );
      });
    }
    await _touchTree(treeId);
  }

  /// Draft peristiwa hidup (GRAD/OCCU/EVEN) untuk [replacePersonLifeEvents].
  ///
  /// [id] null = baris baru. [type] wajib life-event. [title] wajib bila `even`.
  static const lifeEventTitleMax = 80;

  Future<void> replacePersonLifeEvents({
    required String treeId,
    required String personId,
    required List<
      ({
        String? id,
        BejelujorEventType type,
        String? title,
        String? dateText,
        String? dateKind,
        String? dateFrom,
        String? dateTo,
        String? place,
        String? placeId,
      })
    >
    items,
  }) async {
    for (final item in items) {
      if (!item.type.isLifeEvent) {
        throw ArgumentError('type bukan life event: ${item.type.wire}');
      }
      final title = item.title?.trim();
      if (item.type == BejelujorEventType.even &&
          (title == null || title.isEmpty)) {
        throw ArgumentError('EVEN wajib punya title (GEDCOM TYPE)');
      }
      if (title != null && title.length > lifeEventTitleMax) {
        throw ArgumentError('title maks $lifeEventTitleMax karakter');
      }
    }

    final existing = await _raw.query(
      'events',
      where:
          'tree_id = ? AND person_id = ? AND type IN (?, ?, ?) AND deleted_at IS NULL',
      whereArgs: [
        treeId,
        personId,
        BejelujorEventType.graduation.wire,
        BejelujorEventType.occupation.wire,
        BejelujorEventType.even.wire,
      ],
    );
    final keepIds = <String>{
      for (final item in items)
        if (item.id != null && item.id!.isNotEmpty) item.id!,
    };
    final now = _nowIso();

    await _raw.transaction((txn) async {
      for (final row in existing) {
        final id = row['id']!.toString();
        if (keepIds.contains(id)) continue;
        await txn.delete('events', where: 'id = ?', whereArgs: [id]);
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'event',
          entityKey: id,
          action: 'delete',
        );
      }

      for (final item in items) {
        final title = item.title?.trim();
        final date = item.dateText?.trim();
        final kind = item.dateKind?.trim();
        final from = item.dateFrom?.trim();
        final to = item.dateTo?.trim();
        final plac = item.place?.trim();
        final pid = item.placeId?.trim();
        final values = <String, Object?>{
          'type': item.type.wire,
          'title': (title == null || title.isEmpty) ? null : title,
          'date_text': (date == null || date.isEmpty) ? null : date,
          'date_kind': (kind == null || kind.isEmpty) ? null : kind,
          'date_from': (from == null || from.isEmpty) ? null : from,
          'date_to': (to == null || to.isEmpty) ? null : to,
          'place': (plac == null || plac.isEmpty) ? null : plac,
          'place_id': (pid == null || pid.isEmpty) ? null : pid,
          'updated_at': now,
        };
        final fields = <String, Object?>{
          'person_id': personId,
          'type': item.type.wire,
          'title': values['title'],
          'date_text': values['date_text'],
          'date_kind': values['date_kind'],
          'date_from': values['date_from'],
          'date_to': values['date_to'],
          'place': values['place'],
        };

        final existingId = item.id?.trim();
        if (existingId != null && existingId.isNotEmpty) {
          await txn.update(
            'events',
            values,
            where: 'id = ? AND tree_id = ?',
            whereArgs: [existingId, treeId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'event',
            entityKey: existingId,
            action: 'upsert',
            fields: fields,
          );
        } else {
          final id = _newId();
          await txn.insert('events', {
            'id': id,
            'tree_id': treeId,
            'person_id': personId,
            ...values,
          });
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'event',
            entityKey: id,
            action: 'upsert',
            fields: fields,
          );
        }
      }
    });
    await _touchTree(treeId);
  }

  Future<void> saveTreeViewport(
    String treeId, {
    required double scale,
    required double dx,
    required double dy,
  }) async {
    await _raw.update(
      'trees',
      {
        'viewport_scale': scale,
        'viewport_dx': dx,
        'viewport_dy': dy,
        'updated_at': _nowIso(),
      },
      where: 'id = ?',
      whereArgs: [treeId],
    );
  }

  /// [createdUnknownParent] true bila saudara tanpa ortu memicu parent
  /// placeholder "Tidak diketahui" (mobile#467).
  Future<({BejelujorPerson person, bool createdUnknownParent})> addRelation({
    required String treeId,
    required String fromPersonId,
    required BejelujorRelationRole role,
    String? newPersonName,
    BejelujorSex? newPersonSex,
    String? existingPersonId,
    String? coParentId,
  }) async {
    final graph = await loadGraph(treeId);
    final from = graph.personById(fromPersonId);
    if (from == null) throw StateError('orang sumber tidak ada');

    final isSpouseRole = switch (role) {
      BejelujorRelationRole.spouse ||
      BejelujorRelationRole.husband ||
      BejelujorRelationRole.wife => true,
      _ => false,
    };
    final isChildRole = switch (role) {
      BejelujorRelationRole.son ||
      BejelujorRelationRole.daughter ||
      BejelujorRelationRole.child => true,
      _ => false,
    };
    final isSiblingRole = switch (role) {
      BejelujorRelationRole.brother || BejelujorRelationRole.sister => true,
      _ => false,
    };
    final isParentRole = switch (role) {
      BejelujorRelationRole.father ||
      BejelujorRelationRole.mother ||
      BejelujorRelationRole.parent => true,
      _ => false,
    };

    final resolvedSex = resolveSexForNewRelation(
      role: role,
      chosenSex: newPersonSex,
    );

    final targetId = existingPersonId ?? _newId();
    final now = _nowIso();
    var createdUnknownParent = false;

    await _raw.transaction((txn) async {
      if (existingPersonId == null) {
        await txn.insert('persons', {
          'id': targetId,
          'tree_id': treeId,
          'name': newPersonName?.trim(),
          'sex': resolvedSex.wire,
          'updated_at': now,
        });
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'person',
          entityKey: targetId,
          action: 'upsert',
          fields: {'name': newPersonName?.trim(), 'sex': resolvedSex.wire},
        );
      } else {
        final rows = await txn.query(
          'persons',
          where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
          whereArgs: [existingPersonId, treeId],
          limit: 1,
        );
        if (rows.isEmpty) throw StateError('orang tidak ada di tree ini');
        final existingSex = BejelujorSexWire.parse(rows.first['sex'] as String?);
        if (sexConflictsWithRole(existingSex, role)) {
          throw BejelujorGraphException.sexRoleMismatch();
        }
        final inferred = inferSexForRelationRole(role);
        if (inferred != null && existingSex == BejelujorSex.unknown) {
          await txn.update(
            'persons',
            {'sex': inferred.wire, 'updated_at': now},
            where: 'id = ?',
            whereArgs: [targetId],
          );
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person',
            entityKey: targetId,
            action: 'upsert',
            fields: {'sex': inferred.wire},
          );
        }
      }

      if (isSpouseRole) {
        await _linkSpouse(
          txn: txn,
          treeId: treeId,
          a: fromPersonId,
          b: targetId,
          now: now,
          graph: graph,
        );
      } else if (isChildRole) {
        await _linkChild(
          txn: txn,
          treeId: treeId,
          parentId: fromPersonId,
          childId: targetId,
          coParentId: coParentId,
          pedigree: BejelujorPedigree.birth,
          now: now,
          graph: graph,
        );
      } else if (isSiblingRole) {
        var parentIds = parentIdsForChild(
          fromPersonId,
          graph.children,
          graph.families,
        );
        if (parentIds.isEmpty) {
          // Seamless parent: saudara butuh family ortu bersama (#467).
          final unknownParentId = _newId();
          await txn.insert('persons', {
            'id': unknownParentId,
            'tree_id': treeId,
            'name': bejelujorUnknownPersonName,
            'sex': BejelujorSex.unknown.wire,
            'updated_at': now,
          });
          await _enqueue(
            txn,
            treeId: treeId,
            entity: 'person',
            entityKey: unknownParentId,
            action: 'upsert',
            fields: {
              'name': bejelujorUnknownPersonName,
              'sex': BejelujorSex.unknown.wire,
            },
          );
          await _linkChild(
            txn: txn,
            treeId: treeId,
            parentId: unknownParentId,
            childId: fromPersonId,
            pedigree: BejelujorPedigree.birth,
            now: now,
            graph: graph,
          );
          parentIds = [unknownParentId];
          createdUnknownParent = true;
        }
        await _linkChild(
          txn: txn,
          treeId: treeId,
          parentId: parentIds.first,
          childId: targetId,
          coParentId: parentIds.length >= 2 ? parentIds[1] : null,
          pedigree: BejelujorPedigree.birth,
          now: now,
          graph: graph,
        );
      } else if (isParentRole) {
        if (bejelujorWouldCreateParentCycle(
          childId: fromPersonId,
          proposedParentId: targetId,
          families: graph.families,
          childrenLinks: graph.children,
        )) {
          throw BejelujorGraphException.cycle();
        }
        await _linkChild(
          txn: txn,
          treeId: treeId,
          parentId: targetId,
          childId: fromPersonId,
          pedigree: BejelujorPedigree.birth,
          now: now,
          graph: graph,
        );
      }
    });

    await _touchTree(treeId);
    return (
      person: (await _getPerson(targetId))!,
      createdUnknownParent: createdUnknownParent,
    );
  }

  /// Pindahkan anak ke family pasangan ortu lain (poligami).
  Future<void> reassignChildToParentCouple({
    required String treeId,
    required String childId,
    required String anchorParentId,
    required String coParentId,
  }) async {
    if (childId == anchorParentId || childId == coParentId) {
      throw BejelujorGraphException.selfLink();
    }
    final graph = await loadGraph(treeId);
    if (bejelujorWouldCreateParentCycle(
      childId: childId,
      proposedParentId: anchorParentId,
      families: graph.families,
      childrenLinks: graph.children,
    )) {
      throw BejelujorGraphException.cycle();
    }

    final coupleExists = graph.families.any((f) {
      if (f.partner1Id == null || f.partner2Id == null) return false;
      final partners = {f.partner1Id!, f.partner2Id!};
      return partners.contains(anchorParentId) && partners.contains(coParentId);
    });
    if (!coupleExists) {
      throw StateError('pasangan ortu tidak ada di tree ini');
    }

    final now = _nowIso();
    await _raw.transaction((txn) async {
      final existing = await txn.rawQuery(
        '''
        SELECT fc.family_id AS fid, f.partner1_id AS p1, f.partner2_id AS p2
        FROM family_children fc
        INNER JOIN families f ON f.id = fc.family_id
        WHERE fc.person_id = ? AND f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
        ''',
        [childId, treeId],
      );
      for (final row in existing) {
        final p1 = row['p1']?.toString();
        final p2 = row['p2']?.toString();
        final partners = <String>{?p1, ?p2};
        if (!partners.contains(anchorParentId)) continue;
        final others = partners.where((id) => id != anchorParentId).toList();
        if (others.isEmpty) continue;
        if (others.single == coParentId) continue;
        final fid = row['fid']!.toString();
        await txn.delete(
          'family_children',
          where: 'family_id = ? AND person_id = ?',
          whereArgs: [fid, childId],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family_child',
          entityKey: '$fid|$childId',
          action: 'delete',
        );
      }

      await _linkChild(
        txn: txn,
        treeId: treeId,
        parentId: anchorParentId,
        childId: childId,
        coParentId: coParentId,
        pedigree: BejelujorPedigree.birth,
        now: now,
        graph: graph,
        skipChildOtherMarriageCheck: true,
      );
    });

    await _touchTree(treeId);
  }

  Future<void> _linkSpouse({
    required Transaction txn,
    required String treeId,
    required String a,
    required String b,
    required String now,
    required BejelujorGraphSnapshot graph,
  }) async {
    if (a == b) throw BejelujorGraphException.selfLink();

    final parentsOfA = parentIdsForChild(a, graph.children, graph.families);
    final parentsOfB = parentIdsForChild(b, graph.children, graph.families);
    if (parentsOfA.contains(b) || parentsOfB.contains(a)) {
      throw BejelujorGraphException.parentCannotMarryChild();
    }

    final rows = await txn.query(
      'families',
      where: 'tree_id = ? AND ((partner1_id = ? AND partner2_id = ?) OR (partner1_id = ? AND partner2_id = ?)) AND deleted_at IS NULL',
      whereArgs: [treeId, a, b, b, a],
      limit: 1,
    );
    if (rows.isNotEmpty) return;

    var famRows = await txn.query(
      'families',
      where: 'tree_id = ? AND (partner1_id = ? OR partner2_id = ?) AND (partner2_id IS NULL OR partner1_id IS NULL) AND deleted_at IS NULL',
      whereArgs: [treeId, a, a],
      limit: 1,
    );
    if (famRows.isEmpty) {
      famRows = await txn.query(
        'families',
        where: 'tree_id = ? AND (partner1_id = ? OR partner2_id = ?) AND deleted_at IS NULL',
        whereArgs: [treeId, a, a],
        limit: 1,
      );
    }

    if (famRows.isNotEmpty) {
      final famId = famRows.first['id']!.toString();
      final p1 = famRows.first['partner1_id']?.toString();
      final p2 = famRows.first['partner2_id']?.toString();
      if (_familyPartnerIsGeneParentOf(a, p1, p2, graph) ||
          _familyPartnerIsGeneParentOf(b, p1, p2, graph)) {
        await _insertFamily(
          txn,
          treeId: treeId,
          partner1: a,
          partner2: b,
          now: now,
        );
        return;
      }
      if (p1 == null) {
        await _updateFamilyLinks(
          txn,
          treeId: treeId,
          familyId: famId,
          fields: {'partner1_id': a, 'partner2_id': b},
          now: now,
        );
      } else if (p2 == null) {
        await _updateFamilyLinks(
          txn,
          treeId: treeId,
          familyId: famId,
          fields: {'partner2_id': b},
          now: now,
        );
      } else {
        await _insertFamily(
          txn,
          treeId: treeId,
          partner1: a,
          partner2: b,
          now: now,
        );
      }
    } else {
      await _insertFamily(
        txn,
        treeId: treeId,
        partner1: a,
        partner2: b,
        now: now,
      );
    }
  }

  /// Insert family baru dan catat op-nya. Mengembalikan id family.
  Future<String> _insertFamily(
    Transaction txn, {
    required String treeId,
    required String partner1,
    String? partner2,
    required String now,
  }) async {
    final id = _newId();
    await txn.insert('families', {
      'id': id,
      'tree_id': treeId,
      'partner1_id': partner1,
      'partner2_id': partner2,
      'updated_at': now,
    });
    await _enqueue(
      txn,
      treeId: treeId,
      entity: 'family',
      entityKey: id,
      action: 'upsert',
      fields: {'partner1_id': partner1, 'partner2_id': partner2},
    );
    return id;
  }

  /// Update kolom link family dan catat op-nya.
  Future<void> _updateFamilyLinks(
    Transaction txn, {
    required String treeId,
    required String familyId,
    required Map<String, Object?> fields,
    required String now,
  }) async {
    await txn.update(
      'families',
      {...fields, 'updated_at': now},
      where: 'id = ?',
      whereArgs: [familyId],
    );
    await _enqueue(
      txn,
      treeId: treeId,
      entity: 'family',
      entityKey: familyId,
      action: 'upsert',
      fields: fields,
    );
  }

  Future<void> _linkChild({
    required Transaction txn,
    required String treeId,
    required String parentId,
    required String childId,
    String? coParentId,
    required BejelujorPedigree pedigree,
    required String now,
    required BejelujorGraphSnapshot graph,
    bool skipChildOtherMarriageCheck = false,
  }) async {
    if (parentId == childId) throw BejelujorGraphException.selfLink();

    if (bejelujorWouldCreateParentCycle(
      childId: childId,
      proposedParentId: parentId,
      families: graph.families,
      childrenLinks: graph.children,
    )) {
      throw BejelujorGraphException.cycle();
    }

    if (!skipChildOtherMarriageCheck && coParentId != null) {
      final existing = await txn.rawQuery(
        '''
        SELECT f.partner1_id AS p1, f.partner2_id AS p2
        FROM family_children fc
        INNER JOIN families f ON f.id = fc.family_id
        WHERE fc.person_id = ? AND f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
        ''',
        [childId, treeId],
      );
      for (final row in existing) {
        final partners = {
          if (row['p1'] != null) row['p1'].toString(),
          if (row['p2'] != null) row['p2'].toString(),
        };
        if (!partners.contains(parentId)) continue;
        final others = partners.where((id) => id != parentId);
        if (others.length == 1 && !others.contains(coParentId)) {
          throw BejelujorGraphException.childOtherMarriage();
        }
      }
    }

    var familyId = await _familyForParentChild(
      txn,
      treeId: treeId,
      parentId: parentId,
      childId: childId,
      coParentId: coParentId,
    );

    if (familyId == null && coParentId != null) {
      familyId = await _insertFamily(
        txn,
        treeId: treeId,
        partner1: parentId,
        partner2: coParentId,
        now: now,
      );
    }

    familyId ??= await _insertFamily(
      txn,
      treeId: treeId,
      partner1: parentId,
      now: now,
    );

    await txn.insert('family_children', {
      'family_id': familyId,
      'person_id': childId,
      'pedigree': pedigree.wire,
      'sort_order': 0,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    await _enqueue(
      txn,
      treeId: treeId,
      entity: 'family_child',
      entityKey: '$familyId|$childId',
      action: 'upsert',
      fields: {'pedigree': pedigree.wire, 'sort_order': 0},
    );
  }

  /// Konsolidasi saudara ke satu family pasangan ayah (lihat
  /// [bejelujorPlanChildLinks]). Idempotent: tree yang sudah rapi tidak ditulis.
  Future<void> _repairSoloChildFamilyLinks(String treeId) async {
    await _raw.transaction((txn) async {
      final famRows = await txn.query(
        'families',
        where: 'tree_id = ? AND deleted_at IS NULL',
        whereArgs: [treeId],
      );
      final families = famRows.map(_familyFromRow).toList();
      final childRows = await txn.rawQuery(
        '''
        SELECT fc.family_id, fc.person_id, fc.pedigree, fc.sort_order
        FROM family_children fc
        INNER JOIN families f ON f.id = fc.family_id
        WHERE f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
        ''',
        [treeId],
      );
      final children = childRows.map(_childFromRow).toList();
      final plan = bejelujorPlanChildLinks(families, children);

      for (final d in plan.drop) {
        await txn.delete(
          'family_children',
          where: 'family_id = ? AND person_id = ?',
          whereArgs: [d.familyId, d.personId],
        );
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family_child',
          entityKey: '${d.familyId}|${d.personId}',
          action: 'delete',
        );
      }
      for (final a in plan.add) {
        await txn.insert('family_children', {
          'family_id': a.familyId,
          'person_id': a.personId,
          'pedigree': a.pedigree.wire,
          'sort_order': a.sortOrder,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await _enqueue(
          txn,
          treeId: treeId,
          entity: 'family_child',
          entityKey: '${a.familyId}|${a.personId}',
          action: 'upsert',
          fields: {'pedigree': a.pedigree.wire, 'sort_order': a.sortOrder},
        );
      }
    });
  }

  Future<String?> _familyForParentChild(
    Transaction txn, {
    required String treeId,
    required String parentId,
    required String childId,
    String? coParentId,
  }) async {
    if (coParentId != null) {
      final couple = await txn.query(
        'families',
        where: 'tree_id = ? AND ((partner1_id = ? AND partner2_id = ?) OR (partner1_id = ? AND partner2_id = ?)) AND deleted_at IS NULL',
        whereArgs: [treeId, parentId, coParentId, coParentId, parentId],
        limit: 1,
      );
      if (couple.isNotEmpty) return couple.first['id']!.toString();
      return null;
    }

    final childLinks = await txn.query(
      'family_children',
      where: 'person_id = ? AND deleted_at IS NULL',
      whereArgs: [childId],
    );
    for (final link in childLinks) {
      final famId = link['family_id']!.toString();
      final famRows = await txn.query(
        'families',
        where: 'id = ? AND tree_id = ? AND deleted_at IS NULL',
        whereArgs: [famId, treeId],
        limit: 1,
      );
      if (famRows.isEmpty) continue;
      final fam = famRows.first;
      if (fam['partner1_id']?.toString() == parentId ||
          fam['partner2_id']?.toString() == parentId) {
        return famId;
      }
    }

    final couples = await txn.rawQuery(
      '''
      SELECT id FROM families
      WHERE tree_id = ? AND deleted_at IS NULL
        AND partner1_id IS NOT NULL
        AND partner2_id IS NOT NULL
        AND (partner1_id = ? OR partner2_id = ?)
      ''',
      [treeId, parentId, parentId],
    );
    if (couples.length > 1) {
      final solo = await txn.query(
        'families',
        where: 'tree_id = ? AND ((partner1_id = ? AND partner2_id IS NULL) OR (partner2_id = ? AND partner1_id IS NULL)) AND deleted_at IS NULL',
        whereArgs: [treeId, parentId, parentId],
        limit: 1,
      );
      if (solo.isNotEmpty) return solo.first['id']!.toString();
      return null;
    }

    final cohortFamilies = await txn.rawQuery(
      '''
      SELECT DISTINCT f.id AS id
      FROM families f
      INNER JOIN family_children fc ON fc.family_id = f.id
      WHERE f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
        AND (f.partner1_id = ? OR f.partner2_id = ?)
      ORDER BY
        (CASE WHEN f.partner2_id IS NOT NULL THEN 0 ELSE 1 END),
        f.updated_at DESC
      LIMIT 1
      ''',
      [treeId, parentId, parentId],
    );
    if (cohortFamilies.isNotEmpty) {
      return cohortFamilies.first['id']!.toString();
    }

    final partnerFamilies = await txn.query(
      'families',
      where: 'tree_id = ? AND (partner1_id = ? OR partner2_id = ?) AND deleted_at IS NULL',
      whereArgs: [treeId, parentId, parentId],
      orderBy: 'partner2_id IS NOT NULL DESC, updated_at DESC',
      limit: 1,
    );
    if (partnerFamilies.isNotEmpty) {
      return partnerFamilies.first['id']!.toString();
    }
    return null;
  }

  /// Ekspor GEDCOM 5.5.1 (kompat lama). Prefer [exportTransfer] untuk format baru.
  Future<String> exportGedcom(
    String treeId, {
    required String? ownerUserId,
    String? fileName,
    bool includeLiving = false,
  }) async {
    final file = await exportTransfer(
      treeId,
      ownerUserId: ownerUserId,
      format: BejelujorTransferFormat.gedcom551,
      includeLiving: includeLiving,
      fileName: fileName,
    );
    return file.body;
  }

  /// Ekspor menurut [format]; living mask dulu, lalu writer yang sesuai.
  Future<BejelujorExportFile> exportTransfer(
    String treeId, {
    required String? ownerUserId,
    required BejelujorTransferFormat format,
    required bool includeLiving,
    String? fileName,
  }) async {
    await _requireOwner(treeId, ownerUserId);
    final snapshot = await loadGraph(treeId);
    final masked = maskBejelujorGraphForExport(
      snapshot,
      includeLiving: includeLiving,
    );
    final keptIds = {for (final p in masked.persons) p.id};
    final media = switch (format) {
      BejelujorTransferFormat.gedcom551 => const <BejelujorMedia>[],
      BejelujorTransferFormat.gedcom7 ||
      BejelujorTransferFormat.gedjson =>
        await _listUploadedMediaForExport(treeId, keptPersonIds: keptIds),
    };
    final resolvedName = (fileName == null || fileName.trim().isEmpty)
        ? 'silsilah${format.fileExtension}'
        : fileName.trim();
    final body = switch (format) {
      BejelujorTransferFormat.gedcom551 =>
        GedcomExporter(fileName: resolvedName).export(masked),
      BejelujorTransferFormat.gedcom7 => Gedcom7Exporter(
        fileName: resolvedName,
      ).export(masked, media: media),
      BejelujorTransferFormat.gedjson =>
        GedcomXExporter().export(masked, media: media),
    };
    return BejelujorExportFile(
      body: body,
      fileName: resolvedName,
      format: format,
    );
  }

  /// Media uploaded dengan remote_url; tidak wajib file lokal masih ada.
  Future<List<BejelujorMedia>> _listUploadedMediaForExport(
    String treeId, {
    required Set<String> keptPersonIds,
  }) async {
    final rows = await _raw.query(
      'media',
      where: 'tree_id = ? AND deleted_at IS NULL AND upload_state = ?',
      whereArgs: [treeId, BejelujorMediaUploadState.uploaded.wire],
      orderBy: 'sort_order ASC, created_at ASC',
    );
    final out = <BejelujorMedia>[];
    for (final row in rows) {
      final media = _mediaFromRow(row);
      final pid = media.personId;
      if (pid == null || !keptPersonIds.contains(pid)) continue;
      final remote = media.remoteUrl?.trim() ?? '';
      if (remote.isEmpty) continue;
      out.add(media);
    }
    return out;
  }

  /// Impor teks GEDCOM. [intoTreeId] kosong = silsilah baru.
  /// Pemilik dicek hanya saat mengisi silsilah yang sudah ada.
  Future<GedcomImportResult> importGedcom({
    required String gedcom,
    required String? ownerUserId,
    String? intoTreeId,
    String? title,
    void Function(int done, int total)? onPersonProgress,
  }) async {
    if (intoTreeId != null) {
      await _requireOwner(intoTreeId, ownerUserId);
      // Impor belum menulis outbox; tanpa ini data lokal dan server berbeda.
      final rows = await _raw.query(
        'trees',
        columns: ['storage_mode'],
        where: 'id = ?',
        whereArgs: [intoTreeId],
      );
      if (rows.isNotEmpty && rows.first['storage_mode'] == 'online') {
        throw StateError('impor GEDCOM tidak tersedia untuk silsilah online');
      }
    }
    return GedcomImporter(_raw).import(
      gedcom: gedcom,
      ownerUserId: ownerUserId,
      intoTreeId: intoTreeId,
      title: title,
      onPersonProgress: onPersonProgress,
    );
  }

  Future<List<BejelujorPerson>> _listPersons(String treeId) async {
    final rows = await _raw.query(
      'persons',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(_personFromRow).toList();
  }

  Future<List<BejelujorFamily>> _listFamilies(String treeId) async {
    final rows = await _raw.query(
      'families',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    return rows.map(_familyFromRow).toList();
  }

  Future<List<BejelujorFamilyChild>> _listChildren(String treeId) async {
    final rows = await _raw.rawQuery(
      '''
SELECT fc.family_id, fc.person_id, fc.pedigree, fc.sort_order
FROM family_children fc
JOIN families f ON f.id = fc.family_id
WHERE f.tree_id = ? AND fc.deleted_at IS NULL AND f.deleted_at IS NULL
''',
      [treeId],
    );
    return rows.map(_childFromRow).toList();
  }

  Future<Map<String, String>> _loadPrimaryPhotoPaths(String treeId) async {
    final rows = await _raw.query(
      'media',
      columns: ['person_id', 'local_path'],
      where: 'tree_id = ? AND is_primary = 1 AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    final map = <String, String>{};
    for (final row in rows) {
      final personId = row['person_id']?.toString();
      final path = row['local_path']?.toString();
      if (personId == null || path == null || path.isEmpty) continue;
      if (await File(path).exists()) {
        map[personId] = path;
      }
    }
    return map;
  }

  Future<List<String>> _mediaPathsForPerson(String personId) async {
    final rows = await _raw.query(
      'media',
      columns: ['local_path'],
      where: 'person_id = ?',
      whereArgs: [personId],
    );
    return [
      for (final row in rows)
        if (row['local_path'] != null) row['local_path']!.toString(),
    ];
  }

  Future<List<BejelujorContact>> _listContacts(String treeId) async {
    final rows = await _raw.query(
      'person_contacts',
      where: 'tree_id = ?',
      whereArgs: [treeId],
      orderBy: 'sort_order ASC, updated_at ASC',
    );
    return rows.map(_contactFromRow).toList();
  }

  BejelujorContact _contactFromRow(Map<String, Object?> row) =>
      BejelujorContact(
        id: row['id']!.toString(),
        treeId: row['tree_id']!.toString(),
        personId: row['person_id']!.toString(),
        kind: BejelujorContactKindWire.parse(row['kind']?.toString()),
        value: row['value']!.toString(),
        label: row['label']?.toString(),
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
        updatedAt: row['updated_at']!.toString(),
      );

  Future<List<BejelujorAppellation>> _listAppellations(String treeId) async {
    final rows = await _raw.query(
      'person_appellations',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
      orderBy: 'sort_order ASC, updated_at ASC',
    );
    return rows.map(_appellationFromRow).toList();
  }

  BejelujorAppellation _appellationFromRow(Map<String, Object?> row) =>
      BejelujorAppellation(
        id: row['id']!.toString(),
        treeId: row['tree_id']!.toString(),
        personId: row['person_id']!.toString(),
        value: row['value']!.toString(),
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
        updatedAt: row['updated_at']!.toString(),
      );

  Future<List<BejelujorPersonTitle>> _listPersonTitles(String treeId) async {
    final rows = await _raw.query(
      'person_titles',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
      orderBy: 'sort_order ASC, updated_at ASC',
    );
    return rows.map(_personTitleFromRow).toList();
  }

  BejelujorPersonTitle _personTitleFromRow(Map<String, Object?> row) =>
      BejelujorPersonTitle(
        id: row['id']!.toString(),
        treeId: row['tree_id']!.toString(),
        personId: row['person_id']!.toString(),
        title: row['title']!.toString(),
        grantedBy: row['granted_by']?.toString(),
        note: row['note']?.toString(),
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
        dateText: row['date_text']?.toString(),
        dateKind: BejelujorDateKind.tryParse(row['date_kind']?.toString()),
        dateFrom: row['date_from']?.toString(),
        dateTo: row['date_to']?.toString(),
        updatedAt: row['updated_at']!.toString(),
      );

  BejelujorClan _clanFromRow(Map<String, Object?> row) => BejelujorClan(
    id: row['id']!.toString(),
    treeId: row['tree_id']!.toString(),
    name: row['name']!.toString(),
    updatedAt: row['updated_at']!.toString(),
  );

  Future<List<BejelujorPersonClan>> _listPersonClans(String treeId) async {
    final rows = await _raw.query(
      'person_clans',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
      orderBy: 'sort_order ASC, updated_at ASC',
    );
    return rows.map(_personClanFromRow).toList();
  }

  BejelujorPersonClan _personClanFromRow(Map<String, Object?> row) =>
      BejelujorPersonClan(
        id: row['id']!.toString(),
        treeId: row['tree_id']!.toString(),
        personId: row['person_id']!.toString(),
        clanId: row['clan_id']!.toString(),
        acquiredKind: BejelujorClanAcquiredKindWire.parse(
          row['acquired_kind']?.toString(),
        ),
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
        updatedAt: row['updated_at']!.toString(),
      );

  Future<List<BejelujorEvent>> _listEvents(String treeId) async {
    final rows = await _raw.query(
      'events',
      where: 'tree_id = ? AND deleted_at IS NULL',
      whereArgs: [treeId],
    );
    return rows.map(_eventFromRow).toList();
  }

  Future<BejelujorPerson?> _getPerson(String id) async {
    final rows = await _raw.query(
      'persons',
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _personFromRow(rows.first);
  }

  Future<void> _touchTree(String treeId) async {
    await _raw.update(
      'trees',
      {'updated_at': _nowIso()},
      where: 'id = ?',
      whereArgs: [treeId],
    );
  }

  BejelujorTree _treeFromRow(Map<String, Object?> row) => BejelujorTree(
    id: row['id']!.toString(),
    title: row['title']!.toString(),
    createdAt: row['created_at']!.toString(),
    updatedAt: row['updated_at']!.toString(),
    syncOptIn: (row['sync_opt_in'] as int? ?? 0) == 1,
    viewportScale: row['viewport_scale'] as double?,
    viewportDx: row['viewport_dx'] as double?,
    viewportDy: row['viewport_dy'] as double?,
    focalPersonId: row['focal_person_id']?.toString(),
    ownerUserId: row['owner_user_id']?.toString(),
    storageMode: row['storage_mode'] == 'online'
        ? BejelujorStorageMode.online
        : BejelujorStorageMode.local,
    myRole: row['my_role']?.toString(),
  );

  /// Silsilah lama (tanpa pemilik) dipasangkan sekali ke akun yang pertama
  /// membuka Bejelujor setelah kolom owner ada. Silsilah tamu setelah itu
  /// tetap tanpa pemilik.
  Future<void> _claimLegacyTrees(String ownerUserId) async {
    final done = await _raw.query(
      'bejelujor_meta',
      where: 'key = ?',
      whereArgs: const ['legacy_owner_claimed'],
      limit: 1,
    );
    if (done.isNotEmpty) return;
    await _raw.transaction((txn) async {
      final again = await txn.query(
        'bejelujor_meta',
        where: 'key = ?',
        whereArgs: const ['legacy_owner_claimed'],
        limit: 1,
      );
      if (again.isNotEmpty) return;
      await txn.update('trees', {
        'owner_user_id': ownerUserId,
      }, where: 'owner_user_id IS NULL');
      await txn.insert('bejelujor_meta', {
        'key': 'legacy_owner_claimed',
        'value': ownerUserId,
      });
    });
  }

  Future<void> _requireOwner(String treeId, String? ownerUserId) async {
    final tree = await getTree(treeId);
    if (tree == null || tree.ownerUserId != ownerUserId) {
      throw StateError('tree tidak ada');
    }
  }

  BejelujorPerson _personFromRow(Map<String, Object?> row) => BejelujorPerson(
    id: row['id']!.toString(),
    treeId: row['tree_id']!.toString(),
    name: row['name']?.toString(),
    given: row['given']?.toString(),
    surname: row['surname']?.toString(),
    prefix: row['prefix']?.toString(),
    suffix: row['suffix']?.toString(),
    nickname: row['nickname']?.toString(),
    sex: BejelujorSexWire.parse(row['sex']?.toString()),
    isLiving: row['is_living'] == null ? null : (row['is_living'] as int) == 1,
    notes: row['notes']?.toString(),
    linkedUserId: row['linked_user_id']?.toString(),
    layoutDx: row['layout_dx'] as double?,
    layoutDy: row['layout_dy'] as double?,
    updatedAt: row['updated_at']!.toString(),
  );

  BejelujorFamily _familyFromRow(Map<String, Object?> row) => BejelujorFamily(
    id: row['id']!.toString(),
    treeId: row['tree_id']!.toString(),
    partner1Id: row['partner1_id']?.toString(),
    partner2Id: row['partner2_id']?.toString(),
    relationStatus: row['relation_status']?.toString(),
    marriageKind: BejelujorMarriageKindWire.tryParse(
      row['marriage_kind']?.toString(),
    ),
    updatedAt: row['updated_at']!.toString(),
  );

  BejelujorFamilyChild _childFromRow(Map<String, Object?> row) =>
      BejelujorFamilyChild(
        familyId: row['family_id']!.toString(),
        personId: row['person_id']!.toString(),
        pedigree: BejelujorPedigreeWire.parse(row['pedigree']?.toString()),
        sortOrder: row['sort_order'] as int? ?? 0,
      );

  BejelujorEvent _eventFromRow(Map<String, Object?> row) => BejelujorEvent(
    id: row['id']!.toString(),
    treeId: row['tree_id']!.toString(),
    personId: row['person_id']?.toString(),
    familyId: row['family_id']?.toString(),
    type: BejelujorEventTypeWire.parse(row['type']!.toString()),
    title: row['title']?.toString(),
    dateText: row['date_text']?.toString(),
    dateKind: BejelujorDateKind.tryParse(row['date_kind']?.toString()),
    dateFrom: row['date_from']?.toString(),
    dateTo: row['date_to']?.toString(),
    place: row['place']?.toString(),
    placeId: row['place_id']?.toString(),
    updatedAt: row['updated_at']!.toString(),
  );

  BejelujorPlace _placeFromRow(Map<String, Object?> row) => BejelujorPlace(
    id: row['id']!.toString(),
    treeId: row['tree_id']!.toString(),
    displayName: row['display_name']!.toString(),
    shortLabel: row['short_label']!.toString(),
    lat: (row['lat'] as num).toDouble(),
    lng: (row['lng'] as num).toDouble(),
    countryCode: row['country_code']?.toString(),
    admin1: row['admin1']?.toString(),
    admin2: row['admin2']?.toString(),
    osmType: row['osm_type']?.toString(),
    osmId: row['osm_id']?.toString(),
    createdAt: row['created_at']!.toString(),
    updatedAt: row['updated_at']!.toString(),
  );

  BejelujorMedia _mediaFromRow(Map<String, Object?> row) => BejelujorMedia(
    id: row['id']!.toString(),
    treeId: row['tree_id']!.toString(),
    personId: row['person_id']?.toString(),
    localPath: row['local_path']!.toString(),
    mime: row['mime']?.toString(),
    isPrimary: ((row['is_primary'] as num?)?.toInt() ?? 0) == 1,
    kind: BejelujorMediaKind.parse(row['kind']?.toString()),
    caption: row['caption']?.toString(),
    takenAt: row['taken_at']?.toString(),
    takenKind: BejelujorDateKind.tryParse(row['taken_kind']?.toString()),
    placeText: row['place_text']?.toString(),
    source: row['source']?.toString(),
    uploadState: BejelujorMediaUploadState.parse(
      row['upload_state']?.toString(),
    ),
    remoteUrl: row['remote_url']?.toString(),
    sizeBytes: (row['size_bytes'] as num?)?.toInt(),
    width: (row['width'] as num?)?.toInt(),
    height: (row['height'] as num?)?.toInt(),
    durationMs: (row['duration_ms'] as num?)?.toInt(),
    createdAt: row['created_at']!.toString(),
    updatedAt: row['updated_at']!.toString(),
  );

  BejelujorMediaTag _mediaTagFromRow(Map<String, Object?> row) =>
      BejelujorMediaTag(
        id: row['id']!.toString(),
        treeId: row['tree_id']!.toString(),
        mediaId: row['media_id']!.toString(),
        personId: row['person_id']!.toString(),
        bboxX: (row['bbox_x'] as num?)?.toDouble(),
        bboxY: (row['bbox_y'] as num?)?.toDouble(),
        bboxW: (row['bbox_w'] as num?)?.toDouble(),
        bboxH: (row['bbox_h'] as num?)?.toDouble(),
        note: row['note']?.toString(),
        sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
        updatedAt: row['updated_at']!.toString(),
      );
}

class BejelujorGraphException implements Exception {
  BejelujorGraphException(this.code);

  factory BejelujorGraphException.cycle() =>
      BejelujorGraphException('PARENT_CYCLE');

  factory BejelujorGraphException.selfLink() =>
      BejelujorGraphException('SELF_LINK');

  factory BejelujorGraphException.noParentsForSibling() =>
      BejelujorGraphException('NO_PARENTS_FOR_SIBLING');

  factory BejelujorGraphException.parentCannotMarryChild() =>
      BejelujorGraphException('PARENT_CHILD_MARRIAGE');

  factory BejelujorGraphException.childOtherMarriage() =>
      BejelujorGraphException('CHILD_OTHER_MARRIAGE');

  factory BejelujorGraphException.sexRoleMismatch() =>
      BejelujorGraphException('SEX_ROLE_MISMATCH');

  final String code;

  @override
  String toString() => 'BejelujorGraphException($code)';
}

bool _familyPartnerIsGeneParentOf(
  String personId,
  String? p1,
  String? p2,
  BejelujorGraphSnapshot graph,
) {
  final parents = parentIdsForChild(personId, graph.children, graph.families);
  for (final other in [p1, p2]) {
    if (other != null && other != personId && parents.contains(other)) {
      return true;
    }
  }
  return false;
}

extension on BejelujorPerson {
  BejelujorPerson copyWithUpdated(String updatedAt) => BejelujorPerson(
    id: id,
    treeId: treeId,
    name: name,
    given: given,
    surname: surname,
    prefix: prefix,
    suffix: suffix,
    nickname: nickname,
    sex: sex,
    isLiving: isLiving,
    notes: notes,
    linkedUserId: linkedUserId,
    layoutDx: layoutDx,
    layoutDy: layoutDy,
    updatedAt: updatedAt,
  );
}
