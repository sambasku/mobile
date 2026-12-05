import '../domain/bejelujor_models.dart';

/// Batas impor. File di atas ini ditolak sebelum menulis database.
const int kGedcomImportMaxChars = 2000000;
const int kGedcomImportMaxIndividuals = 2000;
const int kGedcomImportMaxFamilies = 4000;

class GedcomImportException implements Exception {
  GedcomImportException(this.code);

  /// `empty`, `charset`, `too_large`.
  final String code;

  @override
  String toString() => 'GedcomImportException($code)';
}

class GedcomImportResult {
  const GedcomImportResult({
    required this.treeId,
    required this.personsAdded,
    required this.personsMerged,
    required this.linksSkipped,
  });

  final String treeId;
  final int personsAdded;
  final int personsMerged;
  final int linksSkipped;
}

class GedcomDraftPersonTitle {
  GedcomDraftPersonTitle({
    required this.title,
    this.grantedBy,
    this.note,
    this.dateText,
  });

  final String title;
  final String? grantedBy;
  final String? note;
  final String? dateText;
}

class GedcomDraftPersonClan {
  GedcomDraftPersonClan({required this.name, required this.acquiredKind});

  final String name;
  final BejelujorClanAcquiredKind acquiredKind;
}

class GedcomDraftMediaRef {
  GedcomDraftMediaRef({required this.remoteUrl, this.mime});

  /// public_id Cloudinary atau URL http(s).
  final String remoteUrl;
  final String? mime;
}

class GedcomDraftPerson {
  GedcomDraftPerson(this.xref);

  final String xref;
  String? name;
  BejelujorSex sex = BejelujorSex.unknown;
  String? birthDate;
  String? birthPlace;
  String? deathDate;
  String? deathPlace;
  bool hasDeath = false;
  String? notes;
  final List<({BejelujorContactKind kind, String value})> contacts = [];
  final List<GedcomDraftPersonTitle> titles = [];
  final List<GedcomDraftPersonClan> clans = [];
  final List<GedcomDraftMediaRef> media = [];
}

class GedcomDraftFamily {
  String? husbandXref;
  String? wifeXref;
  bool divorced = false;
  String? marriageDate;
  String? marriagePlace;
  BejelujorMarriageKind? marriageKind;
  final List<({String xref, BejelujorPedigree pedigree})> children = [];
}

class GedcomDraft {
  const GedcomDraft({required this.persons, required this.families});

  final List<GedcomDraftPerson> persons;
  final List<GedcomDraftFamily> families;
}

/// Kunci gabung: nama dan tanggal lahir sama-sama terisi. Salah satu kosong
/// tidak digabung, supaya dua "Ali" tanpa tanggal tidak tertukar.
String? gedcomPersonMergeKey(String? name, String? birthDate) {
  final n = _squash(name)?.toLowerCase();
  final d = _squash(birthDate)?.toLowerCase();
  if (n == null || d == null) return null;
  return '$n|$d';
}

/// Parser subset GEDCOM 5.5.1. Tag yang tidak dikenal diabaikan.
class GedcomParser {
  static final _line = RegExp(
    r'^(\d+)(?:\s+(@[^@\s]+@))?\s+([A-Za-z0-9_]+)(?:\s(.*))?$',
  );

  GedcomDraft parse(String raw) {
    if (raw.length > kGedcomImportMaxChars) {
      throw GedcomImportException('too_large');
    }
    var text = raw;
    if (text.startsWith('\uFEFF')) text = text.substring(1);

    final roots = <_Node>[];
    final stack = <_Node>[];
    for (final line in text.split(RegExp(r'\r?\n'))) {
      final match = _line.firstMatch(line.trim());
      if (match == null) continue;
      final level = int.parse(match.group(1)!);
      final xrefRaw = match.group(2);
      final tag = match.group(3)!;
      final value = match.group(4) ?? '';
      if (tag == 'CONT' || tag == 'CONC') {
        if (stack.isEmpty) continue;
        final parent = stack.last;
        parent.value = tag == 'CONT'
            ? '${parent.value}\n$value'
            : '${parent.value}$value';
        continue;
      }
      final node = _Node(
        level: level,
        xref: xrefRaw?.substring(1, xrefRaw.length - 1),
        tag: tag,
        value: value,
      );
      if (level == 0) {
        roots.add(node);
        stack
          ..clear()
          ..add(node);
        continue;
      }
      while (stack.isNotEmpty && stack.last.level >= level) {
        stack.removeLast();
      }
      if (stack.isEmpty) continue;
      stack.last.kids.add(node);
      stack.add(node);
    }

    _rejectForeignCharset(roots);

    final persons = <GedcomDraftPerson>[];
    final seenXref = <String>{};
    for (final root in roots.where((n) => n.tag == 'INDI')) {
      final xref = root.xref;
      if (xref == null || xref.isEmpty || !seenXref.add(xref)) continue;
      persons.add(_person(root, xref));
    }
    if (persons.isEmpty) throw GedcomImportException('empty');
    if (persons.length > kGedcomImportMaxIndividuals) {
      throw GedcomImportException('too_large');
    }

    final families = <GedcomDraftFamily>[];
    for (final root in roots.where((n) => n.tag == 'FAM')) {
      if (families.length >= kGedcomImportMaxFamilies) {
        throw GedcomImportException('too_large');
      }
      final family = _family(root);
      if (family.husbandXref == null &&
          family.wifeXref == null &&
          family.children.isEmpty) {
        continue;
      }
      families.add(family);
    }
    return GedcomDraft(persons: persons, families: families);
  }

