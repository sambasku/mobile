import 'dart:async';
import 'dart:convert';

import 'package:sqflite_sqlcipher/sqflite.dart';

import 'bejelujor_database.dart';
import 'bejelujor_media_storage.dart';
import 'bejelujor_sync_api.dart';

/// Mesin sinkronisasi silsilah online: pull (cursor rev), flush (outbox), dan
/// debounce. Pull dan flush berjalan berurutan lewat satu antrean per engine,
/// supaya pull tidak membaca outbox yang sedang dihapus flush.
class BejelujorSyncEngine {
  BejelujorSyncEngine({
    required this.db,
    required this.api,
    this.debounce = const Duration(seconds: 2),
  });

  final BejelujorDatabase db;
  final BejelujorSyncApi api;
  final Duration debounce;

  static const _flushBatch = 200;

  /// Kode yang berarti tree tidak lagi bisa diakses: cache lokal dihapus.
  static const _purgeCodes = {'FORBIDDEN_ROLE', 'TREE_NOT_FOUND'};

  final _notices = StreamController<String>.broadcast();
  final _activity = StreamController<String>.broadcast();
  final _conflicts =
      StreamController<({String treeId, List<BejelujorPushConflict> items})>.broadcast();
  final _running = <String, int>{};
  final _timers = <String, Timer>{};
  Future<void> _tail = Future<void>.value();

  /// Kode error untuk ditampilkan singkat ke user. UI memetakannya ke ARB.
  Stream<String> get notices => _notices.stream;

  /// treeId setiap kali pull atau flush mulai dan selesai.
  Stream<String> get activity => _activity.stream;

  /// Konflik LWW dari push (Phase 5C). UI tampilkan banner + diff.
  Stream<({String treeId, List<BejelujorPushConflict> items})> get conflicts =>
      _conflicts.stream;

  /// True selama pull atau flush untuk [treeId] berjalan.
  bool isSyncing(String treeId) => (_running[treeId] ?? 0) > 0;

  Database get _raw => db.raw;

  Future<void> pull(String treeId) =>
      _track(treeId, () => _serial(() => _pull(treeId)));

  Future<void> flush(String treeId) =>
      _track(treeId, () => _serial(() => _flush(treeId)));

  /// True kalau rev server lebih baru dari `remote_rev` lokal (ada perubahan
  /// peer yang belum di-pull). Error jaringan / 404 = false (diam).
  Future<bool> hasRemoteChanges(String treeId) async {
    try {
      final local = (await _treeRow(treeId))?['remote_rev'] as int? ?? 0;
      final remote = await api.fetchRev(treeId);
      return remote > local;
    } catch (_) {
      return false;
    }
  }

  /// Tarik perubahan server, lalu kirim perubahan lokal. `null` = sukses;
  /// selain itu kode error untuk UI. Tetap [notices] lewat [_report].
  Future<String?> syncNowForUi(String treeId) async {
    try {
      await pull(treeId);
      await flush(treeId);
      return null;
    } on BejelujorSyncException catch (e) {
      _report(e);
      return e.code;
    } catch (error) {
      _report(error);
      return 'UNKNOWN';
    }
  }

  /// Seperti [syncNowForUi], plus info untuk UI: [changed] = cache lokal
  /// mungkin berubah (rev naik atau ada outbox yang dikirim, jadi graf perlu
  /// dimuat ulang), [gone] = silsilah sudah dihapus dari cache (akses dicabut).
  Future<({String? code, bool changed, bool gone})> syncNowReport(
    String treeId,
  ) async {
    final before = await _treeRow(treeId);
    final hadPending =
        Sqflite.firstIntValue(
          await _raw.rawQuery(
            'SELECT COUNT(*) FROM sync_outbox WHERE tree_id = ?',
            [treeId],
          ),
        )! >
        0;
    final code = await syncNowForUi(treeId);
    final after = await _treeRow(treeId);
    if (after == null) return (code: code, changed: false, gone: true);
    int rev(Map<String, Object?>? row) => (row?['remote_rev'] as int?) ?? 0;
    final changed = hadPending || rev(before) != rev(after);
    return (code: code, changed: changed, gone: false);
  }

  /// Tarik perubahan server, lalu kirim perubahan lokal. Error tidak dilempar
  /// ke pemanggil (mis. saat dibuka dari UI); dilaporkan lewat [notices].
  Future<void> syncNow(String treeId) async {
    await syncNowForUi(treeId);
  }

  Future<void> _track(String treeId, Future<void> Function() task) async {
    _running[treeId] = (_running[treeId] ?? 0) + 1;
    _emitActivity(treeId);
    try {
      await task();
    } finally {
      final left = (_running[treeId] ?? 1) - 1;
      if (left == 0) {
        _running.remove(treeId);
      } else {
        _running[treeId] = left;
      }
      _emitActivity(treeId);
    }
  }

