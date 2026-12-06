import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Skema v2 (sebelum mode online). Hanya tabel dan kolom yang disentuh migrasi v3.
const _v2Statements = [
  '''
CREATE TABLE trees (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  sync_opt_in INTEGER NOT NULL DEFAULT 0,
  viewport_scale REAL,
  viewport_dx REAL,
  viewport_dy REAL,
  focal_person_id TEXT,
  owner_user_id TEXT
);
''',
  '''
CREATE TABLE persons (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  name TEXT,
  sex TEXT NOT NULL DEFAULT 'U',
  is_living INTEGER,
  notes TEXT,
  layout_dx REAL,
  layout_dy REAL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''',
  '''
CREATE TABLE families (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  partner1_id TEXT,
  partner2_id TEXT,
  relation_status TEXT,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''',
  '''
CREATE TABLE family_children (
  family_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  pedigree TEXT NOT NULL DEFAULT 'birth',
  sort_order INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (family_id, person_id),
  FOREIGN KEY (family_id) REFERENCES families(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''',
  '''
CREATE TABLE events (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT,
  family_id TEXT,
  type TEXT NOT NULL,
  date_text TEXT,
  place TEXT,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''',
  '''
CREATE TABLE media (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  local_path TEXT NOT NULL,
  mime TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_primary INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''',
];

Future<List<String>> _columns(Database db, String table) async {
  final rows = await db.rawQuery('PRAGMA table_info($table)');
  return rows.map((r) => r['name']! as String).toList();
}

