import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/reference/reference_data.dart';

/// Kelas kata dari pilihan KBBI. Null = tidak dikenal, atau kelas bawaan
/// (`umum`) yang memang tidak disimpan sebagai pilihan.
String? matchContributeWordClassId(
  List<ReferenceItem> classes,
  String? code,
  String? label,
) {
  final normalizedCode = code?.trim().toLowerCase();
  if (normalizedCode == 'umum') return null;
  if (normalizedCode != null && normalizedCode.isNotEmpty) {
    final byCode = classes
        .where((c) => c.code.toLowerCase() == normalizedCode)
        .firstOrNull;
    if (byCode != null) return byCode.id;
    if (normalizedCode == 'a') {
      final adj = classes
          .where((c) => c.code.toLowerCase() == 'adj')
          .firstOrNull;
      if (adj != null) return adj.id;
    }
  }
  final normalizedLabel = label?.trim().toLowerCase();
  if (normalizedLabel != null && normalizedLabel.isNotEmpty) {
    return classes
        .where((c) => c.name.toLowerCase() == normalizedLabel)
        .firstOrNull
        ?.id;
  }
  return null;
}

/// Id bahasa dari kode API (`SBS`, `IDN`). Kosong = belum termuat.
String contributeLanguageId(List<ReferenceItem>? items, String code) =>
    referenceLanguageId(items, code) ?? '';

/// Dialek bahasa Sambas.
final contributeSambasDialectsProvider = FutureProvider<List<ReferenceItem>>((
  ref,
) async {
  final languages = await ref.watch(referenceLanguagesProvider.future);
  final sambasId = contributeLanguageId(languages, 'SBS');
  if (sambasId.isEmpty) return const [];
  return ref.watch(referenceDialectsProvider(sambasId).future);
});

/// Kelas kata `umum`, dipakai selama pengguna belum memilih.
String? defaultContributeWordClassId(List<ReferenceItem> items) =>
    items.where((e) => e.code.toLowerCase() == 'umum').firstOrNull?.id;

/// Dialek bawaan, dipakai selama pengguna belum memilih.
String? defaultContributeDialectId(List<ReferenceItem> items) =>
    (items.where((e) => e.isDefault).firstOrNull ??
            items.where((e) => e.code.toLowerCase() == 'umum').firstOrNull)
        ?.id;
