/// Nama terstruktur GEDCOM 5.5.1 (Phase 1).
///
/// [nickname] = julukan tunggal sehari-hari. Beda dari petuturan `Panggilan`
/// (Phase 0) yang multi-baris (Paklong, Maklong, dst.).
class BejelujorPersonName {
  const BejelujorPersonName({
    this.given,
    this.surname,
    this.prefix,
    this.suffix,
    this.nickname,
    this.displayFallback,
  });

  final String? given;
  final String? surname;
  final String? prefix;
  final String? suffix;
  final String? nickname;

  /// Cache `persons.name` lama / hasil format. Dipakai kalau struct kosong.
  final String? displayFallback;

  bool get hasStructuredParts {
    for (final part in [given, surname, prefix, suffix, nickname]) {
      if (part != null && part.trim().isNotEmpty) return true;
    }
    return false;
  }

  /// Label UI / kartu: prefix + given + surname + suffix; fallback display.
  String formatDisplay({String unknown = 'Unknown'}) {
    if (hasStructuredParts) {
      final parts = <String>[
        for (final p in [prefix, given, surname, suffix])
          if (p != null && p.trim().isNotEmpty) p.trim(),
      ];
      if (parts.isNotEmpty) return parts.join(' ');
    }
    final fallback = displayFallback?.trim();
    if (fallback != null && fallback.isNotEmpty) return fallback;
    return unknown;
  }

  /// `NAME given /surname/ suffix` (slash hanya membungkus surname).
  String toGedcomNameLine() {
    if (!hasStructuredParts) {
      final fallback = displayFallback?.trim();
      if (fallback == null || fallback.isEmpty) return 'Unknown';
      // Fallback: seluruh string sebagai surname agar GEDCOM tetap valid.
      return '/${fallback.replaceAll('/', ' ')}/';
    }
    final g = (given ?? '').trim();
    final s = (surname ?? '').trim();
    final x = (suffix ?? '').trim();
    final left = g;
    final mid = s.isEmpty ? '' : '/$s/';
    final right = x;
    final joined = [
      if (left.isNotEmpty) left,
      if (mid.isNotEmpty) mid,
      if (right.isNotEmpty) right,
    ].join(' ').trim();
    if (joined.isEmpty) return 'Unknown';
    return joined;
  }

  /// Sub-tag GEDCOM opsional. Key = tag (`NPFX`, `NICK`), value = isi.
  Map<String, String> toGedcomSubTags() {
    final out = <String, String>{};
    final p = prefix?.trim();
    if (p != null && p.isNotEmpty) out['NPFX'] = p;
    final n = nickname?.trim();
    if (n != null && n.isNotEmpty) out['NICK'] = n;
    return out;
  }
}