  /// Engine bisa di-dispose saat task masih jalan; jangan tulis ke stream tertutup.
  void _emitActivity(String treeId) {
    if (!_activity.isClosed) _activity.add(treeId);
  }

  /// Jadwalkan flush setelah [debounce]. Panggilan baru mengatur ulang timer.
  void scheduleFlush(String treeId) {
    _timers[treeId]?.cancel();
    _timers[treeId] = Timer(debounce, () {
      _timers.remove(treeId);
      flush(treeId).catchError(_report);
    });
  }

  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _notices.close();
    _activity.close();
    _conflicts.close();
  }

  Future<T> _serial<T>(Future<T> Function() task) {
    final run = _tail.then((_) => task());
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }

  void _report(Object error) {
    _notices.add(error is BejelujorSyncException ? error.code : 'UNKNOWN');
  }

  Future<void> _pull(String treeId) async {
    try {
      final tree = await _treeRow(treeId);
      if (tree == null) return;
      var since = (tree['remote_rev'] as int?) ?? 0;
      while (true) {
        final page = await api.pull(treeId, since: since);
        await _raw.transaction((txn) async {
          final pending = await _pendingKeys(txn, treeId);
          await _applyRows(txn, treeId, page.rows, pending);
          // remote_rev hanya naik setelah halaman terakhir, supaya halaman
          // yang terputus diulang dari cursor lama (idempoten).
          if (!page.hasMore) {
            final title = page.title;
            await txn.update(
              'trees',
              {
                'remote_rev': page.rev,
                'my_role': page.myRole,
                // Judul yang belum terkirim tetap menang atas server.
                if (title != null && !pending.contains('tree|$treeId'))
                  'title': title,
              },
              where: 'id = ?',
              whereArgs: [treeId],
            );
          }
        });
        if (!page.hasMore) return;
        final next = page.nextSince;
        if (next == null) throw BejelujorSyncException('INVALID_RESPONSE');
        since = next;
      }
    } on BejelujorSyncException catch (e) {
      await _handleAccessError(treeId, e);
    }
  }

  Future<void> _flush(String treeId) async {
    try {
      var repull = false;
      var wroteAhead = false;
      while (true) {
        final rows = await _raw.query(
          'sync_outbox',
          where: 'tree_id = ?',
          whereArgs: [treeId],
          orderBy: 'created_at, op_id',
          limit: _flushBatch,
        );
        if (rows.isEmpty) break;
        final baseRev = (await _treeRow(treeId))?['remote_rev'] as int? ?? 0;
        final result = await api.push(treeId, [
          for (final row in rows) _toWire(row, baseRev),
        ]);
        if (result.rev > baseRev) wroteAhead = true;

        final answered = {
          ...result.applied,
          for (final r in result.rejected) r.opId,
        };
        final done = [
          for (final row in rows)
            if (answered.contains(row['op_id'])) row['op_id']! as String,
        ];
        // Server tidak menjawab satu pun op ini: berhenti agar tidak looping.
        if (done.isEmpty) break;

        await _raw.transaction((txn) async {
          for (final opId in done) {
            await txn.delete(
              'sync_outbox',
              where: 'op_id = ?',
              whereArgs: [opId],
            );
          }
        });
        if (result.rejected.isNotEmpty) {
          repull = true;
          for (final code in result.rejected.map((r) => r.code).toSet()) {
            _notices.add(code);
          }
        }
        if (result.conflicted.isNotEmpty && !_conflicts.isClosed) {
          _conflicts.add((treeId: treeId, items: result.conflicted));
        }
      }
      if (repull) {
        // Entity yang ditolak diambil ulang dari server lewat pull penuh.
        await _raw.update(
          'trees',
          {'remote_rev': 0},
          where: 'id = ?',
          whereArgs: [treeId],
        );
        await _pull(treeId);
      } else if (wroteAhead) {
        // Ambil baris peer yang masuk sebelum/saat push kita, supaya
        // remote_rev ikut naik dan indikator remote tidak palsu.
        await _pull(treeId);
      }
    } on BejelujorSyncException catch (e) {
      await _handleAccessError(treeId, e);
    }
  }

  /// Revoke editor/viewer: hapus cache lokal. Owner: jangan hapus (satu-satunya
  /// salinan di HP) - cukup notice supaya hub tidak kosong palsu.
  Future<void> _handleAccessError(
    String treeId,
    BejelujorSyncException e,
  ) async {
    if (!_purgeCodes.contains(e.code)) throw e;
    final role = (await _treeRow(treeId))?['my_role']?.toString();
    if (role != 'owner') {
      await _purgeTree(treeId);
    }
    _notices.add(e.code);
  }

  Future<Map<String, Object?>?> _treeRow(String treeId) async {
    final rows = await _raw.query(
      'trees',
      columns: ['remote_rev', 'my_role'],
      where: 'id = ?',
      whereArgs: [treeId],
    );
    return rows.isEmpty ? null : rows.single;
  }

  /// `entity|key` untuk setiap op tertunda. family_child memakai
  /// `family_child|familyId|personId`.
  Future<Set<String>> _pendingKeys(DatabaseExecutor txn, String treeId) async {
    final rows = await txn.query(
      'sync_outbox',
      columns: ['entity', 'entity_key'],
      where: 'tree_id = ?',
      whereArgs: [treeId],
    );
    return {for (final r in rows) '${r['entity']}|${r['entity_key']}'};
  }

  /// Urutan tulis: orang, keluarga, anak, lalu event (FK ke orang dan keluarga).
  Future<void> _applyRows(
    Transaction txn,
    String treeId,
    Map<String, List<Map<String, Object?>>> rows,
    Set<String> pending,
  ) async {
    for (final r in rows['persons'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('person|${r['id']}')) continue;
      await _upsert(
        txn,
        'persons',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'name',
            'given',
            'surname',
            'prefix',
            'suffix',
            'nickname',
            'sex',
            'is_living',
            'notes',
            'linked_user_id',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
    for (final r in rows['families'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('family|${r['id']}')) continue;
      await _upsert(
        txn,
        'families',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'partner1_id',
            'partner2_id',
            'relation_status',
            'marriage_kind',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
    for (final r in rows['family_children'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains(
        'family_child|${r['family_id']}|${r['person_id']}',
      )) {
        continue;
      }
      await _upsert(
        txn,
        'family_children',
        ['family_id', 'person_id'],
        _pick(r, const [
          'family_id',
          'person_id',
          'pedigree',
          'sort_order',
          'deleted_at',
        ]),
      );
    }
    for (final r in rows['events'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('event|${r['id']}')) continue;
      await _upsert(
        txn,
        'events',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'person_id',
            'family_id',
            'type',
            'title',
            'date_text',
            'date_kind',
            'date_from',
            'date_to',
            'place',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
    for (final r
        in rows['person_appellations'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('appellation|${r['id']}')) continue;
      await _upsert(
        txn,
        'person_appellations',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'person_id',
            'value',
            'sort_order',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
    for (final r in rows['person_titles'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('person_title|${r['id']}')) continue;
      await _upsert(
        txn,
        'person_titles',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'person_id',
            'title',
            'granted_by',
            'note',
            'sort_order',
            'date_text',
            'date_kind',
            'date_from',
            'date_to',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
    for (final r in rows['clans'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('clan|${r['id']}')) continue;
      await _upsert(
        txn,
        'clans',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'name',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
    for (final r in rows['person_clans'] ?? const <Map<String, Object?>>[]) {
      if (pending.contains('person_clan|${r['id']}')) continue;
      await _upsert(
        txn,
        'person_clans',
        ['id'],
        {
          'tree_id': treeId,
          ..._pick(r, const [
            'id',
            'person_id',
            'clan_id',
            'acquired_kind',
            'sort_order',
            'updated_at',
            'deleted_at',
          ]),
        },
      );
    }
  }

  /// Update dulu, insert kalau belum ada. Tidak memakai INSERT OR REPLACE,
  /// karena REPLACE menghapus baris lama dan memicu cascade ke anak-anaknya.
  Future<void> _upsert(
    Transaction txn,
    String table,
    List<String> keyCols,
    Map<String, Object?> row,
  ) async {
    final values = Map<String, Object?>.of(row)
      ..removeWhere((k, _) => keyCols.contains(k));
    final updated = await txn.update(
      table,
      values,
      where: keyCols.map((k) => '$k = ?').join(' AND '),
      whereArgs: [for (final k in keyCols) row[k]],
    );
    if (updated == 0) await txn.insert(table, row);
  }

  Map<String, Object?> _pick(Map<String, Object?> row, List<String> cols) => {
    for (final c in cols) c: row[c],
  };

  BejelujorSyncOp _toWire(Map<String, Object?> row, int baseRev) {
    final entity = row['entity']! as String;
    final key = row['entity_key']! as String;
    final json = row['fields_json'] as String?;
    final fields = json == null
        ? null
        : Map<String, Object?>.from(jsonDecode(json) as Map);
    final opId = row['op_id']! as String;
    final action = row['action']! as String;
    if (entity == 'family_child') {
      final sep = key.indexOf('|');
      return BejelujorSyncOp(
        opId: opId,
        entity: entity,
        action: action,
        familyId: key.substring(0, sep),
        personId: key.substring(sep + 1),
        baseRev: baseRev,
        fields: fields,
      );
    }
    return BejelujorSyncOp(
      opId: opId,
      entity: entity,
      action: action,
      id: key,
      baseRev: baseRev,
      fields: fields,
    );
  }

  Future<void> _purgeTree(String treeId) async {
    await _raw.delete('trees', where: 'id = ?', whereArgs: [treeId]);
    await BejelujorMediaStorage.deleteTreeMediaDir(treeId);
  }
}
