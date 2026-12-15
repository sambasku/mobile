import '../../../core/utils/format_datetime.dart';
import '../../../l10n/app_localizations.dart';
import 'bejelujor_models.dart';

/// ISO/`dateText` terbaik untuk umur dan label lahir di kanvas.
String? bejelujorBirthRawForCanvas(BejelujorEvent? birth) {
  if (birth == null) return null;
  final iso = birth.structuredDate.primaryIso()?.trim();
  if (iso != null && iso.isNotEmpty) return iso;
  final text = birth.dateText?.trim();
  if (text != null && text.isNotEmpty) return text;
  return null;
}

/// Label lahir kartu: `YYYY-MM-DD` → `15 Jun 1990`; partial/teks bebas tetap.
String bejelujorFormatCanvasDob(String raw) {
  final pretty = formatDateYmd(raw);
  if (pretty.isNotEmpty) return pretty;
  return raw;
}

/// Tahun dari teks tanggal bebas (mis. "1990", "15 Mar 1990").
int? bejelujorExtractYear(String? text) {
  final raw = text?.trim();
  if (raw == null || raw.isEmpty) return null;
  final match = RegExp(r'\b(1[89]\d{2}|20\d{2})\b').firstMatch(raw);
  if (match == null) return null;
  return int.tryParse(match.group(0)!);
}

/// Token lahir untuk sort kanvas: `yyyy-MM-dd` (partial dipad). Null = tidak ada.
String? bejelujorBirthSortToken(BejelujorEvent? birth) {
  if (birth == null) return null;
  final iso = birth.structuredDate.primaryIso()?.trim();
  if (iso != null && iso.isNotEmpty) {
    return _padIsoPartialForSort(iso);
  }
  final text = birth.dateText?.trim();
  if (text == null || text.isEmpty) return null;
  if (BejelujorEventDate.isValidIsoPartial(text) &&
      RegExp(r'^\d{4}(?:-\d{2}(?:-\d{2})?)?$').hasMatch(text)) {
    return _padIsoPartialForSort(text);
  }
  final year = bejelujorExtractYear(text);
  if (year == null) return null;
  return _padIsoPartialForSort('$year');
}

/// Urutan sibling kanvas: lahir lebih awal di kiri; tanpa tanggal di kanan.
String bejelujorCanvasSiblingSortKey({
  required String personId,
  String? name,
  BejelujorEvent? birth,
}) {
  final nameKey = (name ?? personId).trim().toLowerCase();
  final birthToken = bejelujorBirthSortToken(birth);
  if (birthToken == null) {
    return '1\u0001$nameKey\u0001$personId';
  }
  return '0\u0001$birthToken\u0001$nameKey\u0001$personId';
}

String _padIsoPartialForSort(String raw) {
  final parts = raw.split('-');
  final year = parts[0].padLeft(4, '0');
  final month = parts.length > 1 ? parts[1].padLeft(2, '0') : '00';
  final day = parts.length > 2 ? parts[2].padLeft(2, '0') : '00';
  return '$year-$month-$day';
}

/// `yyyy-MM-dd` jadi tanggal. Teks lain tetap null.
DateTime? bejelujorParseIsoDate(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime.utc(year, month, day);
  if (date.month != month || date.day != day) return null;
  return date;
}

/// Umur dalam tahun yang sudah genap antara [birth] dan [on].
int? bejelujorCompletedAge(DateTime birth, DateTime on) {
  var years = on.year - birth.year;
  final beforeBirthday =
      on.month < birth.month || (on.month == birth.month && on.day < birth.day);
  if (beforeBirthday) years--;
  if (years < 0 || years > 130) return null;
  return years;
}

int? bejelujorAgeFromBirthYear({
  required int birthYear,
  int? deathYear,
  bool? isLiving,
}) {
  final int? endYear;
  if (deathYear != null) {
    endYear = deathYear;
  } else if (isLiving == false) {
    endYear = null;
  } else {
    endYear = DateTime.now().year;
  }
  if (endYear == null) return null;
  final age = endYear - birthYear;
  if (age < 0 || age > 130) return null;
  return age;
}

/// Baris bawah node kanvas: tanggal lahir + usia (bila tahun terbaca).
String? bejelujorCanvasLifespanLine(
  AppLocalizations l10n,
  BejelujorPerson person,
  BejelujorEvent? birth,
  BejelujorEvent? death,
) {
  final dob = bejelujorBirthRawForCanvas(birth);
  if (dob == null || dob.isEmpty) return null;
  final dobLabel = bejelujorFormatCanvasDob(dob);

  final birthDate = bejelujorParseIsoDate(dob.length == 10 ? dob : null);
  if (birthDate != null && person.isLiving != false) {
    final age = bejelujorCompletedAge(birthDate, DateTime.now());
    if (age != null) return l10n.bejelujorCanvasDobAge(dobLabel, age);
  }

  final birthYear = bejelujorExtractYear(dob);
  if (birthYear == null) return dobLabel;

  final deathYear = bejelujorExtractYear(bejelujorBirthRawForCanvas(death));
  final age = bejelujorAgeFromBirthYear(
    birthYear: birthYear,
    deathYear: deathYear,
    isLiving: person.isLiving,
  );
  if (age == null) return dobLabel;

  return l10n.bejelujorCanvasDobAge(dobLabel, age);
}
