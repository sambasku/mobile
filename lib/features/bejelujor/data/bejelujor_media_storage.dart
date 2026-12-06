import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Foto lokal: `{appSupport}/bejelujor/media/{treeId}/{personId}/{mediaId}.webp`
class BejelujorMediaStorage {
  BejelujorMediaStorage._();

  /// Spesifikasi unggah Cloudinary Bejelujur: sisi max 1024, JPEG q90.
  static const primaryPhotoMaxSide = 1024;
  static const uploadJpegQuality = 90;

  static Future<Directory> _mediaRoot() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'bejelujor', 'media'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<File> primaryPhotoFile({
    required String treeId,
    required String personId,
    required String mediaId,
    required String extension,
  }) async {
    final root = await _mediaRoot();
    final dir = Directory(p.join(root.path, treeId, personId));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File(p.join(dir.path, '$mediaId.$extension'));
  }

  static Future<void> deleteFileIfExists(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<void> deletePersonMediaDir({
    required String treeId,
    required String personId,
  }) async {
    final root = await _mediaRoot();
    final dir = Directory(p.join(root.path, treeId, personId));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  static Future<void> deleteTreeMediaDir(String treeId) async {
    final root = await _mediaRoot();
    final dir = Directory(p.join(root.path, treeId));
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
