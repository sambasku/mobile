import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

enum BejanjangLokPackError {
  offline,
  storage,
  corrupt,

  /// Paket butuh kode game yang lebih baru dari aplikasi ini.
  appOutdated,
  unavailable,
  cancelled,
}

class BejanjangLokPackException implements Exception {
  const BejanjangLokPackException(this.reason);

  final BejanjangLokPackError reason;
}

/// Id paket tempat pemain mendarat. Sama dengan `DEFAULT_ID` di boot.gd.
const bejanjangLokDefaultId = 'sambas';

/// Paket peta satu id yang tersedia di server.
class BejanjangLokPackInfo {
  const BejanjangLokPackInfo({
    required this.id,
    required this.url,
    required this.size,
    required this.sha256,
    required this.format,
  });

  /// Skema `metadata/active.json` di repo asset-3d.
  static const _schema = 4;

  /// Skema lama (`cities`, format 2) masih dibaca selama migrasi.
  static const _schemaLegacy = 3;

  /// Sama dengan `FORMAT` di boot.gd yang dibundel di aplikasi ini.
  static const formatCurrent = 3;

  /// Format paket lama. Aplikasi ini masih boleh membukanya.
  static const formatLegacy = 2;

  static const _releases =
      'https://github.com/sambasku/asset-3d/releases/download/';
  static final _sha256 = RegExp(r'^[0-9a-f]{64}$');

  factory BejanjangLokPackInfo.fromActiveJson(Object? json, String id) {
    if (json case {'schema_version': final int schema} when schema > _schema) {
      throw const BejanjangLokPackException(BejanjangLokPackError.appOutdated);
    }
    final maps = switch (json) {
      {'schema_version': _schema, 'maps': final Map<String, dynamic> maps} =>
        maps,
      {
        'schema_version': _schemaLegacy,
        'cities': final Map<String, dynamic> cities,
      } =>
        cities,
      _ => null,
    };
    if (maps != null) {
      if (maps[id]
          case {
            'url': final String url,
            'size': final int size,
            'sha256': final String sha256,
            'format': final int packFormat,
          }
          when url.startsWith(_releases) && _sha256.hasMatch(sha256)) {
        if (packFormat > formatCurrent) {
          throw const BejanjangLokPackException(
            BejanjangLokPackError.appOutdated,
          );
        }
        if (packFormat == formatCurrent || packFormat == formatLegacy) {
          return BejanjangLokPackInfo(
            id: id,
            url: Uri.parse(url),
            size: size,
            sha256: sha256,
            format: packFormat,
          );
        }
      }
    }
    throw const BejanjangLokPackException(BejanjangLokPackError.unavailable);
  }

  /// Id paket: huruf kecil dan angka saja, dijaga scripts/pack_release.py.
  final String id;
  final Uri url;
  final int size;
  final String sha256;
  final int format;

  /// Hash di nama berkas: paket baru tidak pernah menimpa paket yang mungkin
  /// masih dibaca mesin game.
  String get fileName => '${_packPrefix(id, format)}$sha256$_packSuffix';
}

String _packPrefix(String id, int format) =>
    '${format == BejanjangLokPackInfo.formatLegacy ? 'kota' : 'maps'}-$format-$id-';
const _packSuffix = '.pck';

bool _isPackForId(String name, String id) =>
    name.endsWith(_packSuffix) &&
    (name.startsWith(_packPrefix(id, BejanjangLokPackInfo.formatCurrent)) ||
        name.startsWith(_packPrefix(id, BejanjangLokPackInfo.formatLegacy)));

bool _isOtherIdPack(String name, String id) {
  if (!name.endsWith(_packSuffix)) return false;
  for (final format in [
    BejanjangLokPackInfo.formatCurrent,
    BejanjangLokPackInfo.formatLegacy,
  ]) {
    final prefix = format == BejanjangLokPackInfo.formatLegacy
        ? 'kota'
        : 'maps';
    if (name.startsWith('$prefix-$format-') &&
        !name.startsWith(_packPrefix(id, format))) {
      return true;
    }
  }
  return false;
}

