import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/models/image_attribution.dart';
import '../widgets/attachment_images_field.dart';

/// Ambang string besar → file di folder draft (hindari SharedPreferences gemuk).
const formDraftLargeTextThreshold = 4096;

/// Override root Documents untuk unit test (hindari PathProviderPlatform fake).
@visibleForTesting
Directory? formDraftDocumentsRootOverride;

String formDraftSafeKey(String draftKey) =>
    draftKey.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

Future<Directory> _documentsRoot() async {
  final override = formDraftDocumentsRootOverride;
  if (override != null) return override;
  return getApplicationDocumentsDirectory();
}

/// Folder salinan gambar + blob teks draft per form key.
Future<Directory> formDraftImagesDir(String draftKey) async {
  final root = await _documentsRoot();
  return Directory(p.join(root.path, 'form_drafts', formDraftSafeKey(draftKey)));
}

Future<Directory> formDraftsRootDir() async {
  final root = await _documentsRoot();
  return Directory(p.join(root.path, 'form_drafts'));
}

Future<void> deleteFormDraftImages(String draftKey) async {
  try {
    final dir = await formDraftImagesDir(draftKey);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  } catch (_) {
    // Best-effort: gagal hapus file tidak boleh gagalkan alur form.
  }
}

Future<void> deleteAllFormDraftImages() async {
  try {
    final root = await formDraftsRootDir();
    if (await root.exists()) {
      await root.delete(recursive: true);
    }
  } catch (_) {}
}

bool _isOffloadedTextFileName(String name) =>
    name.startsWith('field_') && name.endsWith('.txt');

/// String top-level ≥ [formDraftLargeTextThreshold] → file di folder draft.
Future<Map<String, dynamic>> offloadLargeStringFields(
  Map<String, dynamic> payload,
  String draftKey, {
  int threshold = formDraftLargeTextThreshold,
}) async {
  final dir = await formDraftImagesDir(draftKey);
  final keptTextFiles = <String>{};
  final out = Map<String, dynamic>.from(payload);
  var dirCreated = false;
  for (final entry in out.entries.toList(growable: false)) {
    final value = entry.value;
    if (value is! String || value.length < threshold) continue;
    if (!dirCreated) {
      await dir.create(recursive: true);
      dirCreated = true;
    }
    final fileName = 'field_${entry.key}.txt';
    keptTextFiles.add(fileName);
    await File(p.join(dir.path, fileName)).writeAsString(value);
    out[entry.key] = {'_draftFile': fileName};
  }
  if (dirCreated || await dir.exists()) {
    try {
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (_isOffloadedTextFileName(name) && !keptTextFiles.contains(name)) {
          await entity.delete();
        }
      }
    } catch (_) {}
  }
  return out;
}

/// Balikkan marker `{_draftFile}` menjadi isi string.
Future<Map<String, dynamic>> hydrateLargeStringFields(
  Map<String, dynamic> payload,
  String draftKey,
) async {
  final dir = await formDraftImagesDir(draftKey);
  final out = Map<String, dynamic>.from(payload);
  for (final entry in out.entries.toList(growable: false)) {
    final value = entry.value;
    if (value is! Map) continue;
    final fileName = value['_draftFile'];
    if (fileName is! String || fileName.isEmpty) continue;
    final file = File(p.join(dir.path, fileName));
    out[entry.key] = await file.exists() ? await file.readAsString() : '';
  }
  return out;
}

Map<String, dynamic>? _attributionToDraftJson(ImageAttribution? attribution) {
  if (attribution == null) return null;
  return {
    'name': attribution.name,
    'provider': attribution.provider,
    if (attribution.url != null) 'url': attribution.url,
    if (attribution.license != null) 'license': attribution.license,
    if (attribution.licenseUrl != null) 'license_url': attribution.licenseUrl,
    if (attribution.source != null) 'source': attribution.source,
    if (attribution.authorId != null) 'authorId': attribution.authorId,
  };
}

Map<String, dynamic>? _uploadedToDraftJson(AttachmentUploadedImage? uploaded) {
  if (uploaded == null) return null;
  return {
    'url': uploaded.url,
    'providerFileId': uploaded.providerFileId,
    if (uploaded.originalUrl != null) 'originalUrl': uploaded.originalUrl,
    if (uploaded.provider != null) 'provider': uploaded.provider,
    if (uploaded.sha != null) 'sha': uploaded.sha,
    if (uploaded.altText != null) 'altText': uploaded.altText,
    'isPrimary': uploaded.isPrimary,
    'contentWarnings': uploaded.contentWarnings,
    if (uploaded.attribution != null)
      'attribution': _attributionToDraftJson(uploaded.attribution),
  };
}

