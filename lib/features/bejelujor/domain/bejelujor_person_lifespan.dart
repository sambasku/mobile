import '../../../l10n/app_localizations.dart';
import 'bejelujor_models.dart';

/// Tahun dari teks tanggal bebas (mis. "1990", "15 Mar 1990").
int? bejelujorExtractYear(String? text) {
  final raw = text?.trim();
  if (raw == null || raw.isEmpty) return null;
  final match = RegExp(r'\b(1[89]\d{2}|20\d{2})\b').firstMatch(raw);
  if (match == null) return null;
  return int.tryParse(match.group(0)!);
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
  final dobIso = birth?.structuredDate.primaryIso();
  final dobLegacy = birth?.dateText?.trim();
  final dob = (dobIso != null && dobIso.isNotEmpty) ? dobIso : dobLegacy;
  if (dob == null || dob.isEmpty) return null;

  final birthDate = bejelujorParseIsoDate(
    dob.length == 10 ? dob : birth?.structuredDate.primaryIso(),
  );
  if (birthDate != null && person.isLiving != false) {
    final age = bejelujorCompletedAge(birthDate, DateTime.now());
    if (age != null) return l10n.bejelujorCanvasDobAge(dob, age);
  }

  final birthYear = bejelujorExtractYear(dob);
  if (birthYear == null) return dob;

  final deathYear = bejelujorExtractYear(
    death?.structuredDate.primaryIso() ?? death?.dateText,
  );
  final age = bejelujorAgeFromBirthYear(
    birthYear: birthYear,
    deathYear: deathYear,
    isLiving: person.isLiving,
  );
  if (age == null) return dob;

  return l10n.bejelujorCanvasDobAge(dob, age);
}
