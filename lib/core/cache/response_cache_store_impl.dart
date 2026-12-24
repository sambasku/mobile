import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'cache_entry.dart';
import 'cache_policy.dart';
import 'response_cache_store.dart';

/// Persist L1 via sqflite (§5.4.1 MOBILE_LOCAL_STRATEGI).
///
/// Body tinggal di disk dan hanya dibaca saat diminta. Metadata dimuat ke
/// [_index] saat [open], jadi API sinkron ([listMeta], [entryCount],
/// [totalBytes]) tidak menyentuh DB.
///
/// Tiap operasi memperbarui [_index] secara sinkron tepat sebelum
/// mengantrikan perintah DB. sqflite menjalankan antrean berurutan, jadi
/// keduanya tetap selaras walau dipanggil paralel.
class ResponseCacheStoreImpl implements ResponseCacheStore {
  ResponseCacheStoreImpl({
    this.maxBudgetBytes = CachePolicy.maxBudgetBytes,
    @visibleForTesting this._databasePath,
    @visibleForTesting Future<Directory> Function()? legacyHiveDirectory,
  }) : _legacyHiveDirectory =
           legacyHiveDirectory ?? getApplicationDocumentsDirectory;

  static const databaseFileName = 'response_cache.db';
  static const tableName = 'cache_entry';

  /// Sisa penyimpanan Hive versi lama, dihapus saat [open].
  static const legacyHiveFileNames = [
    'response_cache_index.hive',
    'response_cache_index.hivec',
    'response_cache_index.lock',
    'response_cache_body.hive',
    'response_cache_body.hivec',
    'response_cache_body.lock',
  ];

  static const _touchFlushDelay = Duration(seconds: 1);

  /// Batas variabel SQL per perintah (SQLite lama: 999).
  static const _deleteChunkSize = 500;

  /// CursorWindow Android menolak baris di atas ~2 MB, jadi body besar dibaca
  /// per potongan. 256 Ki karakter paling banyak 1 MB UTF-8.
  static const _bodyChunkChars = 256 * 1024;

  static const _recentBodyMaxEntries = 20;
  static const _recentBodyMaxBytes = 256 * 1024;

  final int maxBudgetBytes;
  final String? _databasePath;
  final Future<Directory> Function() _legacyHiveDirectory;

  Database? _db;
  bool _opened = false;
  Future<void>? _opening;

  final Map<String, CacheEntryMeta> _index = {};
  int _totalBytes = 0;

  /// Body terakhir yang dibaca/ditulis, hanya untuk [peek].
  final LinkedHashMap<String, String> _recentBodies = LinkedHashMap();

  final Set<String> _touchedKeys = {};
  Timer? _touchTimer;

  bool get isOpen => _opened;

  @visibleForTesting
  Database get database => _database;

  /// Selesai setelah pembersihan file Hive lama tuntas.
  @visibleForTesting
  Future<void> legacyCleanup = Future.value();

  Database get _database {
    final db = _db;
    if (db == null || !db.isOpen) {
      throw StateError('ResponseCacheStore belum open()');
    }
    return db;
  }

  @override
  Future<void> open() {
    if (_opened) return Future.value();
    return _opening ??= _open().whenComplete(() => _opening = null);
  }

  Future<void> _open() async {
    final path =
        _databasePath ?? p.join(await getDatabasesPath(), databaseFileName);
    try {
      await _openAndLoad(path);
    } on DatabaseException catch (e) {
      // Isinya cuma cache: file rusak lebih baik dibuat ulang.
      debugPrint('ResponseCacheStore: DB rusak, buat ulang: $e');
      await _db?.close();
      await deleteDatabase(path);
      await _openAndLoad(path);
    }
    _opened = true;
    legacyCleanup = _deleteLegacyHiveFiles();
    unawaited(legacyCleanup);
  }