AttachmentUploadedImage? _uploadedFromDraftJson(Object? raw) {
  if (raw is! Map) return null;
  final map = Map<String, dynamic>.from(raw);
  final url = map['url']?.toString();
  final providerFileId = map['providerFileId']?.toString();
  if (url == null ||
      url.isEmpty ||
      providerFileId == null ||
      providerFileId.isEmpty) {
    return null;
  }
  final warningsRaw = map['contentWarnings'];
  final warnings = <String>[];
  if (warningsRaw is List) {
    for (final w in warningsRaw) {
      if (w is String && w.isNotEmpty) warnings.add(w);
    }
  }
  final originalUrl = map['originalUrl']?.toString();
  return AttachmentUploadedImage(
    url: url,
    providerFileId: providerFileId,
    originalUrl: (originalUrl != null && originalUrl.isNotEmpty)
        ? originalUrl
        : null,
    provider: map['provider']?.toString(),
    sha: map['sha']?.toString(),
    altText: map['altText']?.toString(),
    isPrimary: map['isPrimary'] == true,
    contentWarnings: warnings,
    attribution: ImageAttribution.fromJson(map['attribution']),
  );
}

/// Encode slot draft ke JSON (path lokal apa adanya; copy file lewat
/// [persistDraftAttachmentMaps]).
List<Map<String, dynamic>> encodeAttachmentSlotsForDraft(
  List<AttachmentImageSlot> slots,
) {
  return [
    for (final slot in slots)
      {
        'id': slot.id,
        'localPath': slot.localPath,
        'error': slot.error,
        'contentWarnings': slot.contentWarnings,
        if (slot.uploaded != null)
          'uploaded': _uploadedToDraftJson(slot.uploaded),
      },
  ];
}

/// Decode + buang slot yang path lokalnya sudah tidak ada dan tanpa URL CDN.
List<AttachmentImageSlot> decodeAttachmentSlotsFromDraft(Object? raw) {
  if (raw is! List) return const [];
  final out = <AttachmentImageSlot>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final id = map['id']?.toString();
    if (id == null || id.isEmpty) continue;
    final localPath = map['localPath']?.toString() ?? '';
    final uploaded = _uploadedFromDraftJson(map['uploaded']);
    final warningsRaw = map['contentWarnings'];
    final warnings = <String>[];
    if (warningsRaw is List) {
      for (final w in warningsRaw) {
        if (w is String && w.isNotEmpty) warnings.add(w);
      }
    }
    if (localPath.isNotEmpty && !File(localPath).existsSync()) {
      if (uploaded == null) continue;
      out.add(
        AttachmentImageSlot(
          id: id,
          localPath: '',
          uploaded: uploaded,
          error: map['error'] == true,
          contentWarnings: warnings,
        ),
      );
      continue;
    }
    out.add(
      AttachmentImageSlot(
        id: id,
        localPath: localPath,
        uploaded: uploaded,
        error: map['error'] == true,
        contentWarnings: warnings,
      ),
    );
  }
  return out;
}

/// Copy file lokal ke Documents/form_drafts/{key}/; tulis ulang localPath.
Future<List<Map<String, dynamic>>> persistDraftAttachmentMaps(
  List<dynamic> encodedSlots,
  String draftKey,
) async {
  final dir = await formDraftImagesDir(draftKey);
  await dir.create(recursive: true);
  final keptNames = <String>{};
  final out = <Map<String, dynamic>>[];

  for (final item in encodedSlots) {
    if (item is! Map) continue;
    final map = Map<String, dynamic>.from(item);
    final id = map['id']?.toString();
    if (id == null || id.isEmpty) continue;
    final localPath = map['localPath']?.toString() ?? '';
    if (localPath.isEmpty) {
      out.add(map);
      continue;
    }
    final src = File(localPath);
    if (!await src.exists()) {
      if (map['uploaded'] != null) {
        map['localPath'] = '';
        out.add(map);
      }
      continue;
    }
    final ext = p.extension(localPath);
    final destName = '$id${ext.isEmpty ? '.jpg' : ext}';
    keptNames.add(destName);
    final destPath = p.join(dir.path, destName);
    if (p.normalize(localPath) != p.normalize(destPath)) {
      await src.copy(destPath);
    }
    map['localPath'] = destPath;
    out.add(map);
  }

  try {
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (_isOffloadedTextFileName(name)) continue;
      if (!keptNames.contains(name)) {
        await entity.delete();
      }
    }
  } catch (_) {}

  return out;
}

/// Rewrite field list gambar di payload draft (images/cover/posters/logo).
Future<Map<String, dynamic>> persistDraftImageFields(
  Map<String, dynamic> encoded,
  String draftKey, {
  List<String> fields = const ['images', 'cover', 'posters', 'logo'],
}) async {
  final out = Map<String, dynamic>.from(encoded);
  for (final field in fields) {
    final raw = out[field];
    if (raw is! List) continue;
    out[field] = await persistDraftAttachmentMaps(raw, draftKey);
  }
  return out;
}
