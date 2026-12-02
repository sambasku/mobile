import '../domain/bejelujor_models.dart';

/// Subset GEDCOM 5.5.1 untuk export V1.
///
/// Header mengikuti susunan MyFamilyTree: GEDC, CHAR, DEST, SOUR, SUBM, DATE, LANG.
class GedcomExporter {
  GedcomExporter({DateTime? now, this.fileName}) : _now = now ?? DateTime.now();

  static const sourceVersion = '1.0.0';

  final DateTime _now;

  /// Nama file yang ditulis di `1 FILE`, kalau sudah diketahui saat share.
  final String? fileName;

  String export(BejelujorGraphSnapshot snapshot) {
    final buf = StringBuffer()
      ..writeln('0 HEAD')
      ..writeln('1 GEDC')
      ..writeln('2 VERS 5.5.1')
      ..writeln('2 FORM LINEAGE-LINKED')
      ..writeln('1 CHAR UTF-8')
      ..writeln('1 DEST SambasKu')
      ..writeln('1 SOUR SambasKu')
      ..writeln('2 VERS $sourceVersion')
      ..writeln('2 NAME SambasKu')
      ..writeln('2 CORP SambasKu')
      ..writeln('1 SUBM @U@')
      ..writeln('1 DATE ${_gedcomDate(_now)}')
      ..writeln('2 TIME ${_gedcomTime(_now)}')
      ..writeln('1 LANG Indonesia');
    final file = fileName?.trim();
    if (file != null && file.isNotEmpty) {
      buf.writeln('1 FILE $file');
    }
    buf
      ..writeln('0 @U@ SUBM')
      ..writeln('1 NAME SambasKu');

    final indi = <String, String>{};
    final fam = <String, String>{};

    for (final p in snapshot.persons) {
      final ref = '@${p.id}@';
      indi[p.id] = ref;
      final name = _gedcomName(p.name);
      buf
        ..writeln('0 $ref INDI')
        ..writeln('1 NAME $name')
        ..writeln('1 SEX ${p.sex.wire}');
      for (final ev in snapshot.events.where((e) => e.personId == p.id)) {
        _writeEvent(buf, ev, indent: 1);
      }
      for (final contact in snapshot.contactsOf(p.id)) {
        final tag = contact.kind.gedcomTag;
        if (tag == null) continue;
        final value = contact.value.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
        if (value.isEmpty) continue;
        buf.writeln('1 $tag $value');
      }
    }

    for (final f in snapshot.families) {
      final ref = '@${f.id}@';
      fam[f.id] = ref;
      buf.writeln('0 $ref FAM');
      if (f.partner1Id != null && indi.containsKey(f.partner1Id)) {
        buf.writeln('1 HUSB ${indi[f.partner1Id]}');
      }
      if (f.partner2Id != null && indi.containsKey(f.partner2Id)) {
        buf.writeln('1 WIFE ${indi[f.partner2Id]}');
      }
      for (final link in snapshot.children.where((c) => c.familyId == f.id)) {
        final childRef = indi[link.personId];
        if (childRef == null) continue;
        if (link.pedigree != BejelujorPedigree.birth) {
          buf
            ..writeln('1 CHIL $childRef')
            ..writeln('2 PEDI ${link.pedigree.wire}');
        } else {
          buf.writeln('1 CHIL $childRef');
        }
      }
      for (final ev in snapshot.events.where((e) => e.familyId == f.id)) {
        _writeEvent(buf, ev, indent: 1);
      }
      if (f.divorced) buf.writeln('1 DIV');
    }

    buf..writeln('0 TRLR');
    return buf.toString();
  }

  void _writeEvent(StringBuffer buf, BejelujorEvent ev, {required int indent}) {
    final tag = switch (ev.type) {
      BejelujorEventType.birth => 'BIRT',
      BejelujorEventType.death => 'DEAT',
      BejelujorEventType.marriage => 'MARR',
    };
    buf.writeln('$indent $tag');
    if (ev.dateText != null && ev.dateText!.trim().isNotEmpty) {
      buf.writeln('${indent + 1} DATE ${ev.dateText!.trim()}');
    }
    if (ev.place != null && ev.place!.trim().isNotEmpty) {
      buf.writeln('${indent + 1} PLAC ${ev.place!.trim()}');
    }
  }

  static const _months = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  static String _gedcomDate(DateTime dt) =>
      '${dt.day} ${_months[dt.month - 1]} ${dt.year}';

  static String _gedcomTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final second = dt.second.toString().padLeft(2, '0');
    final milli = dt.millisecond.toString().padLeft(3, '0');
    return '$hour:$minute:$second.$milli';
  }

  String _gedcomName(String? name) {
    final trimmed = name?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return 'Unknown';
    }
    return trimmed.replaceAll('/', '_');
  }
}
