import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'form_draft_attachments.dart';

/// Draft form di SharedPreferences (+ cache memori sesi).
///
/// Survive app kill. Back tidak menghapus; submit / reset yang menghapus.
///
/// Envelope: `{ "updatedAt": iso8601, "payload": { ... } }`
class LocalFormDraftStore {
  LocalFormDraftStore({SharedPreferences? prefs}) : _prefsOverride = prefs;

  static final instance = LocalFormDraftStore();

  static const keyPrefix = 'tmp_form_draft:v1:';
  static const maxEntries = 40;
  static const ttl = Duration(days: 7);

  final SharedPreferences? _prefsOverride;
  final Map<String, Map<String, dynamic>> _memory = {};

  Future<SharedPreferences> _prefs() async =>
      _prefsOverride ?? SharedPreferences.getInstance();

  String _prefsKey(String draftKey) => '$keyPrefix$draftKey';

  static String? draftKeyFromPrefsKey(String prefsKey) {
    if (!prefsKey.startsWith(keyPrefix)) return null;
    return prefsKey.substring(keyPrefix.length);
  }

  /// Cache sesi saja (setelah [load]/[save]).
  Map<String, dynamic>? peek(String draftKey) {
    final value = _memory[draftKey];
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  Future<Map<String, dynamic>?> load(String draftKey) async {
    final cached = _memory[draftKey];
    if (cached != null) return Map<String, dynamic>.from(cached);

    final prefs = await _prefs();
    await _prune(prefs);
    final raw = prefs.getString(_prefsKey(draftKey));
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        await remove(draftKey);
        return null;
      }
      final envelope = Map<String, dynamic>.from(decoded);
      final atRaw = envelope['updatedAt'];
      final payload = envelope['payload'];
      if (payload is! Map || atRaw is! String) {
        await remove(draftKey);
        return null;
      }
      final updatedAt = DateTime.parse(atRaw).toUtc();
      if (DateTime.now().toUtc().difference(updatedAt) > ttl) {
        await remove(draftKey);
        return null;
      }
      final data = Map<String, dynamic>.from(payload);
      _memory[draftKey] = data;
      return Map<String, dynamic>.from(data);
    } catch (_) {
      await remove(draftKey);
      return null;
    }
  }

  Future<void> save(String draftKey, Map<String, dynamic> payload) async {
    final data = Map<String, dynamic>.from(payload);
    _memory[draftKey] = data;
    final prefs = await _prefs();
    await prefs.setString(
      _prefsKey(draftKey),
      jsonEncode({
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
        'payload': data,
      }),
    );
    await _prune(prefs);
  }

  /// Hapus prefs + folder file draft (gambar / blob teks).
  Future<void> remove(String draftKey) async {
    _memory.remove(draftKey);
    final prefs = await _prefs();
    await prefs.remove(_prefsKey(draftKey));
    // ponytail: jangan await path_provider - di widget test channel bisa hang
    // tanpa throw, dan submit sukses tidak boleh nunggu cleanup file.
    unawaited(deleteFormDraftImages(draftKey));
  }

  Future<void> clearAll() async {
    _memory.clear();
    try {
      final prefs = await _prefs();
      for (final key in prefs.getKeys().toList(growable: false)) {
        if (key.startsWith(keyPrefix)) {
          await prefs.remove(key);
        }
      }
    } catch (_) {
      // Best-effort: logout tidak boleh gagal karena prefs.
    }
    try {
      await deleteAllFormDraftImages();
    } catch (_) {
      // Best-effort: path_provider sering MissingPlugin di test.
    }
  }

  /// Tes: kosongkan cache memori tanpa sentuh disk.
  void clearMemoryOnly() => _memory.clear();

  Future<void> _prune(SharedPreferences prefs) async {
    final now = DateTime.now().toUtc();
    final entries = <({String key, DateTime updatedAt})>[];
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(keyPrefix)) continue;
      final raw = prefs.getString(key);
      if (raw == null) continue;
      final draftKey = draftKeyFromPrefsKey(key);
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map) {
          await prefs.remove(key);
          if (draftKey != null) await deleteFormDraftImages(draftKey);
          continue;
        }
        final atRaw = decoded['updatedAt'];
        if (atRaw is! String) {
          await prefs.remove(key);
          if (draftKey != null) await deleteFormDraftImages(draftKey);
          continue;
        }
        final updatedAt = DateTime.parse(atRaw).toUtc();
        if (now.difference(updatedAt) > ttl) {
          await prefs.remove(key);
          if (draftKey != null) await deleteFormDraftImages(draftKey);
          continue;
        }
        entries.add((key: key, updatedAt: updatedAt));
      } catch (_) {
        await prefs.remove(key);
        if (draftKey != null) await deleteFormDraftImages(draftKey);
      }
    }
    if (entries.length <= maxEntries) return;
    entries.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    final overflow = entries.length - maxEntries;
    for (var i = 0; i < overflow; i++) {
      final prefsKey = entries[i].key;
      final draftKey = draftKeyFromPrefsKey(prefsKey);
      await prefs.remove(prefsKey);
      if (draftKey != null) {
        _memory.remove(draftKey);
        await deleteFormDraftImages(draftKey);
      }
    }
  }
}

