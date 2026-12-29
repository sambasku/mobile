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

/// Kota tempat pemain mendarat. Sama dengan `DEFAULT_CITY` di boot.gd.
const bejanjangLokDefaultCity = 'sambas';

/// Paket peta satu kota yang tersedia di server.
class BejanjangLokPackInfo {
  const BejanjangLokPackInfo({
    required this.city,
    required this.url,
    required this.size,
    required this.sha256,
  });

  /// Skema `metadata/active.json` di repo asset-3d.
  static const _schema = 3;

  /// Sama dengan `FORMAT` di boot.gd yang dibundel di aplikasi ini.
  static const format = 2;

  static const _releases =
      'https://github.com/sambasku/asset-3d/releases/download/';
  static final _sha256 = RegExp(r'^[0-9a-f]{64}$');

  factory BejanjangLokPackInfo.fromActiveJson(Object? json, String city) {
    if (json case {'schema_version': final int schema} when schema > _schema) {
      throw const BejanjangLokPackException(BejanjangLokPackError.appOutdated);
    }
    if (json case {
      'schema_version': _schema,
      'cities': final Map<String, dynamic> cities,
    }) {
      if (cities[city]
          case {
            'url': final String url,
            'size': final int size,
            'sha256': final String sha256,
            'format': final int packFormat,
          }
          when url.startsWith(_releases) && _sha256.hasMatch(sha256)) {
        if (packFormat > format) {
          throw const BejanjangLokPackException(
            BejanjangLokPackError.appOutdated,
          );
        }
        if (packFormat == format) {
          return BejanjangLokPackInfo(
            city: city,
            url: Uri.parse(url),
            size: size,
            sha256: sha256,
          );
        }
      }
    }
    throw const BejanjangLokPackException(BejanjangLokPackError.unavailable);
  }

  /// Id kota: huruf kecil dan angka saja, dijaga scripts/pack_release.py.
  final String city;
  final Uri url;
  final int size;
  final String sha256;

  /// Hash di nama berkas: paket baru tidak pernah menimpa paket yang mungkin
  /// masih dibaca mesin game.
  String get fileName => '${_packPrefix(city)}$sha256$_packSuffix';
}

const _formatPrefix = 'kota-${BejanjangLokPackInfo.format}-';
String _packPrefix(String city) => '$_formatPrefix$city-';
const _packSuffix = '.pck';

/// Unduh dan simpan paket peta satu kota Bejanjang Lok (iOS dan Android).
class BejanjangLokPackStore {
  /// Dio sendiri tanpa interceptor: token pengguna tidak boleh ikut ke GitHub.
  BejanjangLokPackStore({
    this.city = bejanjangLokDefaultCity,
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

  final String city;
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
      if (name.startsWith(_packPrefix(city)) && name.endsWith(_packSuffix)) {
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
        city,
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
        final otherCity =
            name.startsWith(_formatPrefix) &&
            !name.startsWith(_packPrefix(city));
        if (old.path != pack.path && !otherCity) await old.delete();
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
