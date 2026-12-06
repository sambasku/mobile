import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Kunci SQLCipher Bejelujor (MVP 7E): auto-generate, tanpa password UI.
class BejelujorDbKey {
  BejelujorDbKey({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: true),
          );

  final FlutterSecureStorage _storage;

  static const keyStorageId = 'bejelujor_db_key_v1';
  static const readyFlagId = 'bejelujor_sqlcipher_ready_v1';

  /// Passphrase untuk `openDatabase(password: ...)`.
  Future<String> getOrCreatePassphrase() async {
    final existing = await _storage.read(key: keyStorageId);
    if (existing != null && existing.isNotEmpty) return existing;
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final passphrase = base64UrlEncode(bytes);
    await _storage.write(key: keyStorageId, value: passphrase);
    return passphrase;
  }

  Future<bool> isCipherReady() async {
    final flag = await _storage.read(key: readyFlagId);
    return flag == '1';
  }

  Future<void> markCipherReady() async {
    await _storage.write(key: readyFlagId, value: '1');
  }

  /// Test helper: jangan pakai di produksi.
  Future<void> clearForTest() async {
    await _storage.delete(key: keyStorageId);
    await _storage.delete(key: readyFlagId);
  }
}