  void _rejectForeignCharset(List<_Node> roots) {
    final head = roots.where((n) => n.tag == 'HEAD');
    if (head.isEmpty) return;
    final charset = head.first.kids
        .where((n) => n.tag == 'CHAR')
        .map((n) => n.value.trim().toUpperCase())
        .where((v) => v.isNotEmpty);
    if (charset.isEmpty) return;
    final value = charset.first;
    const allowed = {
      'UTF-8',
      'UTF8',
      'ASCII',
      'ANSI',
      'WINDOWS-1252',
      'CP1252',
      'ISO-8859-1',
      'LATIN1',
      'LATIN-1',
    };
    if (!allowed.contains(value)) throw GedcomImportException('charset');
  }

  GedcomDraftPerson _person(_Node root, String xref) {
    final person = GedcomDraftPerson(xref);
    final name = root.kids.where((n) => n.tag == 'NAME');
    if (name.isNotEmpty) person.name = gedcomDisplayName(name.first.value);
    final sex = root.kids.where((n) => n.tag == 'SEX');
    if (sex.isNotEmpty) {
      person.sex = switch (sex.first.value.trim().toUpperCase()) {
        'M' => BejelujorSex.male,
        'F' => BejelujorSex.female,
        _ => BejelujorSex.unknown,
      };
    }
    final birth = root.kids.where((n) => n.tag == 'BIRT');
    if (birth.isNotEmpty) {
      person.birthDate = _eventText(birth.first, 'DATE', 120);
      person.birthPlace = _eventText(birth.first, 'PLAC', 200);
    }
    final death = root.kids.where((n) => n.tag == 'DEAT');
    if (death.isNotEmpty) {
      person.hasDeath = true;
      person.deathDate = _eventText(death.first, 'DATE', 120);
      person.deathPlace = _eventText(death.first, 'PLAC', 200);
    }
    person.notes = _personNotes(root);
    for (final kid in root.kids) {
      if (person.contacts.length < 8) {
        final kind = switch (kid.tag) {
          'PHON' => BejelujorContactKind.phone,
          'EMAIL' => BejelujorContactKind.email,
          'WWW' => BejelujorContactKind.website,
          _ => null,
        };
        if (kind != null) {
          final value = _squash(kid.value);
          if (value != null) {
            final clipped = value.length <= 200 ? value : value.substring(0, 200);
            person.contacts.add((kind: kind, value: clipped));
          }
        }
      }
      if (kid.tag == '_SAMBASKU_TITLE') {
        final title = _squash(kid.value);
        if (title == null) continue;
        final noteRaw = _eventText(kid, 'NOTE', 500);
        person.titles.add(
          GedcomDraftPersonTitle(
            title: title.length <= 120 ? title : title.substring(0, 120),
            grantedBy: _noteField(noteRaw, 'granted_by'),
            note: _noteField(noteRaw, 'note'),
            dateText: _noteField(noteRaw, 'date'),
          ),
        );
      } else if (kid.tag == '_SAMBASKU_CLAN') {
        final name = _squash(kid.value);
        if (name == null) continue;
        final typeNode = kid.kids.where((n) => n.tag == 'TYPE');
        final acquired = typeNode.isEmpty
            ? BejelujorClanAcquiredKind.birth
            : BejelujorClanAcquiredKindWire.parse(
                typeNode.first.value.trim().toLowerCase(),
              );
        person.clans.add(
          GedcomDraftPersonClan(
            name: name.length <= 120 ? name : name.substring(0, 120),
            acquiredKind: acquired,
          ),
        );
      } else if (kid.tag == '_SAMBASKU_PUBLIC_ID') {
        final remote = _squash(kid.value);
        if (remote == null) continue;
        person.media.add(GedcomDraftMediaRef(remoteUrl: remote));
      } else if (kid.tag == 'OBJE') {
        final file = _eventText(kid, 'FILE', 500);
        if (file == null) continue;
        final form = _eventText(kid, 'FORM', 20);
        final mime = switch (form?.toLowerCase()) {
          'jpg' || 'jpeg' => 'image/jpeg',
          'png' => 'image/png',
          'webp' => 'image/webp',
          'gif' => 'image/gif',
          _ => null,
        };
        // Lokal path Windows/Mac dari GEDCOM asing diabaikan; hanya http(s)
        // atau string non-path (public_id) yang kita simpan.
        if (_looksLikeLocalPath(file) && !_isHttpUrl(file)) continue;
        person.media.add(GedcomDraftMediaRef(remoteUrl: file, mime: mime));
      }
    }
    return person;
  }

