/// Format transfer silsilah (ekspor dan impor).
enum BejelujorTransferFormat { gedcom551, gedcom7, gedjson }

extension BejelujorTransferFormatWire on BejelujorTransferFormat {
  String get fileExtension => switch (this) {
    BejelujorTransferFormat.gedcom551 ||
    BejelujorTransferFormat.gedcom7 => '.ged',
    BejelujorTransferFormat.gedjson => '.json',
  };

  String get mimeType => switch (this) {
    BejelujorTransferFormat.gedcom551 ||
    BejelujorTransferFormat.gedcom7 => 'text/gedcom',
    BejelujorTransferFormat.gedjson => 'application/json',
  };
}
