import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// SQLite terpisah dari DB kamus (`bejelujor.db`).
class BejelujorDatabase {
  BejelujorDatabase._(this._db);

  final Database _db;
  static const _dbName = 'bejelujor.db';
  static const _schemaVersion = 2;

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
          for (var v = oldVersion + 1; v <= newVersion; v++) {
            await _migrate(db, v);
          }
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
  }
}
