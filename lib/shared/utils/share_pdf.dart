import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Bagikan PDF lewat share sheet OS dengan nama file [filename].
///
/// PDF ditulis ke file (bukan `XFile.fromData`) supaya aplikasi tujuan
/// menerima nama yang sama persis. Folder sementaranya dihapus begitu share
/// selesai, karena data Bejelujor dienkripsi at-rest. Aman untuk penerima yang
/// membaca belakangan: di Android share_plus membagikan salinannya sendiri
/// (`cache/share_plus`, dikosongkan pada share berikutnya), dan di iOS
/// `share()` baru kembali setelah aktivitas selesai.
Future<void> sharePdfBytes({
  required BuildContext context,
  required Uint8List bytes,
  required String filename,
}) async {
  // Jangkar popover iPad. Diambil sebelum await selagi context masih mounted.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

  final temp = await getTemporaryDirectory();
  final dir = await temp.createTemp('share_pdf_');
  try {
    final file = File(p.join(dir.path, filename));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf', name: filename)],
        sharePositionOrigin: origin,
      ),
    );
  } finally {
    await _deleteQuietly(dir);
  }
}

/// Gagal bersih-bersih tidak boleh tampil sebagai gagal share.
Future<void> _deleteQuietly(Directory dir) async {
  try {
    await dir.delete(recursive: true);
  } on FileSystemException catch (e) {
    debugPrint('sharePdfBytes: gagal hapus folder sementara: $e');
  }
}
