import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// SQLite terpisah dari DB kamus (`bejelujor.db`).
class BejelujorDatabase {
  BejelujorDatabase._(this._db);

  final Database _db;
  static const _dbName = 'bejelujor.db';
  static const _schemaVersion = 5;

  static Completer<Database>? _opening;

  static Future<BejelujorDatabase> open() async {
    if (_opening != null) {
      final db = await _opening!.future;
      return BejelujorDatabase._(db);
    }
    _opening = Completer<Database>();
    try {
      final dir = await getDatabasesPath();
      final path = p.join(dir, _dbName);
      final db = await openDatabase(
        path,
        version: _schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createV1(db);
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          await migrateSchema(db, oldVersion, newVersion);
        },
      );
      _opening!.complete(db);
      return BejelujorDatabase._(db);
    } catch (e, st) {
      _opening!.completeError(e, st);
      _opening = null;
      rethrow;
    }
  }

  Database get raw => _db;

  /// Jalur upgrade yang sama dengan `onUpgrade`. Dipakai juga oleh test migrasi.
  static Future<void> migrateSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    for (var v = oldVersion + 1; v <= newVersion; v++) {
      await _migrate(db, v);
    }
  }

  /// Hanya untuk test: skema penuh di memori, tanpa path_provider.
  static Future<BejelujorDatabase> openInMemoryForTest() async {
    final db = await openDatabase(
      inMemoryDatabasePath,
      version: _schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createV1(db);
      },
    );
    return BejelujorDatabase._(db);
  }

  static Future<void> _createV1(Database db) async {
    await db.execute('''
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
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_trees_owner ON trees(owner_user_id);',
    );
    await db.execute('''
CREATE TABLE IF NOT EXISTS bejelujor_meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
''');
    await db.execute('''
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
''');
    await db.execute('CREATE INDEX idx_persons_tree ON persons(tree_id);');
    await db.execute('''
CREATE TABLE families (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  partner1_id TEXT,
  partner2_id TEXT,
  relation_status TEXT,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''');
    await db.execute('CREATE INDEX idx_families_tree ON families(tree_id);');
    await db.execute('''
CREATE TABLE family_children (
  family_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  pedigree TEXT NOT NULL DEFAULT 'birth',
  sort_order INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (family_id, person_id),
  FOREIGN KEY (family_id) REFERENCES families(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''');
    await db.execute('''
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
''');
    await db.execute('''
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
''');
    await db.execute('''
CREATE TABLE person_contacts (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  kind TEXT NOT NULL,
  value TEXT NOT NULL,
  label TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''');
    await _addV3Schema(db);
    await _addV4Schema(db);
    await _addV5Schema(db);
  }

  static Future<void> _migrate(Database db, int targetVersion) async {
    if (targetVersion == 1) {
      await _createV1(db);
    }
    if (targetVersion == 2) {
      await db.execute('ALTER TABLE trees ADD COLUMN owner_user_id TEXT');
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_trees_owner ON trees(owner_user_id);',
      );
      await db.execute('''
CREATE TABLE IF NOT EXISTS bejelujor_meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
''');
    }
    if (targetVersion == 3) {
      await _addV3Schema(db);
    }
    if (targetVersion == 4) {
      await _addV4Schema(db);
    }
    if (targetVersion == 5) {
      await _addV5Schema(db);
    }
  }

  /// Kolom mode online, tombstone `deleted_at`, dan outbox sinkronisasi.
  /// Dipanggil dari `_createV1` (instalasi baru) dan `_migrate` (v2 -> v3).
  static Future<void> _addV3Schema(Database db) async {
    await db.execute(
      "ALTER TABLE trees ADD COLUMN storage_mode TEXT NOT NULL DEFAULT 'local' "
      "CHECK (storage_mode IN ('local', 'online'))",
    );
    await db.execute('ALTER TABLE trees ADD COLUMN remote_rev INTEGER');
    await db.execute('ALTER TABLE trees ADD COLUMN my_role TEXT');
    for (final table in [
      'persons',
      'families',
      'family_children',
      'events',
      'media',
    ]) {
      await db.execute('ALTER TABLE $table ADD COLUMN deleted_at TEXT');
    }
    await db.execute('''
CREATE TABLE IF NOT EXISTS sync_outbox (
  op_id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  entity TEXT NOT NULL,
  entity_key TEXT NOT NULL,
  action TEXT NOT NULL,
  fields_json TEXT,
  created_at TEXT NOT NULL,
  attempts INTEGER NOT NULL DEFAULT 0,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_outbox_tree ON sync_outbox(tree_id, created_at);',
    );
  }

  /// Tabel petuturan panggilan kekerabatan per orang (Phase 0 Bejelujur pro).
  /// Multi-baris free text, tombstone sinkron dengan `person_appellations`
  /// online di server (`bj_person_appellations`).
  static Future<void> _addV4Schema(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS person_appellations (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  value TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_person_appellations_tree_person '
      'ON person_appellations(tree_id, person_id);',
    );
  }

  /// Nama terstruktur + tanggal GEDCOM-compliant (Phase 1).
  /// `persons.name` tetap sebagai cache tampilan; `events.date_text` tetap
  /// sebagai catatan mentah.
  static Future<void> _addV5Schema(Database db) async {
    for (final col in [
      'given',
      'surname',
      'prefix',
      'suffix',
      'nickname',
    ]) {
      await db.execute('ALTER TABLE persons ADD COLUMN $col TEXT');
    }
    await db.execute('ALTER TABLE events ADD COLUMN date_kind TEXT');
    await db.execute('ALTER TABLE events ADD COLUMN date_from TEXT');
    await db.execute('ALTER TABLE events ADD COLUMN date_to TEXT');
  }
}