  Future<void> _openAndLoad(String path) async {
    final db = _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        // `body` sengaja kolom terakhir: SQLite harus menelusuri overflow page
        // body untuk membaca kolom sesudahnya, jadi memuat metadata akan ikut
        // membaca seluruh isi cache.
        await db.execute('''
          CREATE TABLE $tableName (
            key TEXT PRIMARY KEY,
            cached_at INTEGER NOT NULL,
            last_access INTEGER NOT NULL,
            size_bytes INTEGER NOT NULL,
            scope TEXT NOT NULL,
            schema_version INTEGER NOT NULL,
            body TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_cache_last_access ON $tableName(last_access)',
        );
        await db.execute(
          'CREATE INDEX idx_cache_scope ON $tableName(scope)',
        );
      },
    );

    _clearMemory();
    final rows = await db.query(tableName, columns: CacheEntryMeta.columns);
    final metas = [for (final row in rows) CacheEntryMeta.fromRow(row)];
    final valid = metas.every(
      (m) => m != null && m.schemaVersion == CachePolicy.schemaVersion,
    );
    if (!valid) {
      debugPrint(
        'ResponseCacheStore: schema mismatch → wipeAll '
        '(expected ${CachePolicy.schemaVersion})',
      );
      await db.delete(tableName);
      return;
    }
    for (final meta in metas.nonNulls) {
      _setMeta(meta);
    }
  }

  Future<void> _deleteLegacyHiveFiles() async {
    try {
      final dir = await _legacyHiveDirectory();
      for (final name in legacyHiveFileNames) {
        final file = File(p.join(dir.path, name));
        if (await file.exists()) await file.delete();
      }
    } catch (e) {
      debugPrint('ResponseCacheStore: gagal hapus sisa Hive: $e');
    }
  }

  @visibleForTesting
  Future<void> close() async {
    if (!_opened) return;
    await _flushTouched();
    _opened = false;
    _clearMemory();
    await _db?.close();
    _db = null;
  }

  @override
  Future<CacheEntry?> get(String key) async {
    // Belum open (mis. widget test tanpa initResponseCacheStore) → treat as miss
    // supaya CachedJsonClient tetap bisa fetch via Dio.
    if (!_opened) return null;
    final db = _database;
    final meta = _index[key];
    if (meta == null) return null;

    final touched = meta.copyWith(lastAccess: DateTime.now().toUtc());
    _setMeta(touched);
    _scheduleTouch(key);

    final body = await _readBody(db, touched);
    if (body == null) {
      // Index/body tidak selaras - bersihkan, kecuali entri sudah diganti
      // operasi lain selagi menunggu DB.
      if (identical(_index[key], touched)) await delete(key);
      return null;
    }
    if (identical(_index[key], touched)) _rememberBody(touched, body);
    return CacheEntry.fromMeta(touched, body);
  }

  @override
  Future<void> put({
    required String key,
    required String body,
    CacheScope scope = CacheScope.public,
  }) async {
    if (!_opened) return;
    final db = _database;
    final now = DateTime.now().toUtc();
    final meta = CacheEntryMeta(
      key: key,
      cachedAt: now,
      lastAccess: now,
      sizeBytes: utf8.encode(body).length,
      scope: scope,
      schemaVersion: CachePolicy.schemaVersion,
    );
    _setMeta(meta);
    _rememberBody(meta, body);
    final evicted = _evictToBudget();

    try {
      await db.transaction((txn) async {
        await txn.insert(
          tableName,
          CacheEntry.fromMeta(meta, body).toRow(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await _deleteKeys(txn, evicted);
      });
    } catch (_) {
      // Transaksi batal: isi DB tidak lagi cocok dengan index memori.
      if (identical(_index[key], meta)) _removeMeta(key);
      rethrow;
    }
  }

  @override
  Future<void> delete(String key) async {
    if (!_opened) return;
    final db = _database;
    _removeMeta(key);
    await _deleteKeys(db, [key]);
  }

  @override
  Future<void> deleteByPrefix(String prefix) async {
    if (!_opened) return;
    final db = _database;
    _index.keys
        .where((k) => k.startsWith(prefix))
        .toList(growable: false)
        .forEach(_removeMeta);
    // Bukan LIKE: `_` dan `%` di kunci akan dibaca sebagai wildcard.
    await db.delete(
      tableName,
      where: 'substr(key, 1, length(?1)) = ?1',
      whereArgs: [prefix],
    );
  }

  @override
  Future<void> wipeScope(CacheScope scope) async {
    if (!_opened) return;
    final db = _database;
    _index.values
        .where((m) => m.scope == scope)
        .map((m) => m.key)
        .toList(growable: false)
        .forEach(_removeMeta);
    await db.delete(tableName, where: 'scope = ?', whereArgs: [scope.name]);
  }

  @override
  Future<void> wipeAll() async {
    if (!_opened) return;
    final db = _database;
    _clearMemory();
    await db.delete(tableName);
  }

  @override
  List<CacheEntryMeta> listMeta() {
    if (!_opened) return const [];
    return _index.values.toList()
      ..sort((a, b) => b.lastAccess.compareTo(a.lastAccess));
  }

  @override
  CacheEntry? peek(String key) {
    if (!_opened) return null;
    final meta = _index[key];
    final body = _recentBodies[key];
    if (meta == null || body == null || body.isEmpty) return null;
    return CacheEntry.fromMeta(meta, body);
  }

  @override
  Future<CacheEntry?> peekAsync(String key) async {
    if (!_opened) return null;
    final db = _database;
    final meta = _index[key];
    if (meta == null) return null;
    final body = await _readBody(db, meta);
    return body == null ? null : CacheEntry.fromMeta(meta, body);
  }

  @override
  int get entryCount => _opened ? _index.length : 0;

  @override
  int get totalBytes => _opened ? _totalBytes : 0;

  /// `null` jika baris tidak ada atau body kosong.
  Future<String?> _readBody(Database db, CacheEntryMeta meta) async {
    final String body;
    if (meta.sizeBytes <= _bodyChunkChars) {
      final rows = await db.query(
        tableName,
        columns: const ['body'],
        where: 'key = ?',
        whereArgs: [meta.key],
      );
      final raw = rows.isEmpty ? null : rows.first['body'];
      body = raw is String ? raw : '';
    } else {
      // Satu transaksi supaya potongan tidak tercampur dengan put() lain.
      body = await db.transaction((txn) async {
        final buffer = StringBuffer();
        for (var start = 1; ; start += _bodyChunkChars) {
          final rows = await txn.rawQuery(
            'SELECT substr(body, ?, ?) AS part FROM $tableName WHERE key = ?',
            [start, _bodyChunkChars, meta.key],
          );
          final part = rows.isEmpty ? null : rows.first['part'];
          if (part is! String || part.isEmpty) break;
          buffer.write(part);
        }
        return buffer.toString();
      });
    }
    return body.isEmpty ? null : body;
  }

  /// Buang entri `lastAccess` tertua dari index memori sampai total masuk
  /// budget. Mengembalikan kunci yang harus ikut dihapus dari DB.
  List<String> _evictToBudget() {
    if (_totalBytes <= maxBudgetBytes) return const [];
    final oldestFirst = _index.values.toList()
      ..sort((a, b) => a.lastAccess.compareTo(b.lastAccess));
    final evicted = <String>[];
    for (final meta in oldestFirst) {
      if (_totalBytes <= maxBudgetBytes) break;
      _removeMeta(meta.key);
      evicted.add(meta.key);
    }
    return evicted;
  }

  Future<void> _deleteKeys(DatabaseExecutor db, List<String> keys) async {
    for (var i = 0; i < keys.length; i += _deleteChunkSize) {
      final chunk = keys.skip(i).take(_deleteChunkSize).toList();
      final marks = List.filled(chunk.length, '?').join(',');
      await db.delete(
        tableName,
        where: 'key IN ($marks)',
        whereArgs: chunk,
      );
    }
  }

  /// `last_access` ditulis menyusul supaya [get] tidak menunggu tulis disk.
  void _scheduleTouch(String key) {
    _touchedKeys.add(key);
    _touchTimer ??= Timer(_touchFlushDelay, () => unawaited(_flushTouched()));
  }

  Future<void> _flushTouched() async {
    _touchTimer?.cancel();
    _touchTimer = null;
    final db = _db;
    final metas = [for (final key in _touchedKeys) ?_index[key]];
    _touchedKeys.clear();
    if (db == null || !db.isOpen || metas.isEmpty) return;
    final batch = db.batch();
    for (final meta in metas) {
      batch.update(
        tableName,
        {'last_access': meta.lastAccess.millisecondsSinceEpoch},
        where: 'key = ?',
        whereArgs: [meta.key],
      );
    }
    try {
      await batch.commit(noResult: true);
    } catch (e) {
      debugPrint('ResponseCacheStore: gagal simpan last_access: $e');
    }
  }

  void _setMeta(CacheEntryMeta meta) {
    _totalBytes += meta.sizeBytes - (_index[meta.key]?.sizeBytes ?? 0);
    _index[meta.key] = meta;
  }

  void _removeMeta(String key) {
    _totalBytes -= _index.remove(key)?.sizeBytes ?? 0;
    _recentBodies.remove(key);
    _touchedKeys.remove(key);
  }

  void _rememberBody(CacheEntryMeta meta, String body) {
    _recentBodies.remove(meta.key);
    if (meta.sizeBytes > _recentBodyMaxBytes) return;
    _recentBodies[meta.key] = body;
    if (_recentBodies.length > _recentBodyMaxEntries) {
      _recentBodies.remove(_recentBodies.keys.first);
    }
  }

  void _clearMemory() {
    _touchTimer?.cancel();
    _touchTimer = null;
    _touchedKeys.clear();
    _index.clear();
    _recentBodies.clear();
    _totalBytes = 0;
  }
}