  GedcomDraftFamily _family(_Node root) {
    final family = GedcomDraftFamily();
    for (final kid in root.kids) {
      switch (kid.tag) {
        case 'HUSB':
          family.husbandXref ??= _pointer(kid.value);
        case 'WIFE':
          family.wifeXref ??= _pointer(kid.value);
        case 'CHIL':
          final xref = _pointer(kid.value);
          if (xref == null) continue;
          final pedi = kid.kids.where((n) => n.tag == 'PEDI');
          family.children.add((
            xref: xref,
            pedigree: pedi.isEmpty
                ? BejelujorPedigree.birth
                : BejelujorPedigreeWire.parse(
                    pedi.first.value.trim().toLowerCase(),
                  ),
          ));
        case 'DIV':
          family.divorced = true;
        case '_MSTAT':
          final status = kid.value.trim().toLowerCase();
          if (status == 'former' ||
              status == 'deceased' ||
              status == 'divorced') {
            family.divorced = true;
          }
        case 'MARR':
          family.marriageDate ??= _eventText(kid, 'DATE', 120);
          family.marriagePlace ??= _eventText(kid, 'PLAC', 200);
        case '_SAMBASKU_MARRIAGE_KIND':
          family.marriageKind ??= BejelujorMarriageKindWire.tryParse(
            kid.value.trim().toLowerCase(),
          );
      }
    }
    return family;
  }

  /// Parse `granted_by=X; note=Y; date=Z` dari NOTE anak `_SAMBASKU_TITLE`.
  static String? _noteField(String? raw, String key) {
    if (raw == null || raw.isEmpty) return null;
    for (final part in raw.split(';')) {
      final piece = part.trim();
      final prefix = '$key=';
      if (!piece.toLowerCase().startsWith(prefix)) continue;
      final value = _squash(piece.substring(prefix.length));
      return value;
    }
    return null;
  }

  static bool _isHttpUrl(String value) {
    final lower = value.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  static bool _looksLikeLocalPath(String value) {
    if (value.contains('\\')) return true;
    if (RegExp(r'^[A-Za-z]:[/\\]').hasMatch(value)) return true;
    if (value.startsWith('/') && !value.startsWith('//')) return true;
    return false;
  }

  String? _personNotes(_Node root) {
    final lines = <String>[];
    for (final kid in root.kids) {
      if (kid.tag == 'ALIA') {
        final alias = _squash(kid.value);
        if (alias != null) lines.add(alias);
      } else if (kid.tag == 'EVEN') {
        final body = _squash(kid.value);
        final typeNode = kid.kids.where((n) => n.tag == 'TYPE');
        final label = typeNode.isEmpty ? null : _squash(typeNode.first.value);
        final line = switch ((label, body)) {
          (null, null) => null,
          (final String l, null) => l,
          (null, final String b) => b,
          (final String l, final String b) => '$l: $b',
        };
        if (line != null) lines.add(line);
      }
    }
    if (lines.isEmpty) return null;
    final joined = lines.join('\n');
    return joined.length <= 1000 ? joined : joined.substring(0, 1000);
  }

  String? _eventText(_Node event, String tag, int max) {
    final nodes = event.kids.where((n) => n.tag == tag);
    if (nodes.isEmpty) return null;
    final text = _squash(nodes.first.value);
    if (text == null) return null;
    return text.length <= max ? text : text.substring(0, max);
  }

  String? _pointer(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return null;
    if (value.startsWith('@') && value.endsWith('@') && value.length >= 3) {
      return value.substring(1, value.length - 1);
    }
    return value;
  }
}

/// `Given /Surname/` jadi "Given Surname". `Unknown` dari export kita jadi null.
String? gedcomDisplayName(String raw) {
  final text = _squash(raw.replaceAll('/', ' ')) ?? '';
  if (text.isEmpty || text.toLowerCase() == 'unknown') return null;
  return text.length <= 120 ? text : text.substring(0, 120);
}

String? _squash(String? raw) {
  if (raw == null) return null;
  final text = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  return text.isEmpty ? null : text;
}

class _Node {
  _Node({
    required this.level,
    required this.xref,
    required this.tag,
    required this.value,
  });

  final int level;
  final String? xref;
  final String tag;
  String value;
  final List<_Node> kids = [];
}
