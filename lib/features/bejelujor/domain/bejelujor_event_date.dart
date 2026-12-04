/// Cara tulis tanggal event (GEDCOM 5.5.1). Nullable = belum terstruktur.
enum BejelujorDateKind {
  exact,
  about,
  before,
  after,
  between,
  range,
  estimated,
  calculated;

  String get wire => name;

  static BejelujorDateKind? tryParse(String? raw) {
    final text = raw?.trim();
    if (text == null || text.isEmpty) return null;
    for (final k in BejelujorDateKind.values) {
      if (k.wire == text) return k;
    }
    return null;
  }

  bool get needsTwoBounds =>
      this == BejelujorDateKind.between || this == BejelujorDateKind.range;
}

/// Tanggal event terstruktur. [dateText] = catatan mentah user (opsional).
class BejelujorEventDate {
  const BejelujorEventDate({
    this.kind,
    this.from,
    this.to,
    this.dateText,
  });

  final BejelujorDateKind? kind;

  /// ISO partial: `YYYY`, `YYYY-MM`, atau `YYYY-MM-DD`.
  final String? from;
  final String? to;

  /// Catatan bebas / legacy. Dipakai tampilan bila struct kosong.
  final String? dateText;

  bool get isEmpty {
    final f = from?.trim();
    final t = to?.trim();
    final d = dateText?.trim();
    return (f == null || f.isEmpty) &&
        (t == null || t.isEmpty) &&
        (d == null || d.isEmpty);
  }

  /// Label pendek untuk UI (tanpa l10n; ARB dipakai di widget).
  String formatWire() {
    if (kind == null) {
      return dateText?.trim() ?? '';
    }
    final a = _gedcomPiece(from);
    final b = _gedcomPiece(to);
    return switch (kind!) {
      BejelujorDateKind.exact => a,
      BejelujorDateKind.about => a.isEmpty ? '' : 'ABT $a',
      BejelujorDateKind.before => (b.isNotEmpty ? b : a).isEmpty
          ? ''
          : 'BEF ${b.isNotEmpty ? b : a}',
      BejelujorDateKind.after => a.isEmpty ? '' : 'AFT $a',
      BejelujorDateKind.between =>
        (a.isEmpty || b.isEmpty) ? '' : 'BET $a AND $b',
      BejelujorDateKind.range =>
        (a.isEmpty || b.isEmpty) ? '' : 'FROM $a TO $b',
      BejelujorDateKind.estimated => a.isEmpty ? '' : 'EST $a',
      BejelujorDateKind.calculated => a.isEmpty ? '' : 'CAL $a',
    };
  }

  String toGedcom() {
    final wired = formatWire();
    if (wired.isNotEmpty) return wired;
    return dateText?.trim() ?? '';
  }

  /// Sumber terbaik untuk sort/umur: `from`, lalu `to` (before), lalu ISO di
  /// `dateText`.
  String? primaryIso() {
    final f = from?.trim();
    if (f != null && f.isNotEmpty) return f;
    if (kind == BejelujorDateKind.before) {
      final t = to?.trim();
      if (t != null && t.isNotEmpty) return t;
    }
    final d = dateText?.trim();
    if (d != null && _isoPartial.hasMatch(d)) return d;
    return null;
  }

  static final _isoPartial = RegExp(
    r'^(\d{4})(?:-(\d{2})(?:-(\d{2}))?)?$',
  );

  /// Validasi wire ISO partial. Null/kosong = OK.
  static bool isValidIsoPartial(String? raw) {
    final text = raw?.trim();
    if (text == null || text.isEmpty) return true;
    final m = _isoPartial.firstMatch(text);
    if (m == null) return false;
    final year = int.parse(m.group(1)!);
    if (year < 1 || year > 9999) return false;
    final monthRaw = m.group(2);
    if (monthRaw == null) return true;
    final month = int.parse(monthRaw);
    if (month < 1 || month > 12) return false;
    final dayRaw = m.group(3);
    if (dayRaw == null) return true;
    final day = int.parse(dayRaw);
    if (day < 1 || day > 31) return false;
    final date = DateTime.utc(year, month, day);
    return date.year == year && date.month == month && date.day == day;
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

  static String _gedcomPiece(String? iso) {
    final text = iso?.trim();
    if (text == null || text.isEmpty) return '';
    final m = _isoPartial.firstMatch(text);
    if (m == null) return text;
    final year = m.group(1)!;
    final monthRaw = m.group(2);
    if (monthRaw == null) return year;
    final month = int.parse(monthRaw);
    final dayRaw = m.group(3);
    if (dayRaw == null) return '${_months[month - 1]} $year';
    final day = int.parse(dayRaw);
    return '$day ${_months[month - 1]} $year';
  }
}
