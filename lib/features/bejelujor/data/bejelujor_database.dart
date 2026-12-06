import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart' as plain show databaseFactory;
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'bejelujor_db_key.dart';

/// SQLite terpisah dari DB kamus (`bejelujor.db`).
///
/// Phase 7E: at-rest SQLCipher. Kamus tetap `package:sqflite` polos.
class BejelujorDatabase {
  BejelujorDatabase._(this._db);

  final Database _db;
  static const _dbName = 'bejelujor.db';
  static const _migratingName = 'bejelujor.db.migrating';
  static const _schemaVersion = 12;

  static Completer<Database>? _opening;
  static BejelujorDbKey _keys = BejelujorDbKey();

  /// Inject key store (test).
  static void debugSetKeyStore(BejelujorDbKey keys) => _keys = keys;

  static Future<BejelujorDatabase> open() async {
    if (_opening != null) {
      final db = await _opening!.future;
      return BejelujorDatabase._(db);
    }
    _opening = Completer<Database>();
    try {
      final dir = await getDatabasesPath();
      final path = p.join(dir, _dbName);
      final passphrase = await _keys.getOrCreatePassphrase();
      final ready = await _keys.isCipherReady();
      final plainExists = await File(path).exists();

      if (!ready && plainExists) {
        await _migratePlainToCipher(
          plainPath: path,
          passphrase: passphrase,
        );
      }

      final db = await _openCipher(path, passphrase);
      if (!ready) await _keys.markCipherReady();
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

  /// Hanya untuk test: skema penuh di memori, tanpa path_provider / cipher.
  ///
  /// Pakai `sqflite.databaseFactory` (ffi di test), bukan factory SQLCipher
  /// yang tidak punya setter dan butuh platform channel.
  static Future<BejelujorDatabase> openInMemoryForTest() async {
    final db = await plain.databaseFactory.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: _schemaVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createV1(db);
        },
      ),
    );
    return BejelujorDatabase._(db);
  }

  static Future<Database> _openCipher(String path, String passphrase) {
    return openDatabase(
      path,
      password: passphrase,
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
  }

  /// Plaintext `bejelujor.db` → encrypted (satu kali).
  static Future<void> _migratePlainToCipher({
    required String plainPath,
    required String passphrase,
  }) async {
    final migratingPath = p.join(p.dirname(plainPath), _migratingName);
    final migrating = File(migratingPath);
    if (await migrating.exists()) {
      await migrating.delete();
    }

    // SQLCipher buka file polos tanpa password.
    final plain = await openDatabase(
      plainPath,
      version: _schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await migrateSchema(db, oldVersion, newVersion);
      },
    );

    final enc = await _openCipher(migratingPath, passphrase);
    try {
      await _copyAllUserTables(from: plain, to: enc);
    } finally {
      await plain.close();
      await enc.close();
    }

    final plainFile = File(plainPath);
    final bakPath = '$plainPath.bak';
    if (await File(bakPath).exists()) {
      await File(bakPath).delete();
    }
    await plainFile.rename(bakPath);
    await migrating.rename(plainPath);
    await File(bakPath).delete();
  }

  static Future<void> _copyAllUserTables({
    required Database from,
    required Database to,
  }) async {
    final tables = await from.rawQuery(
      "SELECT name FROM sqlite_master "
      "WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' "
      "AND name NOT LIKE 'android_%' "
      "ORDER BY name",
    );
    // Nonaktifkan FK saat salin agar urutan tabel bebas.
    await to.execute('PRAGMA foreign_keys = OFF');
    try {
      for (final row in tables) {
        final name = row['name']?.toString();
        if (name == null || name.isEmpty) continue;
        final rows = await from.query(name);
        if (rows.isEmpty) continue;
        final batch = to.batch();
        for (final data in rows) {
          batch.insert(
            name,
            data,
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        await batch.commit(noResult: true);
      }
    } finally {
      await to.execute('PRAGMA foreign_keys = ON');
    }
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
    await _addV6Schema(db);
    await _addV7Schema(db);
    await _addV8Schema(db);
    await _addV9Schema(db);
    await _addV10Schema(db);
    await _addV11Schema(db);
    await _addV12Schema(db);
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
    if (targetVersion == 6) {
      await _addV6Schema(db);
    }
    if (targetVersion == 7) {
      await _addV7Schema(db);
    }
    if (targetVersion == 8) {
      await _addV8Schema(db);
    }
    if (targetVersion == 9) {
      await _addV9Schema(db);
    }
    if (targetVersion == 10) {
      await _addV10Schema(db);
    }
    if (targetVersion == 11) {
      await _addV11Schema(db);
    }
    if (targetVersion == 12) {
      await _addV12Schema(db);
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

  /// Galeri media kaya (Phase 2): metadata + tag siapa di foto.
  /// `person_id` jadi nullable (foto keluarga tanpa subjek utama) lewat
  /// rebuild tabel - SQLite tidak bisa drop NOT NULL.
  static Future<void> _addV6Schema(Database db) async {
    await db.execute('PRAGMA foreign_keys = OFF');
    await db.execute('''
CREATE TABLE media_v6 (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT,
  local_path TEXT NOT NULL,
  mime TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_primary INTEGER NOT NULL DEFAULT 0,
  kind TEXT NOT NULL DEFAULT 'image',
  caption TEXT,
  taken_at TEXT,
  taken_kind TEXT,
  place_text TEXT,
  source TEXT,
  upload_state TEXT NOT NULL DEFAULT 'local',
  remote_url TEXT,
  size_bytes INTEGER,
  width INTEGER,
  height INTEGER,
  duration_ms INTEGER,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''');
    await db.execute('''
INSERT INTO media_v6 (
  id, tree_id, person_id, local_path, mime, sort_order, is_primary,
  kind, caption, taken_at, taken_kind, place_text, source, upload_state,
  remote_url, size_bytes, width, height, duration_ms,
  created_at, updated_at, deleted_at
)
SELECT
  id, tree_id, person_id, local_path, mime, sort_order, is_primary,
  'image', NULL, NULL, NULL, NULL, NULL, 'local',
  NULL, NULL, NULL, NULL, NULL,
  created_at, updated_at, deleted_at
FROM media;
''');
    await db.execute('DROP TABLE media');
    await db.execute('ALTER TABLE media_v6 RENAME TO media');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_media_tree_person '
      'ON media(tree_id, person_id);',
    );

    await db.execute('''
CREATE TABLE IF NOT EXISTS media_tags (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  media_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  bbox_x REAL,
  bbox_y REAL,
  bbox_w REAL,
  bbox_h REAL,
  note TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (media_id) REFERENCES media(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_media_tags_media '
      'ON media_tags(tree_id, media_id);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_media_tags_person '
      'ON media_tags(tree_id, person_id);',
    );
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Tempat terstruktur + Nominatim (Phase 3).
  /// `events.place` tetap sebagai fallback teks bebas / belum ter-geocode.
  static Future<void> _addV7Schema(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS places (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  display_name TEXT NOT NULL,
  short_label TEXT NOT NULL,
  lat REAL NOT NULL,
  lng REAL NOT NULL,
  country_code TEXT,
  admin1 TEXT,
  admin2 TEXT,
  osm_type TEXT,
  osm_id TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_places_tree ON places(tree_id);',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_places_osm '
      'ON places(tree_id, osm_type, osm_id);',
    );
    await db.execute('ALTER TABLE events ADD COLUMN place_id TEXT');
  }

  /// Life events GEDCOM: `title` = TYPE (`EVEN`) / deskripsi (`GRAD`/`OCCU`).
  static Future<void> _addV8Schema(Database db) async {
    await db.execute('ALTER TABLE events ADD COLUMN title TEXT');
  }

  /// Phase 6B: cara kawin di family (`resmi`/`adat`/`siri`/…).
  static Future<void> _addV9Schema(Database db) async {
    await db.execute('ALTER TABLE families ADD COLUMN marriage_kind TEXT');
  }

  /// Phase 6C: gelar adat multi-baris per orang (`bj_person_titles` online).
  static Future<void> _addV10Schema(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS person_titles (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  title TEXT NOT NULL,
  granted_by TEXT,
  note TEXT,
  sort_order INTEGER NOT NULL DEFAULT 0,
  date_text TEXT,
  date_kind TEXT,
  date_from TEXT,
  date_to TEXT,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_person_titles_tree_person '
      'ON person_titles(tree_id, person_id);',
    );
  }

  /// Phase 6D: katalog marga flat + link orang (`bj_clans` / `bj_person_clans`).
  static Future<void> _addV11Schema(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS clans (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  name TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_clans_tree ON clans(tree_id);',
    );
    await db.execute('''
CREATE TABLE IF NOT EXISTS person_clans (
  id TEXT PRIMARY KEY,
  tree_id TEXT NOT NULL,
  person_id TEXT NOT NULL,
  clan_id TEXT NOT NULL,
  acquired_kind TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL,
  deleted_at TEXT,
  FOREIGN KEY (tree_id) REFERENCES trees(id) ON DELETE CASCADE,
  FOREIGN KEY (person_id) REFERENCES persons(id) ON DELETE CASCADE,
  FOREIGN KEY (clan_id) REFERENCES clans(id) ON DELETE CASCADE
);
''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_person_clans_tree_person '
      'ON person_clans(tree_id, person_id);',
    );
  }

  /// Link person → profil SambasKu anggota pohon (`bj_persons.linked_user_id`).
  static Future<void> _addV12Schema(Database db) async {
    await db.execute('ALTER TABLE persons ADD COLUMN linked_user_id TEXT');
    await db.execute(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_persons_linked_user '
      'ON persons(tree_id, linked_user_id) '
      'WHERE linked_user_id IS NOT NULL AND deleted_at IS NULL',
    );
  }
}