/// Snapshot form + persist disk. Flush saat dispose, pause, dan debounce ketik.
///
/// Dipakai di [State]/[ConsumerState]. Jangan deklarasikan `mounted` di
/// mixin - analyzer `use_build_context_synchronously` menganggap guard
/// `mounted` milik mixin "unrelated" ke [State.context].
mixin LocalDraftKeeper<T extends Object> {
  String get draftKey;

  T captureDraft();

  void restoreDraft(T draft);

  /// Dipanggil setelah [restoreDraft] sukses. Override di State: `setState`.
  void onLocalDraftRestored() {}

  bool get draftHasContent;

  /// Sidik jari isi. Dibaca saat buka (baseline) dan saat flush.
  String get draftToken;

  Map<String, dynamic> encodeDraft(T draft);

  T? decodeDraft(Map<String, dynamic> map);

  /// Copy gambar + offload string besar sebelum tulis prefs.
  Future<Map<String, dynamic>> persistDraftPayload(
    Map<String, dynamic> encoded,
  ) async {
    final withImages = await persistDraftImageFields(encoded, draftKey);
    return offloadLargeStringFields(withImages, draftKey);
  }

  /// Muat ulang blob teks yang di-offload ke file.
  Future<Map<String, dynamic>> hydrateDraftPayload(
    Map<String, dynamic> encoded,
  ) => hydrateLargeStringFields(encoded, draftKey);

  bool _draftCommitted = false;
  bool _draftRestored = false;
  String? _baselineToken;
  AppLifecycleListener? _draftLifecycle;
  Timer? _draftDebounce;
  Future<void>? _flushChain;
  final List<TextEditingController> _draftWatchedControllers = [];

  Future<void> loadLocalDraft() async {
    final existing = await LocalFormDraftStore.instance.load(draftKey);
    if (existing == null) {
      _baselineToken = draftToken;
      _attachDraftLifecycle();
      return;
    }
    final hydrated = await hydrateDraftPayload(existing);
    final draft = decodeDraft(hydrated);
    if (draft == null) {
      await LocalFormDraftStore.instance.remove(draftKey);
      _baselineToken = draftToken;
      _attachDraftLifecycle();
      return;
    }
    restoreDraft(draft);
    _draftRestored = true;
    onLocalDraftRestored();
    _attachDraftLifecycle();
  }

  void _attachDraftLifecycle() {
    _draftLifecycle?.dispose();
    // Hanya pause + detach: hindari flush ganda inactive/hide.
    _draftLifecycle = AppLifecycleListener(
      onPause: flushLocalDraft,
      onDetach: flushLocalDraft,
    );
  }

  /// Listener teks → debounce flush (survive kill saat form masih terbuka).
  void watchDraftControllers(Iterable<TextEditingController> controllers) {
    for (final c in controllers) {
      if (_draftWatchedControllers.contains(c)) continue;
      c.addListener(scheduleLocalDraftPersist);
      _draftWatchedControllers.add(c);
    }
  }

  void unwatchDraftControllers(Iterable<TextEditingController> controllers) {
    for (final c in controllers) {
      c.removeListener(scheduleLocalDraftPersist);
      _draftWatchedControllers.remove(c);
    }
  }

  void scheduleLocalDraftPersist() {
    _draftDebounce?.cancel();
    _draftDebounce = Timer(const Duration(milliseconds: 400), flushLocalDraft);
  }

  /// Perubahan non-teks (peta, kategori, gambar).
  void noteDraftChanged() => scheduleLocalDraftPersist();

  /// Setelah prefill server. Edit yang belum dilakukan user tidak disimpan.
  void sealDraftBaseline() {
    if (_draftRestored || _draftCommitted) return;
    _baselineToken = draftToken;
  }

  /// Hapus draft setelah submit sukses. Await sebelum navigasi/pop.
  Future<void> commitLocalDraft() async {
    _draftCommitted = true;
    _draftDebounce?.cancel();
    await LocalFormDraftStore.instance.remove(draftKey);
  }

  /// Hapus draft key halaman ini saja; panggil setelah form UI dikosongkan.
  Future<void> abandonLocalDraft() async {
    _draftDebounce?.cancel();
    await LocalFormDraftStore.instance.remove(draftKey);
    _draftCommitted = false;
    _draftRestored = false;
    _baselineToken = draftToken;
  }

  void flushLocalDraft() {
    unawaited(flushLocalDraftAsync());
  }

  /// Flush berantai: pause + debounce tidak race remove/save.
  ///
  /// Snapshot form dibaca sinkron sebelum [await] agar aman dipanggil dari
  /// [disposeLocalDraftBindings] tepat sebelum controller di-dispose.
  Future<void> flushLocalDraftAsync() {
    final shouldRemove =
        _draftCommitted ||
        (!_draftRestored && draftToken == _baselineToken) ||
        !draftHasContent;
    final encoded = shouldRemove ? null : encodeDraft(captureDraft());
    final previous = _flushChain;
    final current = () async {
      if (previous != null) {
        try {
          await previous;
        } catch (_) {}
      }
      if (_draftCommitted || encoded == null) {
        await LocalFormDraftStore.instance.remove(draftKey);
        return;
      }
      final persisted = await persistDraftPayload(encoded);
      if (_draftCommitted) return;
      await LocalFormDraftStore.instance.save(draftKey, persisted);
    }();
    _flushChain = current;
    return current;
  }

  /// Panggil di awal [State.dispose] sebelum controller di-dispose.
  void disposeLocalDraftBindings() {
    _draftDebounce?.cancel();
    _draftDebounce = null;
    _draftLifecycle?.dispose();
    _draftLifecycle = null;
    for (final c in _draftWatchedControllers) {
      c.removeListener(scheduleLocalDraftPersist);
    }
    _draftWatchedControllers.clear();
    flushLocalDraft();
  }
}