Future<bool> _tableExists(Database db, String table) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
    [table],
  );
  return rows.isNotEmpty;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('BejelujorDatabase skema v3', () {
    test(
      'instalasi baru punya kolom mode online, tombstone, dan sync_outbox',
      () async {
        final db = await BejelujorDatabase.openInMemoryForTest();
        addTearDown(() => db.raw.close());

        final trees = await _columns(db.raw, 'trees');
        expect(trees, containsAll(['storage_mode', 'remote_rev', 'my_role']));
        for (final table in [
          'persons',
          'families',
          'family_children',
          'events',
          'media',
        ]) {
          expect(
            await _columns(db.raw, table),
            contains('deleted_at'),
            reason: table,
          );
        }
        expect(await _tableExists(db.raw, 'sync_outbox'), isTrue);
      },
    );

    test('upgrade v2 ke v3 mempertahankan tree lokal dan datanya', () async {
      final raw = await openDatabase(
        inMemoryDatabasePath,
        version: 2,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          for (final sql in _v2Statements) {
            await db.execute(sql);
          }
        },
      );
      addTearDown(() => raw.close());

      await raw.insert('trees', {
        'id': 'tree-lokal',
        'title': 'Keluarga Lama',
        'created_at': '2026-11-01T00:00:00.000Z',
        'updated_at': '2026-11-01T00:00:00.000Z',
        'sync_opt_in': 0,
      });
      await raw.insert('persons', {
        'id': 'p1',
        'tree_id': 'tree-lokal',
        'name': 'Pak A',
        'sex': 'M',
        'updated_at': '2026-11-01T00:00:00.000Z',
      });

      await BejelujorDatabase.migrateSchema(raw, 2, 3);

      final tree = (await raw.query('trees')).single;
      expect(tree['storage_mode'], 'local');
      expect(tree['remote_rev'], isNull);
      expect(tree['my_role'], isNull);
      expect(tree['title'], 'Keluarga Lama');

      final person = (await raw.query('persons')).single;
      expect(person['name'], 'Pak A');
      expect(person['deleted_at'], isNull);

      expect(await _tableExists(raw, 'sync_outbox'), isTrue);
    });

    test('storage_mode hanya menerima local atau online', () async {
      final db = await BejelujorDatabase.openInMemoryForTest();
      addTearDown(() => db.raw.close());

      expect(
        () => db.raw.insert('trees', {
          'id': 'bad',
          'title': 'Salah',
          'created_at': '2026-12-03T00:00:00.000Z',
          'updated_at': '2026-12-03T00:00:00.000Z',
          'storage_mode': 'cloud',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });
  });

  group('BejelujorDatabase skema v4 (petuturan panggilan)', () {
    test('instalasi baru punya tabel person_appellations dengan tombstone',
        () async {
      final db = await BejelujorDatabase.openInMemoryForTest();
      addTearDown(() => db.raw.close());

      expect(await _tableExists(db.raw, 'person_appellations'), isTrue);
      final cols = await _columns(db.raw, 'person_appellations');
      expect(
        cols,
        containsAll([
          'id',
          'tree_id',
          'person_id',
          'value',
          'sort_order',
          'updated_at',
          'deleted_at',
        ]),
      );
    });

    test('upgrade v3 ke v4 menambah tabel person_appellations', () async {
      final raw = await openDatabase(
        inMemoryDatabasePath,
        version: 3,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, _) async {
          // Pakai jalur migrasi penuh dari skema kosong ke v3.
          for (final sql in _v2Statements) {
            await db.execute(sql);
          }
          await BejelujorDatabase.migrateSchema(db, 2, 3);
        },
      );
      addTearDown(() => raw.close());

      expect(await _tableExists(raw, 'person_appellations'), isFalse);
      await BejelujorDatabase.migrateSchema(raw, 3, 4);
      expect(await _tableExists(raw, 'person_appellations'), isTrue);
    });
  });

  group('BejelujorDatabase skema v5 (nama + tanggal terstruktur)', () {
    test('instalasi baru punya kolom given/surname dan date_kind/from/to',
        () async {
      final db = await BejelujorDatabase.openInMemoryForTest();
      addTearDown(() => db.raw.close());

      final personCols = await _columns(db.raw, 'persons');
      expect(
        personCols,
        containsAll(['given', 'surname', 'prefix', 'suffix', 'nickname']),
      );
      final eventCols = await _columns(db.raw, 'events');
      expect(
        eventCols,
        containsAll(['date_kind', 'date_from', 'date_to', 'date_text']),
      );
    });

    test('upgrade v4 ke v5 menambah kolom tanpa hilangkan name/date_text',
        () async {
      final raw = await openDatabase(
        inMemoryDatabasePath,
        version: 4,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, _) async {
          for (final sql in _v2Statements) {
            await db.execute(sql);
          }
          await BejelujorDatabase.migrateSchema(db, 2, 4);
        },
      );
      addTearDown(() => raw.close());

      const treeId = 't1';
      const personId = 'p1';
      const eventId = 'e1';
      await raw.insert('trees', {
        'id': treeId,
        'title': 'Silsilah uji',
        'created_at': '2020-01-01T00:00:00.000Z',
        'updated_at': '2020-01-01T00:00:00.000Z',
        'storage_mode': 'local',
      });
      await raw.insert('persons', {
        'id': personId,
        'tree_id': treeId,
        'name': 'Udin bin Hasan',
        'sex': 'M',
        'updated_at': '2020-01-01T00:00:00.000Z',
      });
      await raw.insert('events', {
        'id': eventId,
        'tree_id': treeId,
        'person_id': personId,
        'type': 'birth',
        'date_text': 'sekitar 80an',
        'updated_at': '2020-01-01T00:00:00.000Z',
      });

      await BejelujorDatabase.migrateSchema(raw, 4, 5);

      final person = (await raw.query(
        'persons',
        where: 'id = ?',
        whereArgs: [personId],
      )).single;
      expect(person['name'], 'Udin bin Hasan');
      expect(person['given'], isNull);
      expect(person['surname'], isNull);

      final event = (await raw.query(
        'events',
        where: 'id = ?',
        whereArgs: [eventId],
      )).single;
      expect(event['date_text'], 'sekitar 80an');
      expect(event['date_kind'], isNull);
      expect(event['date_from'], isNull);
    });
  });

  group('BejelujorDatabase skema v6 (galeri media)', () {
    test('instalasi baru punya kolom media kaya + tabel media_tags', () async {
      final db = await BejelujorDatabase.openInMemoryForTest();
      addTearDown(() => db.raw.close());

      final mediaCols = await _columns(db.raw, 'media');
      expect(
        mediaCols,
        containsAll([
          'kind',
          'caption',
          'taken_at',
          'taken_kind',
          'place_text',
          'source',
          'upload_state',
          'remote_url',
          'size_bytes',
          'width',
          'height',
          'duration_ms',
          'deleted_at',
        ]),
      );
      final personIdInfo = await db.raw.rawQuery('PRAGMA table_info(media)');
      final personIdCol = personIdInfo.firstWhere(
        (r) => r['name'] == 'person_id',
      );
      expect(personIdCol['notnull'], 0);

      expect(await _tableExists(db.raw, 'media_tags'), isTrue);
      final tagCols = await _columns(db.raw, 'media_tags');
      expect(
        tagCols,
        containsAll([
          'id',
          'tree_id',
          'media_id',
          'person_id',
          'bbox_x',
          'bbox_y',
          'bbox_w',
          'bbox_h',
          'note',
          'sort_order',
          'updated_at',
          'deleted_at',
        ]),
      );
    });

    test('upgrade v5 ke v6 mempertahankan baris media lama', () async {
      final raw = await openDatabase(
        inMemoryDatabasePath,
        version: 5,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, _) async {
          for (final sql in _v2Statements) {
            await db.execute(sql);
          }
          await BejelujorDatabase.migrateSchema(db, 2, 5);
        },
      );
      addTearDown(() => raw.close());

      const treeId = 't1';
      const personId = 'p1';
      const mediaId = 'm1';
      await raw.insert('trees', {
        'id': treeId,
        'title': 'Silsilah uji',
        'created_at': '2020-01-01T00:00:00.000Z',
        'updated_at': '2020-01-01T00:00:00.000Z',
        'storage_mode': 'local',
      });
      await raw.insert('persons', {
        'id': personId,
        'tree_id': treeId,
        'name': 'Udin',
        'sex': 'M',
        'updated_at': '2020-01-01T00:00:00.000Z',
      });
      await raw.insert('media', {
        'id': mediaId,
        'tree_id': treeId,
        'person_id': personId,
        'local_path': '/tmp/m1.webp',
        'mime': 'image/webp',
        'sort_order': 0,
        'is_primary': 1,
        'created_at': '2020-01-01T00:00:00.000Z',
        'updated_at': '2020-01-01T00:00:00.000Z',
      });

      expect(await _tableExists(raw, 'media_tags'), isFalse);
      await BejelujorDatabase.migrateSchema(raw, 5, 6);

      final media = (await raw.query(
        'media',
        where: 'id = ?',
        whereArgs: [mediaId],
      )).single;
      expect(media['local_path'], '/tmp/m1.webp');
      expect(media['person_id'], personId);
      expect(media['kind'], 'image');
      expect(media['upload_state'], 'local');
      expect(media['caption'], isNull);
      expect(await _tableExists(raw, 'media_tags'), isTrue);
    });
  });

  group('BejelujorDatabase skema v7 (tempat Nominatim)', () {
    test('instalasi baru punya places + events.place_id', () async {
      final db = await BejelujorDatabase.openInMemoryForTest();
      addTearDown(() => db.raw.close());

      expect(await _tableExists(db.raw, 'places'), isTrue);
      final placeCols = await _columns(db.raw, 'places');
      expect(
        placeCols,
        containsAll([
          'id',
          'tree_id',
          'display_name',
          'short_label',
          'lat',
          'lng',
          'country_code',
          'admin1',
          'admin2',
          'osm_type',
          'osm_id',
          'created_at',
          'updated_at',
          'deleted_at',
        ]),
      );
      final eventCols = await _columns(db.raw, 'events');
      expect(eventCols, contains('place_id'));
      expect(eventCols, contains('place'));
    });

    test('upgrade v6 ke v7 menambah places tanpa hilangkan place teks',
        () async {
      final raw = await openDatabase(
        inMemoryDatabasePath,
        version: 6,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, _) async {
          for (final sql in _v2Statements) {
            await db.execute(sql);
          }
          await BejelujorDatabase.migrateSchema(db, 2, 6);
        },
      );
      addTearDown(() => raw.close());

      const treeId = 't1';
      const personId = 'p1';
      const eventId = 'e1';
      await raw.insert('trees', {
        'id': treeId,
        'title': 'Silsilah uji',
        'created_at': '2020-01-01T00:00:00.000Z',
        'updated_at': '2020-01-01T00:00:00.000Z',
        'storage_mode': 'local',
      });
      await raw.insert('persons', {
        'id': personId,
        'tree_id': treeId,
        'name': 'Udin',
        'sex': 'M',
        'updated_at': '2020-01-01T00:00:00.000Z',
      });
      await raw.insert('events', {
        'id': eventId,
        'tree_id': treeId,
        'person_id': personId,
        'type': 'birth',
        'place': 'Kampung Sungai Buluh',
        'updated_at': '2020-01-01T00:00:00.000Z',
      });

      expect(await _tableExists(raw, 'places'), isFalse);
      await BejelujorDatabase.migrateSchema(raw, 6, 7);

      expect(await _tableExists(raw, 'places'), isTrue);
      final event = (await raw.query(
        'events',
        where: 'id = ?',
        whereArgs: [eventId],
      )).single;
      expect(event['place'], 'Kampung Sungai Buluh');
      expect(event['place_id'], isNull);
    });
  });
}
