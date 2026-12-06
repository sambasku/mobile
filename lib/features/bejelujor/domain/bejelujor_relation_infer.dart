import 'bejelujor_models.dart';

/// Jenis kelamin yang bisa disimpulkan dari peran relasi. Null = ambigu (pasangan/anak generik).
BejelujorSex? inferSexForRelationRole(BejelujorRelationRole role) => switch (role) {
      BejelujorRelationRole.father ||
      BejelujorRelationRole.husband ||
      BejelujorRelationRole.son ||
      BejelujorRelationRole.brother =>
        BejelujorSex.male,
      BejelujorRelationRole.mother ||
      BejelujorRelationRole.wife ||
      BejelujorRelationRole.daughter ||
      BejelujorRelationRole.sister =>
        BejelujorSex.female,
      BejelujorRelationRole.spouse ||
      BejelujorRelationRole.child ||
      BejelujorRelationRole.parent =>
        null,
    };

/// Sex untuk orang baru: inferensi role, lalu override manual, lalu unknown.
BejelujorSex resolveSexForNewRelation({
  required BejelujorRelationRole role,
  BejelujorSex? chosenSex,
}) =>
    inferSexForRelationRole(role) ?? chosenSex ?? BejelujorSex.unknown;

bool sexConflictsWithRole(BejelujorSex current, BejelujorRelationRole role) {
  final inferred = inferSexForRelationRole(role);
  if (inferred == null || current == BejelujorSex.unknown) return false;
  return current != inferred;
}

/// Sex orang sumber untuk pilih peran pasangan: kolom `sex`, lalu tebakan dari pasangan existing.
BejelujorSex effectiveSexForSpousePicker(
  BejelujorSex personSex,
  Iterable<BejelujorSex> existingSpouseSexes,
) {
  if (personSex != BejelujorSex.unknown) return personSex;
  final spouses = existingSpouseSexes.toSet();
  if (spouses.isEmpty) return BejelujorSex.unknown;
  if (spouses.every((s) => s == BejelujorSex.female)) {
    return BejelujorSex.male;
  }
  if (spouses.every((s) => s == BejelujorSex.male)) {
    return BejelujorSex.female;
  }
  final hasFemale = spouses.contains(BejelujorSex.female);
  final hasMale = spouses.contains(BejelujorSex.male);
  if (hasFemale && !hasMale) return BejelujorSex.male;
  if (hasMale && !hasFemale) return BejelujorSex.female;
  return BejelujorSex.unknown;
}

/// Peran tambah pasangan: tidak pernah `spouse` generik. Satu tile jika sex jelas.
List<BejelujorRelationRole> spouseRelationRolesForPicker(BejelujorSex effectiveSex) =>
    switch (effectiveSex) {
      BejelujorSex.male => const [BejelujorRelationRole.wife],
      BejelujorSex.female => const [BejelujorRelationRole.husband],
      BejelujorSex.unknown => const [
          BejelujorRelationRole.husband,
          BejelujorRelationRole.wife,
        ],
    };