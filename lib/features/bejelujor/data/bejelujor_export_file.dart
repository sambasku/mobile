import '../domain/bejelujor_transfer_format.dart';

/// Hasil ekspor siap ditulis ke file sementara + share.
class BejelujorExportFile {
  const BejelujorExportFile({
    required this.body,
    required this.fileName,
    required this.format,
  });

  final String body;
  final String fileName;
  final BejelujorTransferFormat format;

  String get mimeType => format.mimeType;
}
