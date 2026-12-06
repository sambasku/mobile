import 'dart:math';

import '../domain/bejelujor_transfer_format.dart';

/// Nama file saat membagikan ekspor:
/// `<nama_silsilah>_<username>_<hash>.<ext>`
String bejelujorGedcomShareFileName({
  required String treeTitle,
  required String? username,
  String? hash,
  BejelujorTransferFormat format = BejelujorTransferFormat.gedcom551,
}) {
  final title = _slug(treeTitle, fallback: 'silsilah', max: 48);
  final user = _slug(username ?? '', fallback: 'tamu', max: 32);
  final token = _slug(hash ?? _randomHash(), fallback: '00000000', max: 16);
  return '${title}_${user}_$token${format.fileExtension}';
}

String _randomHash() {
  final random = Random.secure();
  final bytes = List<int>.generate(4, (_) => random.nextInt(256));
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

String _slug(String raw, {required String fallback, required int max}) {
  final text = raw
      .trim()
      .replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  if (text.isEmpty) return fallback;
  return text.length <= max ? text : text.substring(0, max);
}