/// Unduh dan simpan paket peta satu id Bejanjang Lok (iOS dan Android).
class BejanjangLokPackStore {
  /// Dio sendiri tanpa interceptor: token pengguna tidak boleh ikut ke GitHub.
  BejanjangLokPackStore({
    this.id = bejanjangLokDefaultId,
    Dio? dio,
    Future<Directory> Function()? supportDir,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 30),
             ),
           ),
       _supportDir = supportDir ?? getApplicationSupportDirectory;

  static const activeJsonUrl =
      'https://raw.githubusercontent.com/sambasku/asset-3d/main/metadata/active.json';

  final String id;
  final Dio _dio;
  final Future<Directory> Function() _supportDir;

  /// Nama folder ini juga dikecualikan dari backup: res/xml/backup_rules.xml,
  /// data_extraction_rules.xml, dan AppDelegate.swift.
  Future<Directory> _dir() async =>
      Directory('${(await _supportDir()).path}/bejanjang_lok');

  /// Paket di perangkat, dan pembaruannya kalau ada.
  ///
  /// `path` null = belum pernah diunduh. Gagal cek pembaruan tidak menghalangi
  /// main dengan paket yang sudah ada.
  Future<({String? path, BejanjangLokPackInfo? update})> check({
    required bool canUpdate,
  }) async {
    final path = await _installed();
    if (path == null || !canUpdate) return (path: path, update: null);
    try {
      final latest = await fetchLatest(timeout: const Duration(seconds: 3));
      final current = path.endsWith(latest.fileName);
      return (path: path, update: current ? null : latest);
    } on BejanjangLokPackException {
      return (path: path, update: null);
    }
  }

  Future<String?> _installed() async {
    final dir = await _dir();
    if (!await dir.exists()) return null;
    await for (final file in dir.list()) {
      final name = file.uri.pathSegments.last;
      if (_isPackForId(name, id)) {
        return file.path;
      }
    }
    return null;
  }

  Future<BejanjangLokPackInfo> fetchLatest({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      final res = await _dio
          .get<String>(
            activeJsonUrl,
            options: Options(responseType: ResponseType.plain),
          )
          .timeout(timeout);
      return BejanjangLokPackInfo.fromActiveJson(
        jsonDecode(res.data ?? ''),
        id,
      );
    } on DioException catch (e) {
      throw BejanjangLokPackException(_reasonOf(e));
    } on TimeoutException {
      throw const BejanjangLokPackException(BejanjangLokPackError.offline);
    } on FormatException {
      throw const BejanjangLokPackException(BejanjangLokPackError.unavailable);
    }
  }

  /// Hasil: path paket yang siap dimainkan. [onProgress] = byte diterima.
  ///
  // ponytail: gagal = ulang dari nol, dan unduhan berhenti kalau aplikasi lama
  // di latar belakang. Cukup untuk ~7 MB; pakai Range / unduhan latar belakang
  // kalau paket jauh lebih besar.
  Future<String> download(
    BejanjangLokPackInfo info, {
    required void Function(int received) onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final dir = await (await _dir()).create();
      final part = File('${dir.path}/unduhan.part');
      await _dio.downloadUri(
        info.url,
        part.path,
        cancelToken: cancelToken,
        onReceiveProgress: (received, _) => onProgress(received),
      );
      final hash = await crypto.sha256.bind(part.openRead()).first;
      if (hash.toString() != info.sha256) {
        await part.delete();
        throw const BejanjangLokPackException(BejanjangLokPackError.corrupt);
      }
      final pack = await part.rename('${dir.path}/${info.fileName}');
      await for (final old in dir.list()) {
        final name = old.uri.pathSegments.last;
        if (old.path != pack.path && !_isOtherIdPack(name, id)) {
          await old.delete();
        }
      }
      return pack.path;
    } on DioException catch (e) {
      throw BejanjangLokPackException(_reasonOf(e));
    } on FileSystemException {
      throw const BejanjangLokPackException(BejanjangLokPackError.storage);
    }
  }

  static BejanjangLokPackError _reasonOf(DioException e) => switch (e.type) {
    DioExceptionType.cancel => BejanjangLokPackError.cancelled,
    DioExceptionType.badResponse => BejanjangLokPackError.unavailable,
    _ when e.error is FileSystemException => BejanjangLokPackError.storage,
    _ => BejanjangLokPackError.offline,
  };
}
